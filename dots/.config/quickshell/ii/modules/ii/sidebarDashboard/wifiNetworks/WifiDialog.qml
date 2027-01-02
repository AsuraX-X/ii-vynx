import qs
import qs.services
import qs.services.network
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts
import Quickshell

WindowDialog {
    id: root
    backgroundHeight: 600

    RowLayout {
        Layout.fillWidth: true

        WindowDialogTitle {
            Layout.fillWidth: true
            text: Translation.tr("Connect to Wi-Fi")
        }

        RippleButton {
            id: rescanButton
            implicitWidth: 36
            implicitHeight: 36
            buttonRadius: Appearance.rounding.full
            // Centre the arrow over the network list's status icons (check/lock), which sit flush with the content edge
            Layout.rightMargin: -(implicitWidth - Appearance.font.pixelSize.larger) / 2
            enabled: Network.wifiEnabled && !Network.wifiScanning
            opacity: Network.wifiEnabled ? 1 : 0.4
            downAction: () => Network.rescanWifi()
            contentItem: MaterialSymbol {
                id: rescanIcon
                text: "refresh"
                iconSize: Appearance.font.pixelSize.huge
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                color: Appearance.colors.colOnSurfaceVariant

                RotationAnimation on rotation {
                    running: Network.wifiScanning
                    loops: Animation.Infinite
                    from: 0
                    to: 360
                    duration: 1000
                    onStopped: rescanIcon.rotation = 0
                }
            }
            StyledToolTip {
                text: Translation.tr("Rescan")
            }
        }
    }
    WindowDialogSeparator {
        visible: !Network.wifiScanning
    }
    StyledIndeterminateProgressBar {
        visible: Network.wifiScanning
        Layout.fillWidth: true
        Layout.topMargin: -8
        Layout.bottomMargin: -8
        Layout.leftMargin: -Appearance.rounding.large
        Layout.rightMargin: -Appearance.rounding.large
    }
    ListView {
        Layout.fillHeight: true
        Layout.fillWidth: true
        Layout.topMargin: -15
        Layout.bottomMargin: -16
        Layout.leftMargin: -Appearance.rounding.large
        Layout.rightMargin: -Appearance.rounding.large

        clip: true
        spacing: 0

        model: ScriptModel {
            values: Network.friendlyWifiNetworks
        }
        delegate: WifiNetworkItem {
            required property WifiAccessPoint modelData
            wifiNetwork: modelData
            width: ListView.view.width
        }
    }
    WindowDialogSeparator {}
    WindowDialogButtonRow {
        DialogButton {
            buttonText: Translation.tr("Details")
            onClicked: {
                Quickshell.execDetached(["bash", "-c", `${Network.ethernet ? Config.options.apps.networkEthernet : Config.options.apps.network}`]);
                GlobalStates.sidebarRightOpen = false;
            }
        }

        Item {
            Layout.fillWidth: true
        }

        DialogButton {
            buttonText: Translation.tr("Done")
            onClicked: root.dismiss()
        }
    }
}