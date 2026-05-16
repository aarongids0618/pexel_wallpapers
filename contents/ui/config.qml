/*
    SPDX-FileCopyrightText: 2025 Avi
    SPDX-License-Identifier: GPLv3+
*/
import QtQuick
import QtQuick.Controls
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: root

    twinFormLayouts: parentLayout

    TextField {
        id: apiKeyField
        Kirigami.FormData.label: "Pexels API Key:"
        placeholderText: "Enter your Pexels API key"
        text: wallpaper.configuration.apiKey
        echoMode: TextInput.Password
        onEditingFinished: wallpaper.configuration.apiKey = text
    }

    TextField {
        id: searchQueryField
        Kirigami.FormData.label: "Search query:"
        placeholderText: "e.g. nature, abstract, cityscape"
        text: wallpaper.configuration.searchQuery
        onEditingFinished: wallpaper.configuration.searchQuery = text
    }

    SpinBox {
        id: intervalField
        Kirigami.FormData.label: "Change every (minutes):"
        from: 1
        to: 1440
        value: wallpaper.configuration.intervalMinutes
        onValueModified: wallpaper.configuration.intervalMinutes = value
    }
}
