 import QtQuick 2.15
 import QtQuick.Controls 2.15
 import QtQuick.Layouts 1.15
 import org.kde.kirigami 2.20 as Kirigami
 import org.lumus.settings 1.0
 
 Kirigami.ScrollablePage {
     id: page
     title: i18n("About")
     
     Kirigami.PageHeader {
         title: i18n("About Lumus OS")
         description: i18n("System information and credits")
     }
     
     Column {
         width: parent.width
         spacing: 24
         padding: Kirigami.Units.largeSpacing
         
         // Logo & Version
         Kirigami.Card {
             border: false
             background: Rectangle { color: "#161A1D"; border.color: "#003B5C"; border.width: 2; radius: 16 }
             contentItem: Item {
                 width: parent.width
                 implicitHeight: 160
                 
                 Column {
                     anchors.centerIn: parent
                     spacing: 12
                     
                     Image {
                         source: "qrc:/assets/logo.svg"
                         width: 80
                         height: 80
                         fillMode: Image.PreserveAspectFit
                     }
                     
                     Text {
                         text: "LUMUS OS"
                         font.family: "Inter Variable"
                         font.weight: Font.SemiBold
                         font.pixelSize: 28
                         font.letterSpacing: 0.56
                         color: "#E8EBEF"
                     }
                     
                     Text {
                         text: qsTr("Version %1 (%2)").arg(LumusSettings.version, LumusSettings.codename)
                         font.family: "Inter Variable"
                         font.pixelSize: 14
                         color: "#A8B0B8"
                     }
                     
                     Text {
                         text: qsTr("Based on %1").arg(LumusSettings.baseDistro)
                         font.family: "Inter Variable"
                         font.pixelSize: 12
                         color: "#6B7680"
                     }
                 }
             }
         }
         
         // System Information
         Kirigami.Card {
             border: false
             background: Rectangle { color: "#161A1D"; border.color: "#1F262B"; border.width: 1; radius: 12 }
             contentItem: Item {
                 width: parent.width
                 implicitHeight: grid.implicitHeight + 48
                 
                 Column {
                     width: parent.width
                     spacing: 12
                     
                     Row {
                         spacing: 12
                         Kirigami.Icon { source: "preferences-system"; width: 24; height: 24; color: "#003B5C" }
                         Text { text: i18n("System Information"); font.family: "Inter Variable"; font.weight: Font.SemiBold; font.pixelSize: 16; color: "#E8EBEF" }
                     }
                     
                     Grid {
                         id: grid
                         columns: 2
                         columnSpacing: 24
                         rowSpacing: 8
                         
                         DetailItem { label: qsTr("OS"); value: SystemService.systemInfo().PRETTY_NAME || "Lumus OS 1.0" }
                         DetailItem { label: qsTr("Kernel"); value: SystemService.kernelVersion() }
                         DetailItem { label: qsTr("Hostname"); value: SystemService.systemInfo().hostname || "lumus" }
                         DetailItem { label: qsTr("Uptime"); value: SystemService.systemInfo().uptime || "Unknown" }
                         DetailItem { label: qsTr("CPU"); value: SystemService.cpuInfo().model || "Unknown" }
                         DetailItem { label: qsTr("Cores/Threads"); value: qsTr("%1C / %2T").arg(SystemService.cpuInfo().cores).arg(SystemService.cpuInfo().threads) }
                         DetailItem { label: qsTr("Memory"); value: qsTr("%1 GB").arg((SystemService.memoryInfo().total / 1024 / 1024 / 1024).toFixed(1)) }
                         DetailItem { label: qsTr("Desktop"); value: "KDE Plasma 6 (Wayland)" }
                         DetailItem { label: qsTr("Display Server"); value: "Wayland" }
                         DetailItem { label: qsTr("Init System"); value: "systemd" }
                         DetailItem { label: qsTr("Package Manager"); value: "apt + Flatpak" }
                         DetailItem { label: qsTr("Filesystem"); value: "btrfs (zstd:3)" }
                     }
                 }
             }
         }
         
         // Links
         Kirigami.Card {
             border: false
             background: Rectangle { color: "#161A1D"; border.color: "#1F262B"; border.width: 1; radius: 12 }
             contentItem: Item {
                 width: parent.width
                 implicitHeight: column.implicitHeight + 24
                 
                 Column {
                     id: column
                     width: parent.width
                     spacing: 12
                     
                     Row {
                         spacing: 12
                         Kirigami.Icon { source: "help-about"; width: 24; height: 24; color: "#A8B0B8" }
                         Text { text: i18n("Resources"); font.family: "Inter Variable"; font.weight: Font.SemiBold; font.pixelSize: 16; color: "#E8EBEF" }
                     }
                     
                     Grid {
                         columns: 2
                         columnSpacing: 16
                         rowSpacing: 8
                         
                         LinkButton { text: qsTr("GitHub Repository"); url: "https://github.com/lumus-os/lumus-os"; icon: "github" }
                         LinkButton { text: qsTr("Issue Tracker"); url: "https://github.com/lumus-os/lumus-os/issues"; icon: "dialog-warning" }
                         LinkButton { text: qsTr("Discussions"); url: "https://github.com/lumus-os/lumus-os/discussions"; icon: "message" }
                         LinkButton { text: qsTr("Documentation"); url: "https://github.com/lumus-os/lumus-os/wiki"; icon: "help-contents" }
                         LinkButton { text: qsTr("Debian Base"); url: "https://www.debian.org/"; icon: "debian" }
                         LinkButton { text: qsTr("KDE Plasma"); url: "https://kde.org/plasma-desktop/"; icon: "kde" }
                     }
                 }
             }
         }
         
         // License
         Kirigami.Card {
             border: false
             background: Rectangle { color: "#161A1D"; border.color: "#1F262B"; border.width: 1; radius: 12 }
             contentItem: Item {
                 width: parent.width
                 implicitHeight: column.implicitHeight + 24
                 
                 Column {
                     id: column
                     width: parent.width
                     spacing: 8
                     
                     Row {
                         spacing: 12
                         Kirigami.Icon { source: "document-attributes"; width: 24; height: 24; color: "#A8B0B8" }
                         Text { text: i18n("License"); font.family: "Inter Variable"; font.weight: Font.SemiBold; font.pixelSize: 16; color: "#E8EBEF" }
                     }
                     
                     Text {
                         text: "Lumus OS is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.\n\nBrand assets are licensed under CC-BY-4.0.\n\nThis program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY."
                         font.family: "Inter Variable"
                         font.pixelSize: 12
                         color: "#A8B0B8"
                         wrapMode: Text.Wrap
                     }
                 }
             }
         }
         
         // Credits
         Kirigami.Card {
             border: false
             background: Rectangle { color: "#161A1D"; border.color: "#1F262B"; border.width: 1; radius: 12 }
             contentItem: Item {
                 width: parent.width
                 implicitHeight: column.implicitHeight + 24
                 
                 Column {
                     id: column
                     width: parent.width
                     spacing: 8
                     
                     Row {
                         spacing: 12
                         Kirigami.Icon { source: "user-group"; width: 24; height: 24; color: "#A8B0B8" }
                         Text { text: i18n("Credits"); font.family: "Inter Variable"; font.weight: Font.SemiBold; font.pixelSize: 16; color: "#E8EBEF" }
                     }
                     
                     Text {
                         text: "Built with:\n• Debian 13 (Trixie)\n• KDE Plasma 6 & Kirigami\n• Qt 6 & QtQuick\n• systemd, btrfs, snapper\n• Flatpak, Mesa, Vulkan\n• GameMode, MangoHud, vkBasalt\n• Proton, DXVK, VKD3D\n\nSpecial thanks to the Debian, KDE, and gaming-on-Linux communities."
                         font.family: "Inter Variable"
                         font.pixelSize: 12
                         color: "#A8B0B8"
                         wrapMode: Text.Wrap
                     }
                 }
             }
         }
     }
 }
 
 Component {
     id: DetailItem
     Item {
         width: parent.width / 2 - 12
         implicitHeight: 32
         property string label: ""
         property string value: ""
         Column { anchors.fill: parent; spacing: 2
             Text { text: label; font.family: "Inter Variable"; font.pixelSize: 11; color: "#6B7680" }
             Text { text: value; font.family: "Inter Variable"; font.weight: Font.Medium; font.pixelSize: 13; color: "#E8EBEF"; elide: Text.ElideRight }
         }
     }
 }
 
 Component {
     id: LinkButton
     Item {
         width: parent.width / 2 - 8
         implicitHeight: 44
         property string text: ""
         property string url: ""
         property string icon: ""
         
         Button {
             anchors.fill: parent
             anchors.margins: 4
             text: text
             font.family: "Inter Variable"
             font.pixelSize: 13
             font.weight: Font.Medium
             background: Rectangle { color: "#0D0F11"; border.color: "#1F262B"; border.width: 1; radius: 8 }
             contentItem: Row { anchors.centerIn: parent; spacing: 8
                 Kirigami.Icon { source: icon; width: 18; height: 18; color: "#003B5C" }
                 Text { text: parent.text; color: "#E8EBEF"; font: parent.font }
             }
             onClicked: Qt.openUrlExternally(url)
         }
     }
 }
