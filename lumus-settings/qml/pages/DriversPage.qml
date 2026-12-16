 import QtQuick 2.15
 import QtQuick.Controls 2.15
 import QtQuick.Layouts 1.15
 import org.kde.kirigami 2.20 as Kirigami
 import org.lumus.settings 1.0
 import "../components"
 
 Kirigami.ScrollablePage {
     id: page
     title: i18n("GPU Drivers")
     
     Kirigami.PageHeader {
         title: i18n("GPU Drivers")
         description: i18n("Manage graphics drivers for optimal gaming performance")
     }
     
     Column {
         id: content
         width: parent.width
         spacing: 16
         padding: Kirigami.Units.largeSpacing
         
         // No GPU detected message
         Kirigami.Card {
             visible: !GpuModel.hasNvidia && !GpuModel.hasAmd && !GpuModel.hasIntel
             border: false
             background: Rectangle {
                 color: "#161A1D"
                 border.color: "#EF4444"
                 border.width: 1
                 radius: 12
             }
             contentItem: Item {
                 implicitHeight: 80
                 width: parent.width
                 
                 Row {
                     anchors.centerIn: parent
                     spacing: 12
                     
                     Kirigami.Icon {
                         source: "dialog-warning"
                         width: 28
                         height: 28
                         color: "#EF4444"
                     }
                     
                     Column {
                         Text {
                             text: i18n("No GPU detected")
                             font.family: "Inter Variable"
                             font.weight: Font.SemiBold
                             font.pixelSize: 14
                             color: "#E8EBEF"
                         }
                         Text {
                             text: i18n("No supported graphics hardware found. Please check your hardware.")
                             font.family: "Inter Variable"
                             font.pixelSize: 12
                             color: "#A8B0B8"
                         }
                     }
                 }
             }
         }
         
         // NVIDIA Section
         Kirigami.Card {
             visible: GpuModel.hasNvidia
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
                     
                     // Header
                     Row {
                         spacing: 12
                         
                         Kirigami.Icon {
                             source: "video-display"
                             width: 32
                             height: 32
                             color: "#007BB5"
                         }
                         
                         Column {
                             Text {
                                 text: i18n("NVIDIA Graphics")
                                 font.family: "Inter Variable"
                                 font.weight: Font.SemiBold
                                 font.pixelSize: 16
                                 color: "#E8EBEF"
                             }
                             Text {
                                 text: i18n("Proprietary drivers for maximum performance")
                                 font.family: "Inter Variable"
                                 font.pixelSize: 12
                                 color: "#A8B0B8"
                             }
                         }
                         
                         Item { Layout.fillWidth: true }
                         
                         StatusIndicator {
                             status: nvidiaGpu.isActive ? "active" : "inactive"
                             text: nvidiaGpu.isActive ? qsTr("Active") : qsTr("Not Active")
                         }
                     }
                     
                     // GPU details
                     Repeater {
                         model: GpuModel.gpus()
                         delegate: Item {
                             visible: model.vendor === "nvidia"
                             implicitHeight: detailColumn.implicitHeight + 16
                             width: parent.width
                             
                             Column {
                                 id: detailColumn
                                 width: parent.width
                                 spacing: 8
                                 
                                 Grid {
                                     columns: 2
                                     columnSpacing: 24
                                     rowSpacing: 8
                                     
                                     DetailItem { label: qsTr("Device"); value: model.name }
                                     DetailItem { label: qsTr("PCI ID"); value: model.pciId }
                                     DetailItem { label: qsTr("Current Driver"); value: model.driver }
                                     DetailItem { label: qsTr("Recommended"); value: model.recommendedDriver }
                                 }
                             }
                         }
                     }
                     
                     // Action buttons
                     Row {
                         spacing: 12
                         
                         ActionButton {
                             text: nvidiaGpu.isActive ? qsTr("Reinstall") : qsTr("Install NVIDIA Driver")
                             variant: "primary"
                             loading: nvidiaInstalling
                             Layout.fillWidth: true
                             onClicked: {
                                 nvidiaInstalling = true
                                 GpuModel.installDriver("nvidia")
                             }
                         }
                         
                         ActionButton {
                             text: qsTr("Remove")
                             variant: "danger"
                             visible: nvidiaGpu.isActive
                             onClicked: {
                                 GpuModel.removeDriver("nvidia")
                             }
                         }
                     }
                 }
             }
             
             property bool nvidiaInstalling: false
             property var nvidiaGpu: GpuModel.gpus().find(g => g.vendor === "nvidia") || {isActive: false}
         }
         
         // AMD Section
         Kirigami.Card {
             visible: GpuModel.hasAmd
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
                             source: "video-display"
                             width: 32
                             height: 32
                             color: "#EF4444"
                         }
                         
                         Column {
                             Text {
                                 text: i18n("AMD Graphics")
                                 font.family: "Inter Variable"
                                 font.weight: Font.SemiBold
                                 font.pixelSize: 16
                                 color: "#E8EBEF"
                             }
                             Text {
                                 text: i18n("Open source Mesa drivers (recommended)")
                                 font.family: "Inter Variable"
                                 font.pixelSize: 12
                                 color: "#A8B0B8"
                             }
                         }
                         
                         Item { Layout.fillWidth: true }
                         
                         StatusIndicator {
                             status: amdGpu.isActive ? "active" : "inactive"
                             text: amdGpu.isActive ? qsTr("Active") : qsTr("Not Active")
                         }
                     }
                     
                     Repeater {
                         model: GpuModel.gpus()
                         delegate: Item {
                             visible: model.vendor === "amd"
                             implicitHeight: detailColumn.implicitHeight + 16
                             width: parent.width
                             
                             Column {
                                 id: detailColumn
                                 width: parent.width
                                 spacing: 8
                                 
                                 Grid {
                                     columns: 2
                                     columnSpacing: 24
                                     rowSpacing: 8
                                     
                                     DetailItem { label: qsTr("Device"); value: model.name }
                                     DetailItem { label: qsTr("PCI ID"); value: model.pciId }
                                     DetailItem { label: qsTr("Current Driver"); value: model.driver }
                                     DetailItem { label: qsTr("Recommended"); value: model.recommendedDriver }
                                 }
                             }
                         }
                     }
                     
                     Row {
                         spacing: 12
                         
                         ActionButton {
                             text: amdGpu.isActive ? qsTr("Reinstall Mesa") : qsTr("Install Mesa")
                             variant: "primary"
                             Layout.fillWidth: true
                             onClicked: {
                                 GpuModel.installDriver("amd")
                             }
                         }
                     }
                 }
             }
             
             property var amdGpu: GpuModel.gpus().find(g => g.vendor === "amd") || {isActive: false}
         }
         
         // Intel Section
         Kirigami.Card {
             visible: GpuModel.hasIntel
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
                             source: "video-display"
                             width: 32
                             height: 32
                             color: "#007BB5"
                         }
                         
                         Column {
                             Text {
                                 text: i18n("Intel Graphics")
                                 font.family: "Inter Variable"
                                 font.weight: Font.SemiBold
                                 font.pixelSize: 16
                                 color: "#E8EBEF"
                             }
                             Text {
                                 text: i18n("Open source Mesa drivers (recommended)")
                                 font.family: "Inter Variable"
                                 font.pixelSize: 12
                                 color: "#A8B0B8"
                             }
                         }
                         
                         Item { Layout.fillWidth: true }
                         
                         StatusIndicator {
                             status: intelGpu.isActive ? "active" : "inactive"
                             text: intelGpu.isActive ? qsTr("Active") : qsTr("Not Active")
                         }
                     }
                     
                     Repeater {
                         model: GpuModel.gpus()
                         delegate: Item {
                             visible: model.vendor === "intel"
                             implicitHeight: detailColumn.implicitHeight + 16
                             width: parent.width
                             
                             Column {
                                 id: detailColumn
                                 width: parent.width
                                 spacing: 8
                                 
                                 Grid {
                                     columns: 2
                                     columnSpacing: 24
                                     rowSpacing: 8
                                     
                                     DetailItem { label: qsTr("Device"); value: model.name }
                                     DetailItem { label: qsTr("PCI ID"); value: model.pciId }
                                     DetailItem { label: qsTr("Current Driver"); value: model.driver }
                                     DetailItem { label: qsTr("Recommended"); value: model.recommendedDriver }
                                 }
                             }
                         }
                     }
                     
                     Row {
                         spacing: 12
                         
                         ActionButton {
                             text: intelGpu.isActive ? qsTr("Reinstall Mesa") : qsTr("Install Mesa")
                             variant: "primary"
                             Layout.fillWidth: true
                             onClicked: {
                                 GpuModel.installDriver("intel")
                             }
                         }
                     }
                 }
             }
             
             property var intelGpu: GpuModel.gpus().find(g => g.vendor === "intel") || {isActive: false}
         }
         
         // Vulkan info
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
                             source: "applications-science"
                             width: 28
                             height: 28
                             color: "#10B981"
                         }
                         
                         Text {
                             text: i18n("Vulkan Support")
                             font.family: "Inter Variable"
                             font.weight: Font.SemiBold
                             font.pixelSize: 16
                             color: "#E8EBEF"
                             anchors.verticalCenter: parent.verticalCenter
                         }
                     }
                     
                     Grid {
                         columns: 2
                         columnSpacing: 24
                         rowSpacing: 8
                         
                         DetailItem { label: qsTr("Vulkan ICD"); value: "mesa, nvidia (if installed)" }
                         DetailItem { label: qsTr("Vulkan Layers"); value: "Validation layers installed" }
                         DetailItem { label: qsTr("DXVK"); value: "Installed (DirectX → Vulkan)" }
                         DetailItem { label: qsTr("VKD3D"); value: "Installed (DirectX 12 → Vulkan)" }
                     }
                     
                     ActionButton {
                         text: qsTr("Run vulkaninfo")
                         variant: "secondary"
                         onClicked: {
                             // TODO: Run vulkaninfo in terminal
                         }
                     }
                 }
             }
         }
     }
     
     // Connections for driver installation signals
     Connections {
         target: GpuModel
         onDriverInstallationStarted: (vendor) => {
             if (vendor === "nvidia") page.nvidiaInstalling = true
         }
         onDriverInstallationFinished: (vendor, success, message) => {
             if (vendor === "nvidia") page.nvidiaInstalling = false
             // Show notification
         }
     }
 }
 
 // Helper component for detail rows
 Component {
     id: DetailItem
     
     Item {
         width: parent.width / 2 - 12
         implicitHeight: 32
         
         Column {
             anchors.fill: parent
             spacing: 2
             
             Text {
                 text: label
                 font.family: "Inter Variable"
                 font.pixelSize: 11
                 color: "#6B7680"
             }
             
             Text {
                 text: value
                 font.family: "Inter Variable"
                 font.weight: Font.Medium
                 font.pixelSize: 13
                 color: "#E8EBEF"
                 elide: Text.ElideRight
             }
         }
     }
 }
