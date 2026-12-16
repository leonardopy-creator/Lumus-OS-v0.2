 import QtQuick 2.15
 import QtQuick.Controls 2.15
 import QtQuick.Layouts 1.15
 
 Button {
     id: button
     height: 36
     minWidth: 100
     
     property string variant: "primary"  // "primary", "secondary", "danger", "ghost"
     property bool loading: false
     property string loadingText: qsTr("Working...")
     
     enabled: !loading
     
     background: Rectangle {
         id: bg
         radius: 8
         color: {
             switch (button.variant) {
                 case "primary": button.enabled ? "#003B5C" : "#1F262B"
                 case "secondary": button.enabled ? "#161A1D" : "#161A1D"
                 case "danger": button.enabled ? "#EF4444" : "#1F262B"
                 case "ghost": "transparent"
                 default: "#003B5C"
             }
         }
         border.color: {
             switch (button.variant) {
                 case "primary": "transparent"
                 case "secondary": button.enabled ? "#1F262B" : "#1F262B"
                 case "danger": "transparent"
                 case "ghost": button.enabled ? "#1F262B" : "#1F262B"
                 default: "transparent"
             }
         }
         border.width: (button.variant === "secondary" || button.variant === "ghost") ? 1 : 0
         Behavior on color { ColorAnimation { duration: 150 } }
     }
     
     contentItem: Text {
         text: button.loading ? button.loadingText : button.text
         font.family: "Inter Variable"
         font.weight: Font.Medium
         font.pixelSize: 13
         color: {
             switch (button.variant) {
                 case "primary": button.enabled ? "#E8EBEF" : "#6B7680"
                 case "secondary": button.enabled ? "#E8EBEF" : "#6B7680"
                 case "danger": button.enabled ? "#E8EBEF" : "#6B7680"
                 case "ghost": button.enabled ? "#003B5C" : "#6B7680"
                 default: "#E8EBEF"
             }
         }
         horizontalAlignment: Text.AlignHCenter
         verticalAlignment: Text.AlignVCenter
         elide: Text.ElideRight
     }
     
     // Loading spinner
     Item {
         id: spinner
         anchors.centerIn: parent
         width: 18
         height: 18
         visible: button.loading
         
         RotationAnimation on rotation {
             from: 0
             to: 360
             duration: 800
             running: button.loading
             loops: Animation.Infinite
         }
         
         Canvas {
             anchors.fill: parent
             onPaint: {
                 var ctx = getContext("2d")
                 ctx.lineWidth = 2
                 ctx.strokeStyle = button.variant === "ghost" ? "#003B5C" : "#E8EBEF"
                 ctx.lineCap = "round"
                 ctx.beginPath()
                 ctx.arc(width/2, height/2, width/2 - 2, -Math.PI/2, -Math.PI/2 + Math.PI * 1.5)
                 ctx.stroke()
             }
         }
     }
 }
