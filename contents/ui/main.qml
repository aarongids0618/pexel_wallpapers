/*
    SPDX-FileCopyrightText: 2025 Avi
    SPDX-License-Identifier: GPLv3+
*/
import QtQuick
import org.kde.plasma.core 2.0 as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root

    property string apiKey: wallpaper.configuration.apiKey
    property string searchQuery: wallpaper.configuration.searchQuery
    property int intervalMinutes: wallpaper.configuration.intervalMinutes

    property url currentImageUrl
    property string photographerCredit: ""

    onApiKeyChanged: fetchWallpaper()
    onSearchQueryChanged: fetchWallpaper()
    onIntervalMinutesChanged: refreshTimer.interval = intervalMinutes * 60 * 1000

    contextualActions: [
        PlasmaCore.Action {
            text: i18n("Refresh Wallpaper")
            icon.name: "view-refresh"
            onTriggered: Qt.callLater(fetchWallpaper)
        }
    ]

    onCurrentImageUrlChanged: {
        oldImage.source = currentImageUrl
    }

    Image {
        id: bgImage
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
    }

    Image {
        id: oldImage
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        opacity: 0.0

        onStatusChanged: {
            if (status === Image.Ready) {
                fadeAnimation.start()
            }
        }
    }

    SequentialAnimation {
        id: fadeAnimation
        PropertyAnimation { target: oldImage; property: "opacity"; to: 1.0; duration: 1200 }
        ScriptAction {
            script: {
                bgImage.source = currentImageUrl
                oldImage.opacity = 0.0
            }
        }
    }

    Rectangle {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 10
        color: Qt.rgba(0, 0, 0, 0.5)
        radius: 4
        width: credit.width + 14
        height: credit.height + 8
        visible: credit.text !== ""

        Text {
            id: credit
            anchors.centerIn: parent
            color: "white"
            font.pixelSize: 11
            text: photographerCredit
        }
    }

    function fetchWallpaper() {
        if (!apiKey || apiKey === "") return
        var page = Math.floor(Math.random() * 20) + 1
        var url = "https://api.pexels.com/v1/search?query=" +
                  encodeURIComponent(searchQuery) +
                  "&per_page=1&page=" + page + "&orientation=landscape"

        var xhr = new XMLHttpRequest()
        xhr.open("GET", url)
        xhr.setRequestHeader("Authorization", apiKey)
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status !== 200) {
                console.warn("Pexels error: " + xhr.status)
                return
            }
            try {
                var data = JSON.parse(xhr.responseText)
                if (data.photos && data.photos.length > 0) {
                    var photo = data.photos[0]
                    currentImageUrl = photo.src.large2x
                    photographerCredit = "Photo by " + photo.photographer + " · Pexels"
                }
            } catch(e) {
                console.warn("Pexels parse error: " + e)
            }
        }
        xhr.send()
    }

    Timer {
        id: refreshTimer
        interval: intervalMinutes * 60 * 1000
        running: true
        repeat: true
        onTriggered: fetchWallpaper()
    }

    Component.onCompleted: {
        fetchWallpaper()
    }
}
