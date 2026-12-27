// SPDX-FileCopyrightText: 2016 Michael Bohlender <michael.bohlender@kdemail.net>
// SPDX-FileCopyrightText: 2022 Carl Schwan <carl@carlschwan.eu>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick

import org.kde.pim.mimetreeparser
import org.kde.kirigami as Kirigami
import QtQuick.Controls as QQC2

Item {
    id: root
    property alias rootIndex: visualModel.rootIndex
    property alias model: visualModel.model
    property alias searchString: visualModel.searchString
    property alias autoLoadImages: visualModel.autoLoadImages
    required property var urlHandler
    required property HtmlViewPool viewPool
    property variant sender
    property variant date
    readonly property real contentHeight: childrenRect.height

    Rectangle {
        id: border
        anchors {
            top: parent.top
            left: parent.left
            leftMargin: Kirigami.Units.smallSpacing
        }
        color: Kirigami.Theme.disabledTextColor
        height: partListView.height + sender.height
        width: Kirigami.Units.smallSpacing
    }

    QQC2.Label {
        id: sender
        anchors {
            top: parent.top
            left: border.right
            leftMargin: Kirigami.Units.smallSpacing
            right: parent.right
        }

        text: i18ndc("mimetreeparser", "@info", "sent by %1 on %2", root.sender, Qt.formatDateTime(root.date, "dd MMM yyyy hh:mm"))
        color: "grey"
        clip: true
    }
    ListView {
        id: partListView
        anchors {
            top: sender.bottom
            left: border.right
            margins: Kirigami.Units.smallSpacing
            leftMargin: Kirigami.Units.smallSpacing
        }
        model: MailPartModel {
            id: visualModel
            urlHandler: root.urlHandler
            viewPool: root.viewPool
        }
        spacing: 7
        height: contentHeight
        width: parent.width - Kirigami.Units.smallSpacing * 3
        interactive: false
    }
}
