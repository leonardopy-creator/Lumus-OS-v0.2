 import QtQuick 2.15
 import QtQuick.Controls 2.15
 import QtQuick.Layouts 1.15
 import org.kde.kirigami 2.20 as Kirigami
 
 Kirigami.Card {
     id: card
     width: parent ? parent.width : 400
     
     property string title: ""
     property string subtitle: ""
     property string iconSource: ""
     property bool hasArrow: false
     property var actionComponent: undefined
     property alias contentItem: contentContainer.children
     
     border: false
     
     contentItem: Item {
         id: contentContainer
         width: card.width
         implicitHeight: contentColumn.implicitHeight + 24
         
         Column {
             id: contentColumn
             width: parent.width
             spacing: 8
             
             // Header row
             Row {
                 id: headerRow
                 width: parent.width
                 spacing: 12
                 
                 Image {
                     source: card.iconSource
                     width: 28
                     height: 28
                     fillMode: Image.PreserveAspectFit
                     visible: card.iconSource !== ""
                 }
                 
                 Column {
                     spacing: 2
                     
                     Text {
                         text: card.title
                         font.family: "Inter Variable"
                         font.weight: Font.SemiBold
                         font.pixelSize: 15
                         color: "#E8EBEF"
                         elide: Text.ElideRight
                     }
                     
                     Text {
                         text: card.subtitle
                         font.family: "Inter Variable"
                         font.pixelSize: 12
                         color: "#A8B0B8"
                         visible: card.subtitle !== ""
                     }
                 }
                 
                 Item {
                     Layout.fillWidth: true
                 }
                 
                 // Custom action component or arrow
                 Loader {
                     sourceComponent: card.actionComponent
                     visible: card.actionComponent !== undefined
                 }
                 
                 Image {
                     source: "qrc:/images/arrow-right.svg"
                     width: 20
                     height: 20
                     color: "#6B7680"
                     visible: card.hasArrow && card.actionComponent === undefined
                 }
             }
             
             // Separator
             Rectangle {
                 width: parent.width
                 height: 1
                 color: "#1F262B"
                 visible: card.contentItem.length > 0
             }
             
             // Additional content
             Column {
                 width: parent.width
                 spacing: 8
                 
                 Repeater {
                     model: card.contentItem
                     delegate: Loader {
                         sourceComponent: modelData
                     }
                 }
             }
         }
     }
     
     // Background styling
     background: Rectangle {
         color: "#161A1D"
         border.color: "#1F262B"
         border.width: 1
         radius: 12
     }
 }
