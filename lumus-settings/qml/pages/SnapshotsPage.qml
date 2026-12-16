 import QtQuick 2.15
 import QtQuick.Controls 2.15
 import QtQuick.Layouts 1.15
 import org.kde.kirigami 2.20 as Kirigami
 import org.lumus.settings 1.0
 import "../components"
 
 Kirigami.ScrollablePage {
     id: page
     title: i18n("Snapshots")
     
     Kirigami.PageHeader {
         title: i18n("Btrfs Snapshots")
         description: i18n("Manage system snapshots and rollback points")
     }
     
     Column {
         width: parent.width
         spacing: 16
         padding: Kirigami.Units.largeSpacing
         
         // Config selector
         Kirigami.Card {
             border: false
             background: Rectangle { color: "#161A1D"; border.color: "#1F262B"; border.width: 1; radius: 12 }
             contentItem: Item {
                 width: parent.width
                 implicitHeight: 56
                 
                 Row {
                     anchors.centerIn: parent
                     spacing: 12
                     
                     Kirigami.Icon {
                         source: "drive-harddisk"
                         width: 24
                         height: 24
                         color: "#003B5C"
                         anchors.verticalCenter: parent.verticalCenter
                     }
                     
                     Text {
                         text: i18n("Configuration:")
                         font.family: "Inter Variable"
                         font.pixelSize: 13
                         color: "#A8B0B8"
                         anchors.verticalCenter: parent.verticalCenter
                     }
                     
                     ComboBox {
                         id: configCombo
                         model: SnapshotModel.configs()
                         width: 200
                         currentIndex: 0
                         onCurrentIndexChanged: {
                             currentConfig = model[currentIndex].name
                         }
                         delegate: ItemDelegate {
                             width: configCombo.width
                             height: 36
                             text: modelData.displayName
                             font.family: "Inter Variable"
                             font.pixelSize: 13
                             color: "#E8EBEF"
                             highlighted: configCombo.highlightedIndex === index
                             onClicked: {
                                 configCombo.currentIndex = index
                                 configCombo.popup.close()
                             }
                         }
                         indicator: Canvas {
                             width: 16; height: 16
                             onPaint: {
                                 var ctx = getContext("2d")
                                 ctx.fillStyle = "#003B5C"
                                 ctx.beginPath(); ctx.moveTo(4, 6); ctx.lineTo(8, 10); ctx.lineTo(12, 6); ctx.stroke()
                             }
                         }
                         contentItem: Text {
                             text: configCombo.currentText
                             color: "#E8EBEF"
                             font.family: "Inter Variable"
                             font.pixelSize: 13
                             leftPadding: 12
                             verticalAlignment: Text.AlignVCenter
                         }
                     }
                     
                     Item { Layout.fillWidth: true }
                     
                     // Config info
                     Text {
                         id: configInfoText
                         text: ""
                         font.family: "Inter Variable"
                         font.pixelSize: 11
                         color: "#6B7680"
                         anchors.verticalCenter: parent.verticalCenter
                     }
                 }
             }
         }
         
         // Create snapshot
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
                         
                         Kirigami.Icon {
                             source: "list-add"
                             width: 24
                             height: 24
                             color: "#10B981"
                         }
                         
                         Column {
                             Text {
                                 text: i18n("Create New Snapshot")
                                 font.family: "Inter Variable"
                                 font.weight: Font.SemiBold
                                 font.pixelSize: 16
                                 color: "#E8EBEF"
                             }
                             Text {
                                 text: i18n("Create a manual snapshot before system changes")
                                 font.family: "Inter Variable"
                                 font.pixelSize: 12
                                 color: "#A8B0B8"
                             }
                         }
                     }
                     
                     Row {
                         spacing: 12
                         
                         TextField {
                             id: snapshotDesc
                             placeholderText: qsTr("Description (e.g., 'Before driver update')")
                             Layout.fillWidth: true
                             background: Rectangle { color: "#0D0F11"; border.color: "#1F262B"; border.width: 1; radius: 8 }
                             padding: 10
                             color: "#E8EBEF"
                             font.family: "Inter Variable"
                         }
                         
                         ComboBox {
                             id: snapshotType
                             model: ["single", "pre", "post"]
                             width: 120
                             delegate: ItemDelegate {
                                 width: snapshotType.width; height: 36
                                 text: modelData
                                 font.family: "Inter Variable"; font.pixelSize: 13; color: "#E8EBEF"
                                 highlighted: snapshotType.highlightedIndex === index
                                 onClicked: { snapshotType.currentIndex = index; snapshotType.popup.close() }
                             }
                             contentItem: Text { text: snapshotType.currentText; color: "#E8EBEF"; font.family: "Inter Variable"; leftPadding: 12; verticalAlignment: Text.AlignVCenter }
                         }
                         
                         ActionButton {
                             text: qsTr("Create")
                             variant: "primary"
                             onClicked: {
                                 SnapshotModel.createSnapshot(currentConfig, snapshotDesc.text, snapshotType.currentText)
                                 snapshotDesc.text = ""
                             }
                         }
                     }
                 }
             }
         }
         
         // Snapshots list
         Kirigami.Card {
             border: false
             background: Rectangle { color: "#161A1D"; border.color: "#1F262B"; border.width: 1; radius: 12 }
             contentItem: Item {
                 width: parent.width
                 implicitHeight: listView.implicitHeight + 24
                 
                 Column {
                     width: parent.width
                     spacing: 8
                     
                     Row {
                         spacing: 12
                         Kirigami.Icon { source: "view-history"; width: 24; height: 24; color: "#A8B0B8" }
                         Text { text: i18n("Snapshots"); font.family: "Inter Variable"; font.weight: Font.SemiBold; font.pixelSize: 16; color: "#E8EBEF" }
                         Item { Layout.fillWidth: true }
                         ActionButton { text: qsTr("Refresh"); variant: "secondary"; onClicked: SnapshotModel.refresh() }
                     }
                     
                     ListView {
                         id: listView
                         width: parent.width
                         height: 400
                         clip: true
                         model: SnapshotModel.snapshots(currentConfig)
                         spacing: 4
                         
                         delegate: SnapshotDelegate {}
                     }
                     
                     // Empty state
                     Item {
                         width: parent.width
                         height: 100
                         visible: listView.count === 0
                         Column { anchors.centerIn: parent; spacing: 8
                             Kirigami.Icon { source: "view-history"; width: 48; height: 48; color: "#6B7680" }
                             Text { text: i18n("No snapshots found"); font.family: "Inter Variable"; font.pixelSize: 14; color: "#A8B0B8" }
                             Text { text: i18n("Create your first snapshot above"); font.family: "Inter Variable"; font.pixelSize: 12; color: "#6B7680" }
                         }
                     }
                 }
             }
         }
     }
     
     property string currentConfig: "root"
     
     // Update config info text
     onCurrentConfigChanged: {
         var info = SnapshotModel.configInfo(currentConfig)
         configInfoText.text = qsTr("Mount: %1 | Snapshots: %2").arg(info.mountPoint, info.count)
     }
     
     Component.onCompleted: {
         var info = SnapshotModel.configInfo(currentConfig)
         configInfoText.text = qsTr("Mount: %1 | Snapshots: %2").arg(info.mountPoint, info.count)
     }
 }
 
 Component {
     id: SnapshotDelegate
     
     Kirigami.Card {
         width: parent.width
         height: 64
         border: false
         background: Rectangle { color: "#0D0F11"; border.color: "#1F262B"; border.width: 1; radius: 8 }
         contentItem: Item {
             anchors.fill: parent
             padding: 12
             
             Row {
                 anchors.fill: parent
                 spacing: 12
                 
                 // Snapshot type icon
                 Rectangle {
                     width: 32
                     height: 32
                     radius: 6
                     color: {
                         switch (model.type) {
                             case "timeline": "#003B5C"
                             case "pre": "#F59E0B"
                             case "post": "#10B981"
                             default: "#007BB5"
                         }
                     }
                     Text {
                         anchors.centerIn: parent
                         text: model.type.charAt(0).toUpperCase()
                         font.family: "Inter Variable"
                         font.weight: Font.Bold
                         font.pixelSize: 12
                         color: "#E8EBEF"
                     }
                 }
                 
                 // Info
                 Column {
                     spacing: 2
                     Layout.fillWidth: true
                     
                     Row {
                         spacing: 8
                         Text {
                             text: "#" + model.number
                             font.family: "JetBrains Mono"
                             font.weight: Font.Medium
                             font.pixelSize: 13
                             color: "#E8EBEF"
                         }
                         Text {
                             text: model.date
                             font.family: "Inter Variable"
                             font.pixelSize: 12
                             color: "#A8B0B8"
                         }
                         Text {
                             text: model.sizeHuman
                             font.family: "JetBrains Mono"
                             font.pixelSize: 11
                             color: "#6B7680"
                         }
                     }
                     
                     Text {
                         text: model.description
                         font.family: "Inter Variable"
                         font.pixelSize: 12
                         color: "#E8EBEF"
                         elide: Text.ElideRight
                     }
                 }
                 
                 // Actions
                 Row {
                     spacing: 8
                     
                     ActionButton {
                         text: qsTr("Rollback")
                         variant: "secondary"
                         visible: !model.isCurrent
                         onClicked: {
                             SnapshotModel.rollbackSnapshot(currentConfig, model.number)
                         }
                     }
                     
                     ActionButton {
                         text: qsTr("Delete")
                         variant: "danger"
                         visible: !model.isCurrent
                         onClicked: {
                             SnapshotModel.deleteSnapshot(currentConfig, model.number)
                         }
                     }
                 }
             }
         }
     }
 }
