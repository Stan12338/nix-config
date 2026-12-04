import QtQuick
import Quickshell
import qs.config
import qs.widgets

Item {
    id: root
    implicitWidth: 32
    implicitHeight: 32
    anchors.verticalCenter: parent.verticalCenter

    Rectangle {
        id: buttonBg
        implicitWidth: 32
        implicitHeight: 32
        radius: height / 2
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        color: mouse.containsMouse ? Appearance.colors.cPrimary : Appearance.colors.cSurfaceContainer

        StyledText {
            id: text
            anchors.centerIn: parent
            text: "idk"
            color: mouse.containsMouse ? Appearance.colors.cOnPrimary : Appearance.colors.cPrimary
            font.pixelSize: 16
            Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.InOutQuad } }
        }

        Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.InOutQuad } }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true


            onClicked: {
                Quickshell.execDetached(["qs", "ipc", "call", "imageOverlaySwitcher", "toggle"])
            }
        }
    }
}
