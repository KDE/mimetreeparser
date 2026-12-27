// SPDX-FileCopyrightText: 2016 Michael Bohlender <michael.bohlender@kdemail.net>
// SPDX-License-Identifier: GPL-2.0-or-later


import QtQuick
import QtQuick.Controls as QQC2
import QtWebEngine

import org.kde.pim.mimetreeparser

Item {
    id: root
    objectName: "htmlPart"
    required property HtmlViewPool viewPool
    property string content
    //We have to give it a minimum size so the html content starts to expand
    property int minimumSize: 10
    property int contentHeight: minimumSize
    property int contentWidth: minimumSize
    property string searchString
    property bool autoLoadImages: false

    property HtmlView htmlView: null

    onSearchStringChanged: htmlView?.findText(searchString)
    onContentChanged: htmlView?.loadHtml(content, "file:///")

    Component.onCompleted: {
        const view = viewPool.takeView();
        view.parent = flickable.contentItem;
        htmlView = view;
        view.loadHtml(content, "file:///");
    }

    Component.onDestruction: htmlView?.destroy()

    Binding {
        target: root.htmlView
        property: "autoLoadImages"
        value: root.autoLoadImages
        when: root.htmlView !== null
        restoreMode: Binding.RestoreNone
    }

    Connections {
        target: root.htmlView

        function onLoadingChanged(loadingInfo: var): void {
            const view = root.htmlView;
            // The spare view may still finish to load its empty page
            if (!loadingInfo.url.toString().startsWith("file:")) {
                return;
            }
            root.contentWidth = Math.max(view.contentsSize.width, root.minimumSize)
            if (loadingInfo.status === WebEngineView.LoadSucceededStatus) {
                view.runJavaScript("[document.body.scrollHeight, document.body.scrollWidth, document.documentElement.scrollHeight]", function(result) {
                    root.contentHeight = Math.min(Math.max(result[0], result[2]), 4000);
                    root.contentWidth = Math.min(Math.max(result[1], root.width), 2000)
                });
            }
        }
    }

    Flickable {
        id: flickable
        anchors.fill: parent
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        contentWidth: root.contentWidth
        contentHeight: root.contentHeight
    }

    WheelInterceptor {
        id: wheelInterceptor
        source: root.htmlView
        target: flickable
    }

    QQC2.ScrollBar {
        id: hScrollBar
        orientation: Qt.Horizontal
        parent: wheelInterceptor.scrollTarget ? wheelInterceptor.scrollTarget : root
        anchors.left: parent ? parent.left : undefined
        anchors.right: parent ? parent.right : undefined
        anchors.bottom: parent ? parent.bottom : undefined
        visible: root.contentWidth > root.width
        size: root.width / Math.max(1, root.contentWidth)
        position: flickable.contentX / Math.max(1, root.contentWidth - root.width)
        onPositionChanged: flickable.contentX = position * (root.contentWidth - root.width)
    }
}
