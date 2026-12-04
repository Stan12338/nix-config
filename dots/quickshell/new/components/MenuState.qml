pragma ComponentBehavior: Bound

import qs.services
import QtQuick
import Quickshell

QtObject {
    id: root

    property bool isOpen: false
    property string openedOnMonitor: ""
    property string mode: "default"

    property list<string> exclusiveWith: []

    function captureMonitor() {
        if (!isOpen) {
            openedOnMonitor = Compositor.focusedMonitorName
        }
    }

    function closeOthers() {
        for (const target of exclusiveWith) {
            Quickshell.execDetached(["qs", "ipc", "call", target, "close"])
        }
    }

    function open(newMode) {
        closeOthers()
        captureMonitor()
        if (newMode !== undefined) {
            mode = newMode
        }
        isOpen = true
    }

    function close() {
        isOpen = false
    }

    function toggle(newMode) {
        if (newMode !== undefined) {
            captureMonitor()
            if (mode === newMode && isOpen) {
                close()
            } else {
                mode = newMode
                open(newMode)
            }
            return
        }
        captureMonitor()
        isOpen = !isOpen
    }
}
