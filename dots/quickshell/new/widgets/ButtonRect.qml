import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.config
import Quickshell.Hyprland

Rectangle {
    radius: 9999
    property var bgColor:Settings.colors.cPrimaryContainer
    property var textColor:Settings.colors.cPrimary
    property var hoverColor:Settings.colors.cPrimary
    property var hoverText:Settings.colors.cOnPrimary
    property string btnText: ""
    property real fontSize: 24
    property bool textEnabled: true
    color: mouse.containsMouse ? hoverColor : bgColor
    Loader {
        active: textEnabled
        anchors.centerIn: parent
        sourceComponent: StyledText {
            font.pixelSize: fontSize
            text: btnText
            color: mouse.containsMouse ? hoverText : hoverColor
            anchors.centerIn: parent
            Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.InOutQuad } }
        }
    }

    Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.InOutQuad } }
    // implicitHeight: 32
    // implicitWidth: 32

    MouseArea {
        id:mouse
        anchors.centerIn: parent
        anchors.fill: parent
        hoverEnabled:true
    }
}
