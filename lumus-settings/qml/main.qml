 import QtQuick 2.15
 import QtQuick.Controls 2.15
 import QtQuick.Layouts 1.15
 import QtQuick.Window 2.15
 import org.kde.kirigami 2.20 as Kirigami
 import org.lumus.settings 1.0
 
 Kirigami.ApplicationWindow {
     id: window
     title: i18n("Lumus Settings")
     width: 900
     height: 650
     minimumWidth: 800
     minimumHeight: 550
     
     // Global styling
     color: "#0D0F11"
     
     // Page stack
     Kirigami.PageStack {
         id: pageStack
         anchors.fill: parent
         
         // Initial page
         Component.onCompleted: {
             push(Qt.resolvedUrl("pages/DriversPage.qml"))
         }
     }
     
     // Global drawer for navigation
     globalDrawer: Kirigami.GlobalDrawer {
         id: drawer
         isMenu: true
         
         Kirigami.Page {
             title: i18n("Lumus Settings")
             
             Column {
                 anchors.fill: parent
                 spacing: 0
                 
                 // Logo header
                 Rectangle {
                     width: parent.width
                     height: 120
                     color: "#161A1D"
                     
                     Image {
                         source: "qrc:/assets/logo.svg"
                         width: 48
                         height: 48
                         anchors.centerIn: parent
                         fillMode: Image.PreserveAspectFit
                     }
                     
                     Text {
                         text: "LUMUS OS"
                         font.family: "Inter Variable"
                         font.weight: Font.SemiBold
                         font.pixelSize: 18
                         font.letterSpacing: 0.36
                         color: "#E8EBEF"
                         anchors.bottom: parent.bottom
                         anchors.horizontalCenter: parent.horizontalCenter
                         anchors.margins: 16
                     }
                 }
                 
                 // Navigation items
                 ListView {
                     id: navList
                     anchors.fill: parent
                     clip: true
                     model: [
                         {page: "DriversPage.qml", title: qsTr("GPU Drivers"), icon: "video-display", subtitle: qsTr("Graphics drivers & Vulkan")},
                         {page: "GameModePage.qml", title: qsTr("Game Mode"), icon: "applications-games", subtitle: qsTr("Performance optimization")},
                         {page: "SnapshotsPage.qml", title: qsTr("Snapshots"), icon: "system-restore", subtitle: qsTr("Btrfs snapshots & rollback")},
                         {page: "KernelPage.qml", title: qsTr("Kernel"), icon: "preferences-system", subtitle: qsTr("Kernel management & tuning")},
                         {page: "UpdatesPage.qml", title: qsTr("Updates"), icon: "system-software-update", subtitle: qsTr("System & Flatpak updates")},
                         {page: "AboutPage.qml", title: qsTr("About"), icon: "help-about", subtitle: qsTr("System information")}
                     ]
                     
                     delegate: Kirigami.ListItem {
                         width: parent.width
                         highlighted: pageStack.currentPage && pageStack.currentPage.url.toString().includes(model.page)
                         
                         contentItem: Item {
                             implicitHeight: 56
                             
                             Rectangle {
                                 anchors.left: parent.left
                                 anchors.verticalCenter: parent.verticalCenter
                                 width: 4
                                 height: 24
                                 color: highlighted ? "#003B5C" : "transparent"
                                 radius: 2
                                 visible: highlighted
                             }
                             
                             Kirigami.Icon {
                                 source: model.icon
                                 width: 24
                                 height: 24
                                 anchors.left: parent.left
                                 anchors.leftMargin: 20
                                 anchors.verticalCenter: parent.verticalCenter
                                 color: highlighted ? "#003B5C" : "#A8B0B8"
                             }
                             
                             Column {
                                 anchors.left: icon.right
                                 anchors.leftMargin: 16
                                 anchors.verticalCenter: parent.verticalCenter
                                 spacing: 2
                                 
                                 Text {
                                     text: model.title
                                     font.family: "Inter Variable"
                                     font.weight: highlighted ? Font.SemiBold : Font.Normal
                                     font.pixelSize: 14
                                     color: highlighted ? "#E8EBEF" : "#A8B0B8"
                                 }
                                 
                                 Text {
                                     text: model.subtitle
                                     font.family: "Inter Variable"
                                     font.pixelSize: 11
                                     color: "#6B7680"
                                 }
                             }
                             
                             Rectangle {
                                 anchors.bottom: parent.bottom
                                 anchors.left: title.left
                                 anchors.right: parent.right
                                 height: 1
                                 color: "#1F262B"
                             }
                             
                             MouseArea {
                                 anchors.fill: parent
                                 onClicked: {
                                     pageStack.popToRoot()
                                     pageStack.push(Qt.resolvedUrl(model.page))
                                     drawer.close()
                                 }
                             }
                         }
                     }
                 }
                 
                 // Version info at bottom
                 Rectangle {
                     width: parent.width
                     height: 60
                     color: "#161A1D"
                     
                     Column {
                         anchors.centerIn: parent
                         spacing: 2
                         
                         Text {
                             text: "Lumus OS 1.0 (lumen)"
                             font.family: "Inter Variable"
                             font.pixelSize: 12
                             font.weight: Font.Medium
                             color: "#E8EBEF"
                         }
                         
                         Text {
                             text: "Based on Debian 13 (Trixie)"
                             font.family: "Inter Variable"
                             font.pixelSize: 11
                             color: "#6B7680"
                         }
                     }
                 }
             }
         }
     }
     
     // Header with hamburger menu
     header: Kirigami.PageHeader {
         title: pageStack.currentPage ? pageStack.currentPage.title : i18n("Lumus Settings")
         mode: Kirigami.PageHeader.Inline
         
         actions {
             Kirigami.Action {
                 iconName: "menu"
                 onTriggered: drawer.open()
             }
         }
     }
     
     // Toolbar with back button
     toolBar: Kirigami.ToolBar {
         visible: pageStack.depth > 1
         
         Kirigami.Action {
             iconName: "go-previous"
             text: i18n("Back")
             onTriggered: pageStack.pop()
         }
     }
 }
