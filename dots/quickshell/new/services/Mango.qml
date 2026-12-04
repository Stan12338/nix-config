pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var monitorTags: ({})

    function _defaultTags() {
        return Array.from({ length: 9 }, (_, i) => [i + 1, 0, 0, 0])
    }

    function _ensureMonitor(name) {
        if (!monitorTags[name]) {
            const copy = Object.assign({}, monitorTags)
            copy[name] = _defaultTags()
            monitorTags = copy
        }
    }

    readonly property var workspaces: {
        const result = []
        for (const mon of Object.keys(monitorTags)) {
            for (const t of monitorTags[mon]) {
                const tagId = t[0], v1 = t[1], v2 = t[2], v3 = t[3]
                result.push({
                    id: mon + ":" + tagId,
                    name: String(tagId),
                    output: mon,
                    focused: v1 === 1,
                    active: v1 === 1,
                    occupied: v2 === 1,
                    urgent: v3 === 1
                })
            }
        }
        return result
    }

    readonly property var monitors: Object.keys(monitorTags).map(name => ({
        name: name,
        focused: (monitorTags[name] ?? []).some(t => t[1] === 1)
    }))

    readonly property string focusedMonitorName: {
        for (const mon of Object.keys(monitorTags)) {
            if ((monitorTags[mon] ?? []).some(t => t[1] === 1)) {
                return mon
            }
        }
        return ""
    }

    readonly property var focusedWorkspace: workspaces.find(w => w.focused) ?? null

    function activateTag(tagId) {
        Quickshell.execDetached(["mmsg", "-d", "view " + tagId])
    }

    Process {
        id: tagWatcher
        command: ["mmsg", "-w", "-t"]
        running: true
        stdout: SplitParser {
            onRead: line => {
                const parsed = line.split(" ")
                if (parsed[1] !== "tag") return

                const mon = parsed[0]
                root._ensureMonitor(mon)

                const data = parsed.slice(2).map(x => parseInt(x))
                const copy = Object.assign({}, root.monitorTags)
                const tags = copy[mon].slice()
                tags[data[0] - 1] = data
                copy[mon] = tags
                root.monitorTags = copy
            }
        }
    }
}
