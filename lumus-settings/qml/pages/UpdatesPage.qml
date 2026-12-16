 import QtQuick 2.15
 import QtQuick.Controls 2.15
 import QtQuick.Layouts 1.15
 import org.kde.kirigami 2.20 as Kirigami
 import org.lumus.settings 1.0
 import "../components"
 
 Kirigami.ScrollablePage {
     id: page
     title: i18n("Updates")
     
     Kirigami.PageHeader {
         title: i18n("System Updates")
         description: i18n("Keep your system and Flatpaks up to date")
     }
     
     Column {
         width: parent.width
         spacing: 16
         padding: Kirigami.Units.largeSpacing
         
         // Update summary
         Kirigami.Card {
             border: false
             background: Rectangle { color: "#161A1D"; border.color: "#1F262B"; border.width: 1; radius: 12 }
             contentItem: Item {
                 width: parent.width
                 implicitHeight: 80
                 
                 Row {
                     anchors.centerIn: parent
                     spacing: 24
                     
                     // APT updates
                     Column {
                         spacing: 4
                         Row { spacing: 8
                             Kirigami.Icon { source: "system-software-update"; width: 24; height: 24; color: "#003B5C" }
                             Text { text: i18n("APT Packages"); font.family: "Inter Variable"; font.weight: Font.SemiBold; font.pixelSize: 14; color: "#E8EBEF" }
                         }
                         Text {
                             text: PackageModel.aptUpdatesCount
                             font.family: "JetBrains Mono"
                             font.weight: Font.Bold
                             font.pixelSize: 28
                             color: PackageModel.aptUpdatesCount > 0 ? "#F59E0B" : "#10B981"
                         }
                     }
                     
                     Rectangle { width: 1; height: 50; color: "#1F262B" }
                     
                     // Flatpak updates
                     Column {
                         spacing: 4
                         Row { spacing: 8
                             Kirigami.Icon { source: "flatpak"; width: 24; height: 24; color: "#10B981" }
                             Text { text: i18n("Flatpaks"); font.family: "Inter Variable"; font.weight: Font.SemiBold; font.pixelSize: 14; color: "#E8EBEF" }
                         }
                         Text {
                             text: PackageModel.flatpakUpdatesCount
                             font.family: "JetBrains Mono"
                             font.weight: Font.Bold
                             font.pixelSize: 28
                             color: PackageModel.flatpakUpdatesCount > 0 ? "#F59E0B" : "#10B981"
                         }
                     }
                     
                     Rectangle { width: 1; height: 50; color: "#1F262B" }
                     
                     // Security updates
                     Column {
                         spacing: 4
                         Row { spacing: 8
                             Kirigami.Icon { source: "security-high"; width: 24; height: 24; color: "#EF4444" }
                             Text { text: i18n("Security"); font.family: "Inter Variable"; font.weight: Font.SemiBold; font.pixelSize: 14; color: "#E8EBEF" }
                         }
                         Text {
                             text: PackageModel.securityUpdatesCount
                             font.family: "JetBrains Mono"
                             font.weight: Font.Bold
                             font.pixelSize: 28
                             color: PackageModel.securityUpdatesCount > 0 ? "#EF4444" : "#10B981"
                         }
                     }
                 }
             }
         }
         
         // Actions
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
                         Kirigami.Icon { source: "view-refresh"; width: 24; height: 24; color: "#A8B0B8" }
                         Text { text: i18n("Actions"); font.family: "Inter Variable"; font.weight: Font.SemiBold; font.pixelSize: 16; color: "#E8EBEF" }
                     }
                     
                     Row {
                         spacing: 12
                         
                         ActionButton {
                             text: qsTr("Check for Updates")
                             variant: "primary"
                             loading: checkingUpdates
                             onClicked: {
                                 checkingUpdates = true
                                 PackageService.refresh()
                                 // Simulate async
                                 Qt.callLater(() => checkingUpdates = false)
                             }
                         }
                         
                         ActionButton {
                             text: qsTr("Update All")
                             variant: "primary"
                             loading: updatingAll
                             enabled: (PackageModel.aptUpdatesCount + PackageModel.flatpakUpdatesCount) > 0
                             onClicked: {
                                 updatingAll = true
                                 PackageService.upgradeAll()
                             }
                         }
                         
                         ActionButton {
                             text: qsTr("Update APT Only")
                             variant: "secondary"
                             enabled: PackageModel.aptUpdatesCount > 0
                             onClicked: {
                                 // Run apt upgrade
                             }
                         }
                         
                         ActionButton {
                             text: qsTr("Update Flatpaks Only")
                             variant: "secondary"
                             enabled: PackageModel.flatpakUpdatesCount > 0
                             onClicked: {
                                 // Run flatpak update
                             }
                         }
                     }
                 }
             }
             
             property bool checkingUpdates: false
             property bool updatingAll: false
         }
         
         // APT Updates list
         Kirigami.Card {
             visible: PackageModel.aptUpdatesCount > 0
             border: false
             background: Rectangle { color: "#161A1D"; border.color: "#1F262B"; border.width: 1; radius: 12 }
             contentItem: Item {
                 width: parent.width
                 implicitHeight: listView.implicitHeight + 48
                 
                 Column {
                     width: parent.width
                     spacing: 8
                     
                     Row {
                         spacing: 12
                         Kirigami.Icon { source: "package-manager"; width: 24; height: 24; color: "#003B5C" }
                         Text { text: i18n("APT Package Updates (%1)").arg(PackageModel.aptUpdatesCount); font.family: "Inter Variable"; font.weight: Font.SemiBold; font.pixelSize: 16; color: "#E8EBEF" }
                         Item { Layout.fillWidth: true }
                     }
                     
                     ListView {
                         id: listView
                         width: parent.width
                         height: 300
                         clip: true
                         model: PackageModel.aptUpdates
                         spacing: 4
                         
                         delegate: UpdateDelegate {}
                     }
                 }
             }
         }
         
         // Flatpak Updates list
         Kirigami.Card {
             visible: PackageModel.flatpakUpdatesCount > 0
             border: false
             background: Rectangle { color: "#161A1D"; border.color: "#1F262B"; border.width: 1; radius: 12 }
             contentItem: Item {
                 width: parent.width
                 implicitHeight: listView.implicitHeight + 48
                 
                 Column {
                     width: parent.width
                     spacing: 8
                     
                     Row {
                         spacing: 12
                         Kirigami.Icon { source: "flatpak"; width: 24; height: 24; color: "#10B981" }
                         Text { text: i18n("Flatpak Updates (%1)").arg(PackageModel.flatpakUpdatesCount); font.family: "Inter Variable"; font.weight: Font.SemiBold; font.pixelSize: 16; color: "#E8EBEF" }
                         Item { Layout.fillWidth: true }
                     }
                     
                     ListView {
                         id: listView
                         width: parent.width
                         height: 300
                         clip: true
                         model: PackageModel.flatpakUpdates
                         spacing: 4
                         
                         delegate: UpdateDelegate {}
                     }
                 }
             }
         }
         
         // Auto-updates settings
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
                         Kirigami.Icon { source: "preferences-system"; width: 24; height: 24; color: "#A8B0B8" }
                         Text { text: i18n("Automatic Updates"); font.family: "Inter Variable"; font.weight: Font.SemiBold; font.pixelSize: 16; color: "#E8EBEF" }
                     }
                     
                     Grid {
                         columns: 2
                         columnSpacing: 16
                         rowSpacing: 12
                         
                         AutoUpdateToggle { label: qsTr("Security Updates"); description: qsTr("Automatically install security updates"); key: "unattended.security" }
                         AutoUpdateToggle { label: qsTr("Regular Updates"); description: qsTr("Automatically install all updates"); key: "unattended.regular" }
                         AutoUpdateToggle { label: qsTr("Flatpak Updates"); description: qsTr("Automatically update Flatpaks"); key: "unattended.flatpak" }
                         AutoUpdateToggle { label: qsTr("Cleanup"); description: qsTr("Automatically remove unused packages"); key: "unattended.cleanup" }
                     }
                 }
             }
         }
         
         // Flatpak remotes
         Kirigami.Card {
             border: false
             background: Rectangle { color: "#161A1D"; border.color: "#1F262B"; border.width: 1; radius: 12 }
             contentItem: Item {
                 width: parent.width
                 implicitHeight: listView.implicitHeight + 48
                 
                 Column {
                     width: parent.width
                     spacing: 8
                     
                     Row {
                         spacing: 12
                         Kirigami.Icon { source: "network-server"; width: 24; height: 24; color: "#A8B0B8" }
                         Text { text: i18n("Flatpak Remotes"); font.family: "Inter Variable"; font.weight: Font.SemiBold; font.pixelSize: 16; color: "#E8EBEF" }
                         Item { Layout.fillWidth: true }
                     }
                     
                     ListView {
                         id: listView
                         width: parent.width
                         height: 200
                         clip: true
                         model: PackageModel.flatpakRemotes()
                         spacing: 4
                         
                         delegate: RemoteDelegate {}
                     }
                 }
             }
         }
     }
     
     property bool checkingUpdates: false
     property bool updatingAll: false
     
     Connections {
         target: PackageService
         onOperationFinished: (op, pkg, success, message) => {
             if (op === "upgrade-all") updatingAll = false
         }
     }
 }
 
 Component {
     id: UpdateDelegate
     
     Kirigami.Card {
         width: parent.width
         height: 56
         border: false
         background: Rectangle { color: "#0D0F11"; border.color: "#1F262B"; border.width: 1; radius: 8 }
         contentItem: Item {
             anchors.fill: parent
             padding: 12
             
             Row {
                 anchors.fill: parent
                 spacing: 12
                 
                 Column { spacing: 2; Layout.fillWidth: true
                     Text { text: model.name; font.family: "Inter Variable"; font.weight: Font.Medium; font.pixelSize: 13; color: "#E8EBEF"; elide: Text.ElideRight }
                     Row { spacing: 8
                         Text { text: model.version; font.family: "JetBrains Mono"; font.pixelSize: 11; color: "#6B7680" }
                         Text { text: "→"; font.family: "Inter Variable"; font.pixelSize: 11; color: "#6B7680" }
                         Text { text: model.newVersion; font.family: "JetBrains Mono"; font.pixelSize: 11; color: "#007BB5"; font.weight: Font.Medium }
                     }
                 }
                 
                 Row { spacing: 8
                     ActionButton { text: qsTr("Update"); variant: "primary"; visible: !updating; onClicked: { updating = true; PackageService.upgradePackage(model.name) } }
                     ActionButton { text: qsTr("Skip"); variant: "ghost"; onClicked: { /* mark as held */ } }
                 }
             }
         }
         property bool updating: false
     }
 }
 
 Component {
     id: RemoteDelegate
     
     Kirigami.Card {
         width: parent.width
         height: 48
         border: false
         background: Rectangle { color: "#0D0F11"; border.color: "#1F262B"; border.width: 1; radius: 8 }
         contentItem: Item {
             anchors.fill: parent
             padding: 12
             
             Row {
                 anchors.fill: parent
                 spacing: 12
                 
                 Column { Layout.fillWidth: true
                     Text { text: model.name; font.family: "Inter Variable"; font.weight: Font.Medium; font.pixelSize: 13; color: "#E8EBEF" }
                     Text { text: model.url; font.family: "JetBrains Mono"; font.pixelSize: 11; color: "#6B7680"; elide: Text.ElideRight }
                 }
                 
                 Row { spacing: 8
                     Switch { checked: !model.disabled; onToggled: { checked ? PackageService.addFlatpakRemote(model.name, model.url) : PackageService.removeFlatpakRemote(model.name) } }
                     ActionButton { text: qsTr("Remove"); variant: "danger"; visible: !model.disabled; onClicked: PackageService.removeFlatpakRemote(model.name) }
                 }
             }
         }
     }
 }
 
 Component {
     id: AutoUpdateToggle
     Item {
         width: parent.width / 2 - 8
         implicitHeight: 56
         property string label: ""
         property string description: ""
         property string key: ""
         
         Column { anchors.fill: parent; spacing: 4
             Row { spacing: 8
                 Text { text: label; font.family: "Inter Variable"; font.weight: Font.Medium; font.pixelSize: 13; color: "#E8EBEF" }
                 Item { Layout.fillWidth: true }
                 Switch { checked: false; onToggled: { /* save to config */ } }
             }
             Text { text: description; font.family: "Inter Variable"; font.pixelSize: 11; color: "#6B7680"; wrapMode: Text.Wrap }
         }
     }
 }
 
 // PackageModel wrapper for easier access
 QtObject {
     id: PackageModel
     
     property int aptUpdatesCount: 0
     property int flatpakUpdatesCount: 0
     property int securityUpdatesCount: 0
     property var aptUpdates: []
     property var flatpakUpdates: []
     
     function refresh() {
         var updates = PackageService.updates()
         var apt = 0, flatpak = 0, security = 0
         var aptList = [], flatpakList = []
         
         for (var i = 0; i < updates.length; i++) {
             var u = updates[i]
             if (u.origin === "apt") {
                 apt++
                 aptList.push(u)
                 if (u.description && u.description.toLowerCase().includes("security")) security++
             } else if (u.origin === "flatpak") {
                 flatpak++
                 flatpakList.push(u)
             }
         }
         
         aptUpdatesCount = apt
         flatpakUpdatesCount = flatpak
         securityUpdatesCount = security
         aptUpdates = aptList
         flatpakUpdates = flatpakList
     }
     
     Component.onCompleted: refresh()
 }
