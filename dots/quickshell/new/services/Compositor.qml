pragma Singleton
pragma ComponentBehavior: Bound

import qs.functions
import qs.services
import qs.services.niri
import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

    property bool isHyprland: false
    property bool isNiri: false
    property bool isMangoWM: false
    property string compositor: "unknown"

    readonly property string hyprlandSignature: Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE")
    readonly property string niriSocket: Quickshell.env("NIRI_SOCKET")
    readonly property string mangoSignature: Quickshell.env("MANGO_INSTANCE_SIGNATURE")

    Component.onCompleted: detectCompositor()

    function detectCompositor() {
        if (hyprlandSignature && hyprlandSignature.length > 0) {
            isHyprland = true
            isNiri = false
            compositor = "hyprland"
            console.info("Detected Hyprland")
            return
        }
        if (mangoSignature && mangoSignature.length > 0) {
            isMangoWM = true; isHyprland = false; isNiri = false
            compositor = "mangowm"
            console.info("Detected MangoWM")
            return
        }
        if (niriSocket && niriSocket.length > 0) {
            Proc.runCommand("niriCheck", ["test", "-S", niriSocket], (o, exit) => {
                if (exit === 0) {
                    isNiri = true
                    isHyprland = false
                    compositor = "niri"
                    console.info("Detected Niri")
                    return
                }
            })
            return
        }
        isHyprland = false
        isNiri = false
        isMangoWM = false
        compositor = "unknown"
        console.warn("No compositor detected (Hyprland/Niri/Mango)")
    }
    readonly property var monitors: {
        if (compositor === "hyprland") {
            return (Hyprland.monitors ?? []).map(m => ({
                name: m.name,
                focused: m.name === (Hyprland.focusedMonitor?.name ?? "")
            }))
        } else if (compositor === "niri") {
            const seen = {}
            const result = []
            for (const ws of (Niri.workspaces ?? [])) {
                if (!seen[ws.output]) {
                    seen[ws.output] = true
                    result.push({
                        name: ws.output,
                        focused: ws.output === focusedMonitorName
                    })
                }
            }
            return result
        }
        return []
    }

    readonly property var workspaces: {
        if (compositor === "hyprland") {
            return (Hyprland.workspaces ?? []).map(w => ({
                id: w.id,
                name: w.name,
                output: w.monitor?.name ?? "",
                focused: w.id === (Hyprland.focusedWorkspace?.id ?? -1),
                urgent: false,
                active: w.id === (Hyprland.focusedWorkspace?.id ?? -1)
            }))
        } else if (compositor === "niri") {
            return (Niri.workspaces ?? []).map(w => ({
                id: w.workspaceId,
                name: w.name ?? "",
                output: w.output,
                focused: w.isFocused,
                urgent: w.isUrgent,
                active: w.isActive
            }))
        } else if (compositor === "mangowm") { return MangoWM.workspaces }
        return []
    }

    readonly property string focusedMonitorName: {
        if (compositor === "hyprland") return Hyprland.focusedMonitor?.name ?? ""
        else if (compositor === "niri") return Niri.focusedWorkspace?.output ?? ""
        else if (compositor === "mangowm") return MangoWM.focusedMonitorName
        return ""
    }

    readonly property var focusedWorkspace: {
        if (compositor === "hyprland") {
            const w = Hyprland.focusedWorkspace
            return w ? {
                id: w.id,
                name: w.name,
                output: w.monitor?.name ?? "",
                focused: true,
                urgent: false,
                active: true
            } : null
        } else if (compositor === "niri") {
            const w = Niri.focusedWorkspace
            return w ? {
                id: w.workspaceId,
                name: w.name ?? "",
                output: w.output,
                focused: true,
                urgent: w.isUrgent,
                active: w.isActive
            } : null
        }
        return null
    }

    function activateWorkspace(id) {
        if (compositor === "hyprland") {
            Hyprland.dispatch(`workspace ${id}`)
        } else if (compositor === "niri") {
            Niri.activateWorkspace(id)
        }
    }

    function toggleOverview() {
        if (compositor === "niri") {
            Niri.toggleOverview()
        }
    }

    function closeAllWindows() {
        if (compositor === "niri") {
            Niri.closeAllWindows()
        } else if (compositor === "hyprland") {
            for (const c of Hyprland.clients ?? []) {
                Quickshell.execDetached(["kill", c.pid.toString()])
            }
        }
    }

    function screenshotWindow() {
        if (compositor === "niri") {
            Niri.screenshotWindow()
        }
    }
}
