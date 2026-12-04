pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool barBgEnabled: true
    property bool silent: false
    property bool fakedows: false
    property string barType: "default"
    property bool barEdges: barBgEnabled && barType === "default"
    property bool isDark: true
    property string scheme: "scheme-tonal-spot"
    property string wallpaper: ""
    property string overlayedImage: ""
    property real overlayOpacity: 0.5
    property var colors: JSON.parse(colorsJsonFile.text()).colors[isDark ? "dark" : "light"]
    property string configFilePath: Quickshell.shellDir + "/generated/config.json"
    property bool configDataLoaded: false
    property bool isUpdatingConfig: false
    property alias configData: configJsonAdapter.config
    property int autoClearDays: 3


    property int lastMatugenTime: 0
    property int matugenCooldown: 100

    property bool isLoadingFromFile: false
    property bool isFromMatugenIPC: false

    // fake windows stuff
    property bool controlPanelOpened: false
    property bool startMenuOpened: false

    Timer {
        id: configWriteTimer
        interval: 100
        repeat: false
        onTriggered: {
            configFileView.writeAdapter()
        }
    }

    IpcHandler {
        id: ipc
        target: "config"
        function toggleFakedows() {
            root.fakedows = !root.fakedows
        }

    }

    FileView {
        id: configFileView
        path: root.configFilePath
        watchChanges: false

        onLoaded: {
            isLoadingFromFile = true

            if (configJsonAdapter.config.wallpaper !== undefined && configJsonAdapter.config.wallpaper !== "") {
                root.wallpaper = configJsonAdapter.config.wallpaper
            }

            if (configJsonAdapter.config.overlayedImage !== undefined && configJsonAdapter.config.overlayedImage !== "") {
                root.overlayedImage = configJsonAdapter.config.overlayedImage
            }

            if (configJsonAdapter.config.overlayOpacity !== undefined) {
                root.overlayOpacity = configJsonAdapter.config.overlayOpacity
            }

            if (configJsonAdapter.config.isDark !== undefined) {
                root.isDark = configJsonAdapter.config.isDark
            }
            if (configJsonAdapter.config.scheme !== undefined && configJsonAdapter.config.scheme !== "") {
                root.scheme = configJsonAdapter.config.scheme
            } else {
                root.scheme = "scheme-tonal-spot"
            }

            if (configJsonAdapter.config.barType !== undefined && configJsonAdapter.config.barType !== "") {
                root.barType = configJsonAdapter.config.barType
            }

            if (configJsonAdapter.config.barBgEnabled !== undefined) {
                root.barBgEnabled = configJsonAdapter.config.barBgEnabled
            }

            if (configJsonAdapter.config.fakedows !== undefined) {
                root.fakedows = configJsonAdapter.config.fakedows
            }

            if (configJsonAdapter.config.silent !== undefined) {
                root.silent = configJsonAdapter.config.silent
            }

            if (configJsonAdapter.config.autoClearDays !== undefined) {
                root.autoClearDays = configJsonAdapter.config.autoClearDays
            }


            root.configDataLoaded = true
            isLoadingFromFile = false
        }

        onLoadFailed: error => {
            root.configDataLoaded = true
            isLoadingFromFile = false
            saveConfig()
        }

        JsonAdapter {
            id: configJsonAdapter
            property var config: ({
                wallpaper: "",
                overlayedImage: "",
                overlayOpacity: 0.5,
                isDark: true,
                scheme: "scheme-tonal-spot",
                barType: "floating",
                barBgEnabled: true,
                fakedows: false,
                silent: false,
                autoClearDays: 3
            })
        }
    }

    readonly property bool readyToSave: configDataLoaded && !isUpdatingConfig && !isLoadingFromFile

    onIsDarkChanged: if (readyToSave) saveConfig()
    onSchemeChanged: if (readyToSave) saveConfig()
    onBarTypeChanged: if (readyToSave) saveConfig()
    onBarBgEnabledChanged: if (readyToSave) saveConfig()
    onFakedowsChanged: if (readyToSave) saveConfig()
    onSilentChanged: if (readyToSave) saveConfig()
    onAutoClearDaysChanged: if (readyToSave) saveConfig()

    onOverlayedImageChanged: {
        if (readyToSave && !isUpdatingConfig && root.overlayedImage !== configJsonAdapter.config.overlayedImage) {
            saveConfig()
        }
    }

    onOverlayOpacityChanged: if (readyToSave) saveConfig()

    onWallpaperChanged: {
        if (readyToSave && !isFromMatugenIPC && root.wallpaper !== configJsonAdapter.config.wallpaper) {
            saveConfig()
        }
    }

    function saveConfig() {
        configJsonAdapter.config = {
            wallpaper: root.wallpaper,
            overlayedImage: root.overlayedImage,
            overlayOpacity: root.overlayOpacity,
            isDark: root.isDark,
            scheme: root.scheme,
            barType: root.barType,
            barBgEnabled: root.barBgEnabled,
            fakedows: root.fakedows,
            silent: root.silent,
            autoClearDays: root.autoClearDays
        }

        configWriteTimer.restart()
    }

    FileView {
        id: colorsJsonFile
        path: Quickshell.shellDir + "/config/colors.json"
        blockLoading: true
        watchChanges: true
        onFileChanged: {
            reload()
        }
    }

    Process {
        id: matugenProcess
    }

    function canRunMatugen() {
        var currentTime = Date.now()
        var canRun = (currentTime - lastMatugenTime) >= matugenCooldown
        return canRun
    }

    property string lastMatugenWallpaper: ""

    function runMatugen(imagePath, mode, schemeName) {
        if (!canRunMatugen()) {
            return false
        }

        lastMatugenWallpaper = imagePath
        lastMatugenTime = Date.now()
        matugenProcess.command = [
            "matugen", "image", imagePath,
            "-m", mode,
            "-t", schemeName,
            "--source-color-index", 0
        ]
        matugenProcess.running = true
        return true
    }

    function setTheme(mode) {
        root.isDark = (mode === "dark")

        if (root.wallpaper) {
            runMatugen(root.wallpaper, mode, root.scheme)
        }

        if (configDataLoaded) saveConfig()
    }

    function setScheme(schemeName, mode) {
        isUpdatingConfig = true
        root.scheme = schemeName

        var finalMode = (mode === "dark" || mode === "light") ? mode : (root.isDark ? "dark" : "light")

        root.isDark = (finalMode === "dark")
        isUpdatingConfig = false

        if (configDataLoaded) {
            saveConfig()
        }

        if (root.wallpaper) {
            runMatugen(root.wallpaper, finalMode, schemeName)
        }
    }

    function setWallpaper(path) {
        if (root.wallpaper === path) {
            return
        }

        isUpdatingConfig = true
        root.wallpaper = path
        isUpdatingConfig = false

        if (configDataLoaded) {
            saveConfig()
        }

    }

    // Sets the currently overlayed image (path or file:// URL string).
    // Pass an empty string to clear/remove the overlay.
    function setOverlayedImage(path) {
        if (root.overlayedImage === path) {
            return
        }

        isUpdatingConfig = true
        root.overlayedImage = path
        isUpdatingConfig = false

        if (configDataLoaded) {
            saveConfig()
        }
    }

    // Sets the overlay's transparency. value is a real between 0.0 (fully
    // transparent / invisible) and 1.0 (fully opaque).
    function setOverlayOpacity(value) {
        var clamped = Math.max(0, Math.min(1, value))

        if (root.overlayOpacity === clamped) {
            return
        }

        isUpdatingConfig = true
        root.overlayOpacity = clamped
        isUpdatingConfig = false

        if (configDataLoaded) {
            saveConfig()
        }
    }

}
