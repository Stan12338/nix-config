import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.platform as Platform
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs.config
import qs.widgets
import Quickshell.Hyprland
import qs.functions
import qs.services
import qs.services.niri

Scope {
    QtObject {
        id: sharedState
        property bool isOpen: false
        property string openedOnMonitor: ""
    }

    IpcHandler {
        id: ipc
        target: "imageOverlaySwitcher"

        function toggle() {
            if (Compositor.compositor === "hyprland") {
                sharedState.openedOnMonitor = Hyprland.focusedMonitor?.name ?? ""
            } else if (Compositor.compositor === "niri") {
                sharedState.openedOnMonitor = Niri.focusedWorkspace?.output ?? ""
            }
            sharedState.isOpen = !sharedState.isOpen
        }

        function open() {
            if (Compositor.compositor === "hyprland") {
                sharedState.openedOnMonitor = Hyprland.focusedMonitor?.name ?? ""
            } else if (Compositor.compositor === "niri") {
                sharedState.openedOnMonitor = Niri.focusedWorkspace?.output ?? ""
            }
            sharedState.isOpen = true
        }

        function close() {
            sharedState.isOpen = false
        }
    }

    Platform.FileDialog {
        id: fileDialog
        title: "Choose Overlay Image"
        nameFilters: ["Image files (*.jpg *.jpeg *.png *.webp *.gif *.bmp)"]
        onAccepted: {
            var cleanPath = fileDialog.file.toString().replace("file://", "")
            Appearance.setOverlayedImage(cleanPath)
        }
    }

    // Eyedropper: press E while the switcher is open to sample a color from
    // the screen via hyprpicker, then copy its hex code (without the '#')
    // to the clipboard via wl-copy.
    Process {
        id: eyedropperProcess
        command: ["hyprpicker", "-f", "hex"]
        stdout: StdioCollector {
            onStreamFinished: {
                var hex = text.trim().replace("#", "")
                if (hex.length > 0) {
                    Quickshell.execDetached(["wl-copy", hex])
                }
            }
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData

            id: overlayWindow
            screen: modelData
            color: "transparent"

            readonly property bool shouldShow: modelData.name === sharedState.openedOnMonitor

            anchors {
                top: true
                bottom: true
                right: true
                left: true
            }

            margins.bottom: (Appearance.configDataLoaded && Appearance.barEdges) ? 12 : 0

            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore
            mask: null

            readonly property int slideDuration: 350

            Timer {
                id: closeDelayTimer
                interval: overlayWindow.slideDuration + 10
                repeat: false
                onTriggered: {
                    overlayWindow.WlrLayershell.layer = WlrLayer.Background
                    overlayWindow.WlrLayershell.keyboardFocus = WlrKeyboardFocus.None
                    overlayWindow.mask = null
                }
            }

            Connections {
                target: sharedState
                function onIsOpenChanged() {
                    if (sharedState.isOpen) {
                        closeDelayTimer.stop()
                        overlayWindow.WlrLayershell.layer = WlrLayer.Top
                        overlayWindow.WlrLayershell.keyboardFocus = WlrKeyboardFocus.Exclusive
                        overlayWindow.mask = null

                        if (shouldShow) {
                            fs.forceActiveFocus()
                        }
                    } else {
                        closeDelayTimer.start()
                    }
                }
            }

            function closePanel() {
                sharedState.isOpen = false
            }

            FocusScope {
                id: fs
                anchors.fill: parent
                focus: true
                visible: shouldShow

                Keys.onPressed: (event) => {
                    if (event.key === Qt.Key_Escape) {
                        overlayWindow.closePanel()
                        event.accepted = true
                        return
                    }

                    if (event.key === Qt.Key_E && !event.isAutoRepeat) {
                        if (!eyedropperProcess.running) {
                            eyedropperProcess.running = true
                        }
                        event.accepted = true
                        return
                    }
                }

                MouseArea {
                    id: dimmer
                    anchors.fill: parent
                    enabled: sharedState.isOpen
                    onClicked: overlayWindow.closePanel()
                }

                Item {
                    id: popupContainer
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: content.width
                    height: 1030

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                    }

                    PopupShape {
                        id: content
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter

                        width: 1900
                        height: (sharedState.isOpen && shouldShow) ? 1030 : 0

                        style: 1
                        alignment: 4
                        radius: 24
                        color: Appearance.colors.cSurfaceContainerLowest

                        opacity: Appearance.overlayOpacity

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 120
                            }
                        }

                        Behavior on height {
                            NumberAnimation {
                                duration: overlayWindow.slideDuration
                                easing.type: Easing.OutCubic
                            }
                        }

                        Item {
                            anchors.fill: parent
                            anchors.leftMargin: 20
                            anchors.rightMargin: 20

                            opacity: (sharedState.isOpen && shouldShow) ? 1 : 0
                            visible: opacity > 0
                            scale: (sharedState.isOpen && shouldShow) ? 1 : 0.95

                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 350
                                    easing.type: Easing.OutQuad
                                }
                            }

                            Behavior on scale {
                                NumberAnimation {
                                    duration: overlayWindow.slideDuration
                                    easing.type: Easing.OutCubic
                                }
                            }

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 16

                                StyledText {
                                    text: "Image Overlay"
                                    color: Appearance.colors.cOnSurface
                                    font.pixelSize: 20
                                    font.bold: true
                                    Layout.alignment: Qt.AlignHCenter
                                }

                                // Whole preview card fades together (background +
                                // image + placeholder text), not just the image,
                                // so dragging the slider visibly communicates
                                // "this is becoming transparent" rather than just
                                // fading the photo into a solid-colored box.
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    radius: 16
                                    color: Appearance.colors.cSurfaceContainer
                                    opacity: Appearance.overlayOpacity
                                    clip: true

                                    Image {
                                        id: previewImage
                                        anchors.fill: parent
                                        anchors.margins: 6
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                        cache: false
                                        source: Appearance.overlayedImage !== "" ? Appearance.overlayedImage : ""
                                        visible: Appearance.overlayedImage !== ""
                                    }

                                    StyledText {
                                        anchors.centerIn: parent
                                        text: "No image selected"
                                        color: Appearance.colors.cOnSurfaceVariant
                                        font.pixelSize: 15
                                        visible: Appearance.overlayedImage === ""
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 10

                                    Rectangle {
                                        Layout.fillWidth: true
                                        height: 44
                                        radius: 12
                                        color: chooseMouseArea.containsMouse
                                               ? ColorModifier.colorWithLightness(Appearance.colors.cPrimary, Qt.color(Appearance.colors.cPrimary).hslLightness + 0.05)
                                               : Appearance.colors.cPrimary

                                        Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.InOutQuad } }

                                        StyledText {
                                            anchors.centerIn: parent
                                            text: "Choose Image"
                                            color: Appearance.colors.cOnPrimary
                                            font.pixelSize: 15
                                            font.weight: Font.Medium
                                        }

                                        MouseArea {
                                            id: chooseMouseArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: fileDialog.open()
                                        }
                                    }

                                    Rectangle {
                                        width: 44
                                        height: 44
                                        radius: 12
                                        color: clearMouseArea.containsMouse
                                               ? Appearance.colors.cSurfaceContainerLowest
                                               : Appearance.colors.cSurfaceContainer
                                        border.width: 1
                                        border.color: Appearance.colors.cOutline ?? "transparent"
                                        visible: Appearance.overlayedImage !== ""

                                        Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.InOutQuad } }

                                        StyledText {
                                            anchors.centerIn: parent
                                            text: "\u2715"
                                            color: Appearance.colors.cOnSurface
                                            font.pixelSize: 15
                                        }

                                        MouseArea {
                                            id: clearMouseArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: Appearance.setOverlayedImage("")
                                        }
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.bottomMargin: 16
                                    spacing: 4

                                    RowLayout {
                                        Layout.fillWidth: true

                                        StyledText {
                                            text: "Transparency"
                                            color: Appearance.colors.cOnSurface
                                            font.pixelSize: 14
                                        }

                                        Item { Layout.fillWidth: true }

                                        StyledText {
                                            text: Math.round(Appearance.overlayOpacity * 100) + "%"
                                            color: Appearance.colors.cOnSurfaceVariant
                                            font.pixelSize: 14
                                        }
                                    }

                                    Slider {
                                        id: opacitySlider
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 28

                                        // The custom background/handle below draw
                                        // at 6px/18px tall, but Rectangles don't set
                                        // implicitHeight just because you set height.
                                        // Without this, the control's own hit/drag
                                        // area collapses toward 0px and clicks on the
                                        // visible track miss the actual interactive
                                        // area entirely - this was why it felt
                                        // "undraggable" even though it was visible.
                                        implicitHeight: 28

                                        from: 0.0
                                        to: 1.0
                                        stepSize: 0.01

                                        Component.onCompleted: value = Appearance.overlayOpacity

                                        // Sync from Appearance only when the user
                                        // isn't actively dragging, so external
                                        // changes (IPC, reset, etc.) still update
                                        // the handle without fighting the drag.
                                        Connections {
                                            target: Appearance
                                            function onOverlayOpacityChanged() {
                                                if (!opacitySlider.pressed) {
                                                    opacitySlider.value = Appearance.overlayOpacity
                                                }
                                            }
                                        }

                                        onMoved: Appearance.setOverlayOpacity(value)

                                        background: Rectangle {
                                            x: opacitySlider.leftPadding
                                            y: opacitySlider.topPadding + opacitySlider.availableHeight / 2 - height / 2
                                            width: opacitySlider.availableWidth
                                            height: 6
                                            radius: 3
                                            color: Appearance.colors.cSurfaceContainer

                                            Rectangle {
                                                width: opacitySlider.visualPosition * parent.width
                                                height: parent.height
                                                radius: 3
                                                color: Appearance.colors.cPrimary
                                            }
                                        }

                                        handle: Rectangle {
                                            x: opacitySlider.leftPadding + opacitySlider.visualPosition * (opacitySlider.availableWidth - width)
                                            y: opacitySlider.topPadding + opacitySlider.availableHeight / 2 - height / 2
                                            width: 18
                                            height: 18
                                            radius: 9
                                            color: Appearance.colors.cPrimary
                                            border.width: opacitySlider.pressed ? 4 : 0
                                            border.color: Appearance.colors.cSurfaceContainerLowest
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
