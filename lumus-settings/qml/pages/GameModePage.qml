 import QtQuick 2.15
 import QtQuick.Controls 2.15
 import QtQuick.Layouts 1.15
 import org.kde.kirigami 2.20 as Kirigami
 import org.lumus.settings 1.0
 import "../components"
 
 Kirigami.ScrollablePage {
     id: page
     title: i18n("Game Mode")
     
     Kirigami.PageHeader {
         title: i18n("Game Mode")
         description: i18n("Optimize system performance for gaming")
     }
     
     Column {
         width: parent.width
         spacing: 16
         padding: Kirigami.Units.largeSpacing
         
         // GameMode Status
         Kirigami.Card {
             border: false
             background: Rectangle {
                 color: "#161A1D"
                 border.color: "#1F262B"
                 border.width: 1
                 radius: 12
             }
             contentItem: Item {
                 width: parent.width
                 implicitHeight: column.implicitHeight + 24
                 
                 Column {
                     id: column
                     width: parent.width
                     spacing: 12
                     
                     Row {
                         spacing: 12
                         
                         Kirigami.Icon {
                             source: "applications-games"
                             width: 32
                             height: 32
                             color: "#003B5C"
                         }
                         
                         Column {
                             Text {
                                 text: i18n("GameMode Daemon")
                                 font.family: "Inter Variable"
                                 font.weight: Font.SemiBold
                                 font.pixelSize: 16
                                 color: "#E8EBEF"
                             }
                             Text {
                                 text: i18n("Automatically optimizes CPU/GPU for games")
                                 font.family: "Inter Variable"
                                 font.pixelSize: 12
                                 color: "#A8B0B8"
                             }
                         }
                         
                         Item { Layout.fillWidth: true }
                         
                         StatusIndicator {
                             id: gamemodeStatus
                             status: SystemService.serviceStatus("gamemoded") === "active" ? "active" : "inactive"
                         }
                     }
                     
                     Row {
                         spacing: 12
                         
                         ActionButton {
                             text: gamemodeStatus.status === "active" ? qsTr("Stop GameMode") : qsTr("Start GameMode")
                             variant: "primary"
                             onClicked: {
                                 if (gamemodeStatus.status === "active") {
                                     SystemService.disableService("gamemoded")
                                 } else {
                                     SystemService.enableService("gamemoded")
                                 }
                                 gamemodeStatus.status = SystemService.serviceStatus("gamemoded") === "active" ? "active" : "inactive"
                             }
                         }
                         
                         ActionButton {
                             text: qsTr("Restart")
                             variant: "secondary"
                             onClicked: {
                                 SystemService.restartService("gamemoded")
                                 gamemodeStatus.status = SystemService.serviceStatus("gamemoded") === "active" ? "active" : "inactive"
                             }
                         }
                     }
                     
                     // GameMode config summary
                     Grid {
                         columns: 2
                         columnSpacing: 24
                         rowSpacing: 8
                         
                         DetailItem { label: qsTr("CPU Governor"); value: SystemService.currentCpuGovernor() }
                         DetailItem { label: qsTr("GPU Performance"); value: "High (when active)" }
                         DetailItem { label: qsTr("I/O Priority"); value: "High (when active)" }
                         DetailItem { label: qsTr("Screensaver Inhibit"); value: "Enabled" }
                     }
                 }
             }
         }
         
         // CPU Governor
         Kirigami.Card {
             border: false
             background: Rectangle {
                 color: "#161A1D"
                 border.color: "#1F262B"
                 border.width: 1
                 radius: 12
             }
             contentItem: Item {
                 width: parent.width
                 implicitHeight: column.implicitHeight + 24
                 
                 Column {
                     id: column
                     width: parent.width
                     spacing: 12
                     
                     Row {
                         spacing: 12
                         
                         Kirigami.Icon {
                             source: "cpu"
                             width: 28
                             height: 28
                             color: "#007BB5"
                         }
                         
                         Column {
                             Text {
                                 text: i18n("CPU Governor")
                                 font.family: "Inter Variable"
                                 font.weight: Font.SemiBold
                                 font.pixelSize: 16
                                 color: "#E8EBEF"
                             }
                             Text {
                                 text: i18n("Control CPU frequency scaling behavior")
                                 font.family: "Inter Variable"
                                 font.pixelSize: 12
                                 color: "#A8B0B8"
                             }
                         }
                     }
                     
                     Row {
                         spacing: 8
                         
                         Repeater {
                             model: ["performance", "schedutil", "powersave", "ondemand", "conservative"]
                             delegate: ActionButton {
                                 text: modelData
                                 variant: SystemService.currentCpuGovernor() === modelData ? "primary" : "secondary"
                                 onClicked: {
                                     SystemService.setCpuGovernor(modelData)
                                     governorText.text = SystemService.currentCpuGovernor()
                                 }
                             }
                         }
                     }
                     
                     Text {
                         id: governorText
                         text: qsTr("Current: %1").arg(SystemService.currentCpuGovernor())
                         font.family: "Inter Variable"
                         font.pixelSize: 12
                         color: "#A8B0B8"
                     }
                 }
             }
         }
         
         // Performance Tuning
         Kirigami.Card {
             border: false
             background: Rectangle {
                 color: "#161A1D"
                 border.color: "#1F262B"
                 border.width: 1
                 radius: 12
             }
             contentItem: Item {
                 width: parent.width
                 implicitHeight: column.implicitHeight + 24
                 
                 Column {
                     id: column
                     width: parent.width
                     spacing: 12
                     
                     Row {
                         spacing: 12
                         
                         Kirigami.Icon {
                             source: "preferences-system"
                             width: 28
                             height: 28
                             color: "#10B981"
                         }
                         
                         Column {
                             Text {
                                 text: i18n("System Tuning")
                                 font.family: "Inter Variable"
                                 font.weight: Font.SemiBold
                                 font.pixelSize: 16
                                 color: "#E8EBEF"
                             }
                             Text {
                                 text: i18n("Apply gaming-optimized sysctl parameters")
                                 font.family: "Inter Variable"
                                 font.pixelSize: 12
                                 color: "#A8B0B8"
                             }
                         }
                     }
                     
                     Grid {
                         columns: 2
                         columnSpacing: 16
                         rowSpacing: 12
                         
                         TuningToggle {
                             label: qsTr("Low Latency Network")
                             description: qsTr("Optimize TCP/UDP for gaming")
                             sysctlKey: "net.ipv4.tcp_fastopen"
                             sysctlValue: "3"
                         }
                         
                         TuningToggle {
                             label: qsTr("Scheduler Autogroup")
                             description: qsTr("Disable for better gaming performance")
                             sysctlKey: "kernel.sched_autogroup_enabled"
                             sysctlValue: "0"
                         }
                         
                         TuningToggle {
                             label: qsTr("Transparent Huge Pages")
                             description: qsTr("Set to madvise for games")
                             sysctlKey: "vm.transparent_hugepage"
                             sysctlValue: "madvise"
                         }
                         
                         TuningToggle {
                             label: qsTr("ZRAM/ZSWAP")
                             description: qsTr("Compressed swap in RAM")
                             sysctlKey: "vm.zswap.enabled"
                             sysctlValue: "1"
                         }
                     }
                     
                     ActionButton {
                         text: qsTr("Apply All Gaming Tunables")
                         variant: "primary"
                         onClicked: {
                             applyAllTunables()
                         }
                     }
                 }
             }
             
             function applyAllTunables() {
                 var tunables = {
                     "vm.swappiness": "10",
                     "vm.vfs_cache_pressure": "50",
                     "vm.zswap.enabled": "1",
                     "vm.zswap.compressor": "zstd",
                     "vm.zswap.zpool": "z3fold",
                     "net.ipv4.tcp_fastopen": "3",
                     "kernel.sched_autogroup_enabled": "0",
                     "vm.transparent_hugepage": "madvise"
                 }
                 
                 for (var key in tunables) {
                     SystemService.applySysctl(key, tunables[key])
                 }
             }
         }
         
         // MangoHud / vkBasalt
         Kirigami.Card {
             border: false
             background: Rectangle {
                 color: "#161A1D"
                 border.color: "#1F262B"
                 border.width: 1
                 radius: 12
             }
             contentItem: Item {
                 width: parent.width
                 implicitHeight: column.implicitHeight + 24
                 
                 Column {
                     id: column
                     width: parent.width
                     spacing: 12
                     
                     Row {
                         spacing: 12
                         
                         Kirigami.Icon {
                             source: "utilities-system-monitor"
                             width: 28
                             height: 28
                             color: "#F59E0B"
                         }
                         
                         Column {
                             Text {
                                 text: i18n("Overlay & Post-Processing")
                                 font.family: "Inter Variable"
                                 font.weight: Font.SemiBold
                                 font.pixelSize: 16
                                 color: "#E8EBEF"
                             }
                             Text {
                                 text: i18n("MangoHud overlay and vkBasalt effects")
                                 font.family: "Inter Variable"
                                 font.pixelSize: 12
                                 color: "#A8B0B8"
                             }
                         }
                     }
                     
                     Grid {
                         columns: 2
                         columnSpacing: 16
                         rowSpacing: 12
                         
                         OverlayItem {
                             name: "MangoHud"
                             description: "FPS, frametime, GPU/CPU stats overlay"
                             envVar: "MANGOHUD=1"
                             installed: true
                         }
                         
                         OverlayItem {
                             name: "vkBasalt"
                             description: "CAS sharpening, FXAA, SMAA post-processing"
                             envVar: "ENABLE_VKBASALT=1"
                             installed: true
                         }
                         
                         OverlayItem {
                             name: "GOverlay"
                             description: "GUI for MangoHud/vkBasalt configuration"
                             envVar: ""
                             installed: false
                         }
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
         Column { anchors.fill: parent; spacing: 2
             Text { text: label; font.family: "Inter Variable"; font.pixelSize: 11; color: "#6B7680" }
             Text { text: value; font.family: "Inter Variable"; font.weight: Font.Medium; font.pixelSize: 13; color: "#E8EBEF"; elide: Text.ElideRight }
         }
     }
 }
 
 Component {
     id: TuningToggle
     Item {
         width: parent.width / 2 - 8
         implicitHeight: 64
         property string label: ""
         property string description: ""
         property string sysctlKey: ""
         property string sysctlValue: ""
         
         Column {
             anchors.fill: parent
             spacing: 4
             
             Row {
                 spacing: 8
                 Text {
                     text: label
                     font.family: "Inter Variable"
                     font.weight: Font.Medium
                     font.pixelSize: 13
                     color: "#E8EBEF"
                 }
                 Item { Layout.fillWidth: true }
                 Switch {
                     checked: SystemService.readSysctl(sysctlKey) === sysctlValue
                     onToggled: {
                         if (checked) SystemService.applySysctl(sysctlKey, sysctlValue)
                     }
                 }
             }
             Text {
                 text: description
                 font.family: "Inter Variable"
                 font.pixelSize: 11
                 color: "#6B7680"
                 wrapMode: Text.Wrap
             }
         }
     }
 }
 
 Component {
     id: OverlayItem
     Item {
         width: parent.width / 2 - 8
         implicitHeight: 80
         property string name: ""
         property string description: ""
         property string envVar: ""
         property bool installed: false
         
         Kirigami.Card {
             anchors.fill: parent
             anchors.margins: 4
             border: false
             background: Rectangle { color: "#161A1D"; border.color: "#1F262B"; border.width: 1; radius: 8 }
             contentItem: Item {
                 anchors.fill: parent
                 padding: 8
                 
                 Column {
                     anchors.fill: parent
                     spacing: 4
                     
                     Row {
                         spacing: 8
                         Text {
                             text: name
                             font.family: "Inter Variable"
                             font.weight: Font.SemiBold
                             font.pixelSize: 13
                             color: "#E8EBEF"
                         }
                         Item { Layout.fillWidth: true }
                         StatusIndicator {
                             status: installed ? "active" : "inactive"
                             text: installed ? qsTr("Installed") : qsTr("Not Installed")
                         }
                     }
                     
                     Text {
                         text: description
                         font.family: "Inter Variable"
                         font.pixelSize: 11
                         color: "#A8B0B8"
                         wrapMode: Text.Wrap
                     }
                     
                     Text {
                         text: envVar
                         font.family: "JetBrains Mono"
                         font.pixelSize: 10
                         color: "#007BB5"
                         visible: envVar !== ""
                     }
                 }
             }
         }
     }
 }
