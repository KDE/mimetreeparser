// SPDX-FileCopyrightText: 2017 Christian Mollekopf <mollekopf@kolabsys.com>
// SPDX-License-Identifier: GPL-2.0-or-later

#include <KMime/Message>
#include <QAbstractItemModelTester>
#include <QDebug>
#include <QTest>
#include <QTextDocument>

#include "messageparser.h"
#include "objecttreeparser.h"
#include "partmodel.h"

using namespace Qt::Literals::StringLiterals;

static std::shared_ptr<KMime::Message> readMailFromFile(const QString &mailFile)
{
    QFile file(QLatin1StringView(MAIL_DATA_DIR) + QLatin1Char('/') + mailFile);
    if (!file.open(QIODevice::ReadOnly)) {
        Q_ASSERT(false);
    }
    Q_ASSERT(file.isOpen());
    auto mailData = KMime::CRLFtoLF(file.readAll());
    std::shared_ptr<KMime::Message> message(new KMime::Message);
    message->setContent(mailData);
    message->parse();
    return message;
}

class PartModelTest : public QObject
{
    Q_OBJECT

private Q_SLOTS:

    void initTestCase()
    {
    }

    void testTrim()
    {
        auto result = PartModel::trim(QLatin1StringView("<p>This is some funky test.</p>\n<p>-- <br>\nChristian Mollekopf<br>\nSenior Software"));
        QCOMPARE(result.second, true);
        QCOMPARE(result.first, QLatin1StringView("<p>This is some funky test.</p>\n"));
    }

    void testTrimFromPlain()
    {
        // Qt::convertFromPlainText inserts non-breaking spaces
        auto result = PartModel::trim(Qt::convertFromPlainText(QLatin1StringView("This is some funky text.\n\n-- \nChristian Mollekopf\nSenior Software")));
        QCOMPARE(result.second, true);
        //\u00A0 is a on-breaking space
        const auto expected = QStringLiteral("<p>This is some funky text.</p>\n").replace(QLatin1Char(' '), QChar(0x00a0));
        QCOMPARE(result.first, expected);
    }

    void testModel()
    {
        MessageParser messageParser;
        messageParser.setMessage(readMailFromFile(QLatin1StringView("html.mbox")));
        QFont font{};
        font.setFamily(QStringLiteral("Noto Sans"));
        qGuiApp->setFont(font);

        auto partModel = messageParser.parts();
        QAbstractItemModelTester tester(partModel, &messageParser);
        partModel->setShowHtml(false);
        QCOMPARE(partModel->rowCount(), 1);
        QCOMPARE(partModel->data(partModel->index(0, 0), PartModel::TypeRole).value<PartModel::Types>(), PartModel::Types::Plain);
        QCOMPARE(partModel->data(partModel->index(0, 0), PartModel::IsEmbeddedRole).toBool(), false);
        QCOMPARE(partModel->data(partModel->index(0, 0), PartModel::IsErrorRole).toBool(), false);
        QCOMPARE(partModel->data(partModel->index(0, 0), PartModel::ContentRole).toString(),
                 "<p>"_L1 + QStringLiteral("<html><body><p><span>HTML</span> text</p></body></html>").toHtmlEscaped() + "</p>"_L1);

        partModel->setShowHtml(true);
        QCOMPARE(partModel->rowCount(), 1);
        QCOMPARE(partModel->data(partModel->index(0, 0), PartModel::TypeRole).value<PartModel::Types>(), PartModel::Types::Plain);
        QCOMPARE(partModel->data(partModel->index(0, 0), PartModel::IsEmbeddedRole).toBool(), false);
        QCOMPARE(partModel->data(partModel->index(0, 0), PartModel::IsErrorRole).toBool(), false);
        QCOMPARE(
            partModel->data(partModel->index(0, 0), PartModel::ContentRole).toString(),
            QStringLiteral("<!DOCTYPE HTML PUBLIC \"-//W3C//DTD HTML 4.01 Transitional//EN\" "
                           "\"http://www.w3.org/TR/html4/loose.dtd\">\n<html><head><title></title><style>\nbody {\n  overflow:hidden;\n  font-family: \"Noto "
                           "Sans\" ! important;\n  color: #31363b ! important;\n  background-color: #fcfcfc ! important\n}\nblockquote { \n  border-left: 2px "
                           "solid #bdc3c7 ! important;\n}\n</style></head>\n<body>\n<html><body><p><span>HTML</span> text</p></body></html></body></html>"));
    }

    void testIndexToPart()
    {
        MessageParser messageParser;
        // a reasonably complex mail with nested parts
        messageParser.setMessage(readMailFromFile(QLatin1StringView("forward-openpgp-signed-encrypted.mbox")));

        auto partList = messageParser.parser()->collectContentParts();
        QCOMPARE(partList.size(), 2); // ensure parse result is what we expect

        auto partModel = messageParser.parts();
        int rows = partModel->rowCount();
        QCOMPARE(rows, partList.size());

        for (int i = 0; i < rows; ++i) {
            auto idx = partModel->index(i, 0);
            QCOMPARE(partModel->part(idx), partList.value(i));
        }

        auto encapsulatedIndex = partModel->index(1, 0);
        auto encapsulatedPart = partModel->part<MimeTreeParser::Core::EncapsulatedRfc822MessagePart>(encapsulatedIndex);
        QVERIFY(encapsulatedPart);
        QCOMPARE(encapsulatedPart->subject(), QStringLiteral("OpenPGP signed and encrypted"));
    }

    void testMarkdown()
    {
        auto message = std::make_shared<KMime::Message>();
        message->setContent(
            "MIME-Version: 1.0\n"
            "Content-Type: multipart/alternative; boundary=example\n\n"
            "--example\nContent-Type: text/plain\n\nPlain fallback\n"
            "--example\nContent-Type: text/markdown; charset=UTF-8\n\n"
            "# Release notes\n\n**Important**\n\n"
            "![Diagram](https://example.org/diagram.png)\n\n"
            "<img src=\"https://example.org/raw.png\">\n"
            "--example--\n"_ba);
        message->parse();

        MessageParser parser;
        parser.setMessage(message);
        auto model = parser.parts();
        model->setShowHtml(false);
        QCOMPARE(model->rowCount(), 1);
        QVERIFY(model->index(0, 0).data(PartModel::ContentRole).toString().contains("Plain fallback"_L1));

        model->setShowHtml(true);
        QCOMPARE(model->rowCount(), 1);
        const auto index = model->index(0, 0);
        QCOMPARE(index.data(PartModel::TypeRole).value<PartModel::Types>(), PartModel::Types::Plain);
        const auto html = index.data(PartModel::ContentRole).toString();
        QVERIFY(html.contains("<h1"_L1));
        QVERIFY(html.contains("Release notes"_L1));
        QVERIFY(html.contains("font-weight:700"_L1));
        QVERIFY(html.contains("Diagram"_L1));
        QVERIFY(!html.contains("<img"_L1));
    }
};

QTEST_MAIN(PartModelTest)
#include "partmodeltest.moc"
