pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs
import qs.modules.common

/**
 * Runs media mode as a separate Quickshell process (mediamode.qml) so it can render
 * on the dedicated GPU instead of the one drawing the rest of the shell.
 * Used when Config.options.background.mediaMode.useDedicatedGpu is on.
 * Also hides the bar and pauses the wallpaper while media mode (either form) is open.
 */
Singleton {
    id: root

    readonly property bool enabled: Config.ready && Config.options.background.mediaMode.useDedicatedGpu
    readonly property bool running: mediaProc.running
    // Monitor it is shown on, "" = every monitor
    property string screenName: ""

    readonly property bool nvidiaEgl: nvidiaEglFile.loaded

    function shownOn(name: string): bool {
        return root.running && (root.screenName === "" || root.screenName === name);
    }

    function toggle() {
        if (mediaProc.running) {
            mediaProc.running = false;
            return;
        }
        root.screenName = Config.options.background.mediaMode.togglePerMonitor ? (Hyprland.focusedMonitor?.name ?? "") : "";
        mediaProc.running = true;
    }

    FileView {
        id: nvidiaEglFile
        path: "/usr/share/glvnd/egl_vendor.d/10_nvidia.json"
        printErrors: false
    }

    Process {
        id: mediaProc
        command: ["qs", "-p", Quickshell.shellPath("mediamode.qml")]
        environment: root.nvidiaEgl ? ({
            "__NV_PRIME_RENDER_OFFLOAD": "1",
            "__GLX_VENDOR_LIBRARY_NAME": "nvidia",
            "__EGL_VENDOR_LIBRARY_FILENAMES": "/usr/share/glvnd/egl_vendor.d/10_nvidia.json",
            "II_MEDIA_MODE_SCREEN": root.screenName
        }) : ({
            "DRI_PRIME": "1",
            "II_MEDIA_MODE_SCREEN": root.screenName
        })
        stdout: SplitParser { onRead: line => console.log("[MediaModeProcess]", line) }
        stderr: SplitParser { onRead: line => console.log("[MediaModeProcess]", line) }
    }

    GlobalShortcut {
        name: "mediaModeToggle"
        description: "Toggles media mode on press"
        onPressed: if (root.enabled) root.toggle()
    }

    onEnabledChanged: if (!enabled) mediaProc.running = false

    // Open in either form: this process, or the in-shell one (counted per monitor by LyricsService)
    readonly property bool anyOpen: root.running || LyricsService.mediaModeOpenCount > 0
    property bool hidBar: false
    property bool pausedWallpaper: false

    onAnyOpenChanged: {
        const opts = Config.options.background;
        if (anyOpen) {
            if (opts.mediaMode.hideBar && GlobalStates.barOpen) {
                GlobalStates.barOpen = false;
                root.hidBar = true;
            }
            if (opts.mediaMode.pauseWallpaper && opts.externalWallpaper && opts.externalWallpaperCommands.pause.length > 0) {
                Quickshell.execDetached(["bash", "-c", opts.externalWallpaperCommands.pause]);
                root.pausedWallpaper = true;
            }
            return;
        }
        if (root.hidBar) GlobalStates.barOpen = true;
        if (root.pausedWallpaper) Quickshell.execDetached(["bash", "-c", opts.externalWallpaperCommands.resume]);
        root.hidBar = false;
        root.pausedWallpaper = false;
    }
}
