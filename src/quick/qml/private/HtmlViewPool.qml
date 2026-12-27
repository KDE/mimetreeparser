// SPDX-FileCopyrightText: 2026 Carl Schwan <carl@carlschwan.eu>
// SPDX-License-Identifier: GPL-2.0-or-later

pragma ComponentBehavior: Bound

import QtQuick

/**
 * Creates the web view for the next message in advance, as this is slow.
 *
 * Views are never used for a second message: it could briefly show the previous one.
 */
Item {
    id: root

    property HtmlView spareView: null

    visible: false
    // The content only expands if the view starts small
    height: 10

    function takeView(): HtmlView {
        const view = spareView ?? viewComponent.createObject(root) as HtmlView;
        spareView = null;
        // Wait until the message is shown
        prepareTimer.restart();
        return view;
    }

    Timer {
        id: prepareTimer

        interval: 300
        onTriggered: {
            root.spareView = viewComponent.createObject(root) as HtmlView;
            // Starts the render process
            root.spareView.loadHtml("");
        }
    }

    Component {
        id: viewComponent

        HtmlView {}
    }
}
