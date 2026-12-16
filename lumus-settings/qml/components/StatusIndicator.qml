 import QtQuick 2.15
 import QtQuick.Controls 2.15
 import QtQuick.Layouts 1.15
 
 Item {
     id: indicator
     width: 96
     height: 28
     
     property string status: "unknown"  // "active", "inactive", "warning", "error", "installing", "unknown"
     property string text: ""
     
     Rectangle {
         id: bg
         anchors.fill: parent
         radius: 14
         color: {
             switch (indicator.status) {
                 case "active": "#003B5C"
                 case "inactive": "#1F262B"
                 case "warning": "#F59E0B"
                 case "error": "#EF4444"
                 case "installing": "#007BB5"
                 default: "#1F262B"
             }
         }
         Behavior on color { ColorAnimation { duration: 200 } }
         
         // Pulse animation for installing
         NumberAnimation on opacity {
             running: indicator.status === "installing"
             from: 0.6
             to: 1.0
             duration: 1000
             loops: Animation.Infinite
         }
     }
     
     Text {
         id: label
         anchors.centerIn: parent
         text: indicator.text || {
             switch (indicator.status) {
                 case "active": qsTr("Active")
                 case "inactive": qsTr("Inactive")
                 case "warning": qsTr("Warning")
                 case "error": qsTr("Error")
                 case "installing": qsTr("Installing...")
                 default: qsTr("Unknown")
             }
         }
         font.family: "Inter Variable"
         font.weight: Font.Medium
         font.pixelSize: 11
         color: "#E8EBEF"
     }
 }
