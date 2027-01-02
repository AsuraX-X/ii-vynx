//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic
//@ pragma Env QT_QUICK_FLICKABLE_WHEEL_DECELERATION=10000

// Media mode on its own, started by services/MediaModeProcess.qml with the
// dedicated GPU's environment. Run: qs -p ~/.config/quickshell/ii/mediamode.qml

import qs.modules.common
import qs.modules.ii.background
import qs.services
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
    readonly property string onlyScreen: Quickshell.env("II_MEDIA_MODE_SCREEN") ?? ""

    Component.onCompleted: {
        MaterialThemeLoader.reapplyTheme()
        LyricsService.mediaModeOpenCount = 1 // allows the album colour change
    }

    Variants {
        model: Quickshell.screens.filter(s => onlyScreen === "" || s.name === onlyScreen)

        PanelWindow {
            id: bgRoot // MediaMode.qml reads bgRoot.monitor / first- and lastWorkspaceId
            required property var modelData
            screen: modelData

            property HyprlandMonitor monitor: Hyprland.monitorFor(modelData)
            property list<var> relevantWindows: HyprlandData.windowList.filter(win => win.monitor == monitor?.id && win.workspace.id >= 0).sort((a, b) => a.workspace.id - b.workspace.id)
            property int firstWorkspaceId: relevantWindows[0]?.workspace.id || 1
            property int lastWorkspaceId: relevantWindows[relevantWindows.length - 1]?.workspace.id || 10

            // Same layer as the shell's background, created later so it sits on top of it
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "quickshell:mediaMode"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"

            Loader {
                anchors.fill: parent
                active: Config.ready
                asynchronous: true
                sourceComponent: MediaMode {}
                opacity: status === Loader.Ready ? 1 : 0
                Behavior on opacity {
                    animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
                }
            }
        }
    }
}
