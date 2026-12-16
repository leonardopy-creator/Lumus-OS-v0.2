 import QtQuick 2.15
 import QtQuick.Controls 2.15
 import QtQuick.Layouts 1.15
 import QtGraphicalEffects 1.15
 
 Item {
     id: root
     width: Screen.width
     height: Screen.height
     
     // Background: Obsidian
     Rectangle {
         anchors.fill: parent
         color: "#0D0F11"
     }
     
     // Subtle vignette
     Rectangle {
         anchors.fill: parent
         gradient: Gradient {
             GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.3) }
             GradientStop { position: 0.5; color: Qt.rgba(0, 0, 0, 0.0) }
             GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.3) }
         }
     }
     
     // Centered login card
     Column {
         anchors.centerIn: parent
         spacing: 24
         
         // Logo
         Image {
             id: logo
             source: "logo.svg"
             width: 64
             height: 64
             fillMode: Image.PreserveAspectFit
             anchors.horizontalCenter: parent.horizontalCenter
         }
         
         // Wordmark
         Text {
             id: wordmark
             text: "LUMUS OS"
             font.family: "Inter Variable"
             font.weight: Font.SemiBold
             font.pixelSize: 20
             font.letterSpacing: 0.4
             color: "#E8EBEF"
             anchors.horizontalCenter: parent.horizontalCenter
         }
         
         // Login form
         Column {
             id: loginForm
             width: 360
             spacing: 16
             anchors.horizontalCenter: parent.horizontalCenter
             
             // Username field
             TextField {
                 id: usernameField
                 width: parent.width
                 placeholderText: "Username"
                 font.family: "Inter Variable"
                 font.pixelSize: 14
                 color: "#E8EBEF"
                 background: Rectangle {
                     radius: 8
                     color: "#161A1D"
                     border.color: usernameField.focus ? "#005A8D" : "#1F262B"
                     border.width: 2
                 }
                 padding: 12
                 leftPadding: 16
                 rightPadding: 16
                 selectByMouse: true
                 onAccepted: passwordField.forceActiveFocus()
             }
             
             // Password field
             TextField {
                 id: passwordField
                 width: parent.width
                 placeholderText: "Password"
                 echoMode: TextField.Password
                 font.family: "Inter Variable"
                 font.pixelSize: 14
                 color: "#E8EBEF"
                 background: Rectangle {
                     radius: 8
                     color: "#161A1D"
                     border.color: passwordField.focus ? "#005A8D" : "#1F262B"
                     border.width: 2
                 }
                 padding: 12
                 leftPadding: 16
                 rightPadding: 16
                 selectByMouse: true
                 onAccepted: loginButton.clicked()
             }
             
             // Login button
             Button {
                 id: loginButton
                 width: parent.width
                 height: 44
                 text: "Sign In"
                 font.family: "Inter Variable"
                 font.weight: Font.Medium
                 font.pixelSize: 14
                 enabled: usernameField.text.length > 0 && passwordField.text.length > 0
                 background: Rectangle {
                     radius: 8
                     color: enabled ? "#003B5C" : "#1F262B"
                     Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
                 }
                 contentItem: Text {
                     text: loginButton.text
                     color: loginButton.enabled ? "#E8EBEF" : "#6B7680"
                     font: loginButton.font
                     horizontalAlignment: Text.AlignHCenter
                     verticalAlignment: Text.AlignVCenter
                 }
                 onClicked: {
                     // SDDM handles authentication
                 }
             }
             
             // Session selector
             Row {
                 id: sessionRow
                 spacing: 12
                 anchors.horizontalCenter: parent.horizontalCenter
                 
                 Text {
                     text: "Session:"
                     font.family: "Inter Variable"
                     font.pixelSize: 12
                     color: "#A8B0B8"
                     verticalAlignment: Text.AlignVCenter
                 }
                 
                 ComboBox {
                     id: sessionCombo
                     model: sessionModel
                     width: 200
                     font.family: "Inter Variable"
                     font.pixelSize: 13
                     color: "#E8EBEF"
                     background: Rectangle {
                         radius: 8
                         color: "#161A1D"
                         border.color: "#1F262B"
                         border.width: 1
                     }
                     delegate: ItemDelegate {
                         width: sessionCombo.width
                         height: 36
                         text: modelData
                         font: sessionCombo.font
                         color: "#E8EBEF"
                         highlighted: sessionCombo.highlightedIndex === index
                         onClicked: {
                             sessionCombo.currentIndex = index
                             sessionCombo.popup.close()
                         }
                     }
                     indicator: Canvas {
                         width: 16
                         height: 16
                         onPaint: {
                             var ctx = getContext("2d")
                             ctx.fillStyle = "#003B5C"
                             ctx.beginPath()
                             ctx.moveTo(4, 6)
                             ctx.lineTo(8, 10)
                             ctx.lineTo(12, 6)
                             ctx.stroke()
                         }
                     }
                     contentItem: Text {
                         text: sessionCombo.currentText
                         color: "#E8EBEF"
                         font: sessionCombo.font
                         leftPadding: 12
                         verticalAlignment: Text.AlignVCenter
                         elide: Text.ElideRight
                     }
                 }
             }
             
             // Error message
             Text {
                 id: errorText
                 text: ""
                 color: "#EF4444"
                 font.family: "Inter Variable"
                 font.pixelSize: 12
                 visible: text.length > 0
                 wrapMode: Text.Wrap
                 horizontalAlignment: Text.AlignHCenter
             }
         }
         
         // Version info
         Text {
             id: versionText
             text: "Lumus OS 1.0 (lumen) — Based on Debian 13"
             font.family: "Inter Variable"
             font.pixelSize: 11
             color: "#6B7680"
             anchors.horizontalCenter: parent.horizontalCenter
         }
     }
     
     // Session model (populated by SDDM)
     ListModel {
         id: sessionModel
     }
     
     // Connect to SDDM
     Connections {
         target: sddm
         onSessionModelChanged: {
             sessionModel.clear()
             for (var i = 0; i < sddm.sessionModel.length; i++) {
                 sessionModel.append({ name: sddm.sessionModel[i].name })
             }
             if (sessionModel.count > 0) {
                 sessionCombo.currentIndex = 0
             }
         }
         
         onAuthError: {
             errorText.text = "Authentication failed. Please try again."
             passwordField.text = ""
             usernameField.forceActiveFocus()
         }
         
         onAuthSuccess: {
             // Handled by SDDM
         }
     }
     
     // Focus username field on load
     Component.onCompleted: {
         usernameField.forceActiveFocus()
     }
 }
