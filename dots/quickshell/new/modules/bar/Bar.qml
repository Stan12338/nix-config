import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.config
import qs.widgets
import Quickshell.Hyprland

Scope {
    Variants {
        model: Quickshell.screens
        delegate: Component {
            PanelWindow {

                required property var modelData
                screen: modelData
                anchors {
                    top: true
                    right: true
                    left: true
                }
                implicitHeight: Settings.barEdges ? 40 : 48
                Behavior on implicitHeight {NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }
                color: "transparent"

                Rectangle {
                    id: barBg
                    anchors.fill: parent
                    anchors {
                        topMargin: Settings.barEdges ? 0 : 8

                        leftMargin: Settings.barEdges ? 0 : 8
                        rightMargin: Settings.barEdges ? 0 : 8
                    }
                    color: Settings.colors.cSurfaceContainerLowest
                    Behavior on anchors.topMargin {NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }
                    Behavior on anchors.leftMargin {NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }
                    Behavior on anchors.rightMargin {NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }
                    radius: Settings.barEdges ? 0 : 20
                    Behavior on radius {NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }
                    Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.InOutQuad } }
                        Row {
                            id: leftRow
                            anchors.left: parent.left
                            anchors.leftMargin: Settings.barEdges ? 32 : 4
                            Behavior on anchors.leftMargin {NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 8
                            ButtonRect {
                                fontSize: 32
                                btnText: "󱄅"
                                implicitWidth: 32
                                implicitHeight: 32
                            }

                        }


                        Row {
                            id: centerRow
                            anchors.centerIn: parent
                            spacing: 8

                        }

                        Row {
                            id: rightRow
                            anchors.right: parent.right
                            anchors.rightMargin: Settings.barEdges ? 32 : 4
                            Behavior on anchors.rightMargin {NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 8
                            ButtonRect {
                                fontSize: 32
                                textEnabled: false
                                implicitWidth: 128
                                implicitHeight: 32
                                RowLayout {
                                    // spacing: 8
                                    spacing: 0
                                    anchors.fill: parent
                                    anchors.centerIn: parent
                                    StyledText {
                                        text: "󰖩"
                                        font.pixelSize: 32
                                        Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                                    }
                                    StyledText {
                                        text: "󰖩"
                                        font.pixelSize: 32
                                        Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                                    }
                                    StyledText {
                                        text: "󰖩"
                                        font.pixelSize: 32
                                        Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                                    }
                                }
                            }
                            ButtonRect {
                                fontSize: 32
                                btnText: "󱄅"
                                implicitWidth: 32
                                implicitHeight: 32
                            }


                        }
                }




            }

        }

    }
}
