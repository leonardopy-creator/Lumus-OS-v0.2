 import QtQuick 2.15
 import QtQuick.Controls 2.15
 import QtQuick.Layouts 1.15
 import org.kde.kirigami 2.20 as Kirigami
 import org.lumus.settings 1.0
 import "../components"
 
 Kirigami.ScrollablePage {
     id: page
     title: i18n("Kernel")
     
     Kirigami.PageHeader {
         title: i18n("Kernel Management")
         description: i18n("Manage installed kernels and boot configuration")
     }
     
     Column {
         width: parent.width
         spacing: 16
         padding: Kirigami.Units.largeSpacing
         
         // Running kernel info
         Kirigami.Card {
             border: false
             background: Rectangle { color: "#161A1D"; border.color: "#003B5C"; border.width: 2; radius: 12 }
             contentItem: Item {
                 width: parent.width
                 implicitHeight: 80
                 
                 Row {
                     anchors.centerIn: parent
                     spacing: 16
                     
                     Kirigami.Icon {
                         source: "preferences-system"
                         width: 36
                         height: 36
                         color: "#003B5C"
                     }
                     
                     Column {
                         Text {
                             text: i18n("Running Kernel")
                             font.family: "Inter Variable"
                             font.pixelSize: 12
                             color: "#A8B0B8"
                         }
                         Text {
                             id: runningKernelText
                             text: KernelModel.runningKernel()
                             font.family: "JetBrains Mono"
                             font.weight: Font.SemiBold
                             font.pixelSize: 18
                             color: "#E8EBEF"
                         }
                     }
                     
                     Item { Layout.fillWidth: true }
                     
                     StatusIndicator {
                         status: "active"
                         text: qsTr("Active")
                     }
                 }
             }
         }
         
         // Recommended kernel
         Kirigami.Card {
             visible: KernelModel.recommendedKernel() !== KernelModel.runningKernel()
             border: false
             background: Rectangle { color: "#161A1D"; border.color: "#F59E0B"; border.width: 1; radius: 12 }
             contentItem: Item {
                 width: parent.width
                 implicitHeight: 64
                 
                 Row {
                     anchors.centerIn: parent
                     spacing: 12
                     
                     Kirigami.Icon { source: "dialog-information"; width: 24; height: 24; color: "#F59E0B" }
                     
                     Column {
                         Text { text: i18n("Recommended Kernel"); font.family: "Inter Variable"; font.weight: Font.SemiBold; font.pixelSize: 14; color: "#E8EBEF" }
                         Text { text: KernelModel.recommendedKernel(); font.family: "JetBrains Mono"; font.pixelSize: 13; color: "#A8B0B8" }
                     }
                     
                     Item { Layout.fillWidth: true }
                     
                     ActionButton {
                         text: qsTr("Set as Default")
                         variant: "primary"
                         onClicked: {
                             KernelModel.setDefaultKernel(KernelModel.recommendedKernel())
                         }
                     }
                 }
             }
         }
         
         // Installed kernels
         Kirigami.Card {
             border: false
             background: Rectangle { color: "#161A1D"; border.color: "#1F262B"; border.width: 1; radius: 12 }
             contentItem: Item {
                 width: parent.width
                 implicitHeight: listView.implicitHeight + 64
                 
                 Column {
                     width: parent.width
                     spacing: 12
                     
                     Row {
                         spacing: 12
                         Kirigami.Icon { source: "system-run"; width: 24; height: 24; color: "#A8B0B8" }
                         Text { text: i18n("Installed Kernels"); font.family: "Inter Variable"; font.weight: Font.SemiBold; font.pixelSize: 16; color: "#E8EBEF" }
                         Item { Layout.fillWidth: true }
                         ActionButton { text: qsTr("Refresh"); variant: "secondary"; onClicked: KernelModel.refresh() }
                     }
                     
                     ListView {
                         id: listView
                         width: parent.width
                         height: 350
                         clip: true
                         model: KernelModel.kernels()
                         spacing: 4
                         
                         delegate: KernelDelegate {}
                     }
                 }
             }
         }
         
         // Install new kernel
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
                         Kirigami.Icon { source: "list-add"; width: 24; height: 24; color: "#10B981" }
                         Column {
                             Text { text: i18n("Install New Kernel"); font.family: "Inter Variable"; font.weight: Font.SemiBold; font.pixelSize: 16; color: "#E8EBEF" }
                             Text { text: i18n("Install additional kernels from Lumus repository"); font.family: "Inter Variable"; font.pixelSize: 12; color: "#A8B0B8" }
                         }
                     }
                     
                     Row {
                         spacing: 8
                         
                         ComboBox {
                             id: kernelVersionCombo
                             model: ["6.11-lumus", "6.6-lts", "6.1-lts"]
                             width: 200
                             delegate: ItemDelegate { width: kernelVersionCombo.width; height: 36; text: modelData; font.family: "Inter Variable"; font.pixelSize: 13; color: "#E8EBEF"; highlighted: kernelVersionCombo.highlightedIndex === index; onClicked: { kernelVersionCombo.currentIndex = index; kernelVersionCombo.popup.close() } }
                             contentItem: Text { text: kernelVersionCombo.currentText; color: "#E8EBEF"; font.family: "Inter Variable"; leftPadding: 12; verticalAlignment: Text.AlignVCenter }
                         }
                         
                         ActionButton {
                             text: qsTr("Install")
                             variant: "primary"
                             loading: kernelInstalling
                             onClicked: {
                                 kernelInstalling = true
                                 KernelModel.installKernel(kernelVersionCombo.currentText)
                             }
                         }
                     }
                     
                     Row {
                         spacing: 8
                         
                         ActionButton { text: qsTr("Remove Selected"); variant: "danger"; visible: selectedKernel && !selectedKernel.isRunning; onClicked: KernelModel.removeKernel(selectedKernel.version) }
                         ActionButton { text: qsTr("Set as Default"); variant: "primary"; visible: selectedKernel && !selectedKernel.isRunning; onClicked: KernelModel.setDefaultKernel(selectedKernel.version) }
                     }
                 }
             }
             
             property bool kernelInstalling: false
             property var selectedKernel: null
         }
     }
     
     Connections {
         target: KernelModel
         onOperationFinished: (op, success, message) => {
             if (op === "install") page.kernelInstalling = false
         }
     }
 }
 
 Component {
     id: KernelDelegate
     
     Kirigami.Card {
         width: parent.width
         height: 64
         border: false
         background: Rectangle { color: model.isRunning ? "#0D0F11" : "#161A1D"; border.color: model.isRunning ? "#003B5C" : "#1F262B"; border.width: model.isRunning ? 2 : 1; radius: 8 }
         contentItem: Item {
             anchors.fill: parent
             padding: 12
             
             Row {
                 anchors.fill: parent
                 spacing: 12
                 
                 // Flavor badge
                 Rectangle {
                     width: 60
                     height: 28
                     radius: 14
                     color: {
                         switch (model.flavor) {
                             case "lumus": "#003B5C"
                             case "lts": "#10B981"
                             default: "#6B7680"
                         }
                     }
                     Text {
                         anchors.centerIn: parent
                         text: model.flavor.toUpperCase()
                         font.family: "Inter Variable"
                         font.weight: Font.Bold
                         font.pixelSize: 10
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
                             text: model.version
                             font.family: "JetBrains Mono"
                             font.weight: Font.Medium
                             font.pixelSize: 13
                             color: "#E8EBEF"
                         }
                         Text {
                             text: model.description
                             font.family: "Inter Variable"
                             font.pixelSize: 12
                             color: "#A8B0B8"
                         }
                         Text {
                             text: model.installDate
                             font.family: "JetBrains Mono"
                             font.pixelSize: 11
                             color: "#6B7680"
                         }
                     }
                     
                     // Status row
                     Row {
                         spacing: 8
                         StatusIndicator {
                             status: model.isRunning ? "active" : "inactive"
                             text: model.isRunning ? qsTr("Running") : qsTr("Installed")
                         }
                     }
                 }
                 
                 // Actions
                 Row {
                     spacing: 8
                     
                     ActionButton {
                         text: qsTr("Set Default")
                         variant: "primary"
                         visible: !model.isRunning
                         onClicked: {
                             page.selectedKernel = model
                             KernelModel.setDefaultKernel(model.version)
                         }
                     }
                     
                     ActionButton {
                         text: qsTr("Remove")
                         variant: "danger"
                         visible: !model.isRunning && model.flavor !== "lumus" // Protect Lumus kernel
                         onClicked: {
                             page.selectedKernel = model
                             KernelModel.removeKernel(model.version)
                         }
                     }
                 }
             }
         }
     }
 }
