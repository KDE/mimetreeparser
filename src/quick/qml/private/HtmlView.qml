// SPDX-FileCopyrightText: 2016 Michael Bohlender <michael.bohlender@kdemail.net>
// SPDX-FileCopyrightText: 2026 Carl Schwan <carl@carlschwan.eu>
// SPDX-License-Identifier: GPL-2.0-or-later

import QtQuick
import QtWebEngine

WebEngineView {
    id: root

    objectName: "htmlView"

    property bool autoLoadImages: false

    anchors.fill: parent

    onLoadingChanged: loadingInfo => {
        if (loadingInfo.status === WebEngineView.LoadFailedStatus) {
            console.warn("Failed to load html content.")
            console.warn("Error is ", loadingInfo.errorString)
        }
    }
    onLinkHovered: hoveredUrl => {
        // Qt 6.6.1 needs to toString otherwise we get a compile error
        // https://bugreports.qt.io/browse/QTBUG-119165
        console.debug("Link hovered ", hoveredUrl.toString())
    }
    onNavigationRequested: request => {
        if (request.navigationType === WebEngineNavigationRequest.LinkClickedNavigation) {
            Qt.openUrlExternally(request.url)
            request.action = WebEngineNavigationRequest.IgnoreRequest
        }
    }
    onContextMenuRequested: request => {
        request.accepted = true
    }

    settings {
        webGLEnabled: false
        touchIconsEnabled: false
        spatialNavigationEnabled: false
        screenCaptureEnabled: false
        pluginsEnabled: false
        localStorageEnabled: false
        localContentCanAccessRemoteUrls: false
        localContentCanAccessFileUrls: false
        linksIncludedInFocusChain: false
        javascriptEnabled: true
        javascriptCanOpenWindows: false
        javascriptCanAccessClipboard: false
        hyperlinkAuditingEnabled: false
        fullScreenSupportEnabled: false
        errorPageEnabled: false
        //defaultTextEncoding: ???
        autoLoadImages: root.autoLoadImages
        autoLoadIconsForPage: false
        accelerated2dCanvasEnabled: false
        //The webview should not steal focus
        focusOnNavigationEnabled: false
    }
    profile {
        offTheRecord: true
        httpCacheType: WebEngineProfile.NoCache
        persistentCookiesPolicy: WebEngineProfile.NoPersistentCookies
    }
}
