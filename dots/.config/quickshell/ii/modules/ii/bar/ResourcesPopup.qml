import qs.modules.common
import qs.modules.common.widgets
import "./cards"
import qs.services
import QtQuick
import QtQuick.Layouts

StyledPopup {
    id: root
    popupRadius: Appearance.rounding.large

    // Helper function to format KB to GB
    function formatGB(kb) {
        return (kb / (1024 * 1024)).toFixed(1) + " GB";
    }

    ColumnLayout {
        id: columnLayout
        anchors.centerIn: parent
        spacing: 12

        HeroCard {
            id: resourcesHero
            Layout.fillWidth: true
            adaptiveWidth: true
            icon: "developer_board"
            title: `${Math.round(ResourceUsage.cpuUsage * 100)}%`
            subtitle: ResourceUsage.cpuModel
            pillText: ResourceUsage.cpuTemp
            pillIcon: "device_thermostat"
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                ResourceCard {
                    title: Translation.tr("RAM")
                    icon: "memory"
                    shapeString: "Clover4Leaf"
                    shapeColor: Appearance.colors.colSecondaryContainer
                    symbolColor: Appearance.colors.colOnSecondaryContainer

                    resourceName: Translation.tr("Used")
                    resourceValueText: `${Math.round(ResourceUsage.memoryUsedPercentage * 100)}%`
                    resourcePercentage: ResourceUsage.memoryUsedPercentage
                    highlightColor: Appearance.colors.colSecondary
                }

                ResourceCard {
                    visible: ResourceUsage.gpuAvailable
                    title: Translation.tr("GPU")
                    icon: "videogame_asset"
                    shapeString: "Sunny"
                    shapeColor: Appearance.colors.colPrimaryContainer
                    symbolColor: Appearance.colors.colOnPrimaryContainer

                    // Intel iGPU in the main row, the NVIDIA dGPU below it on hybrid laptops
                    readonly property bool mainIsNvidia: !ResourceUsage.intelGpuAvailable
                    resourceName: mainIsNvidia ? ResourceUsage.nvidiaGpuName : "Intel"
                    resourceValueText: mainIsNvidia && !ResourceUsage.nvidiaGpuAwake ? Translation.tr("Asleep")
                        : `${Math.round((mainIsNvidia ? ResourceUsage.nvidiaGpuUsage : ResourceUsage.intelGpuUsage) * 100)}%`
                    resourcePercentage: mainIsNvidia ? ResourceUsage.nvidiaGpuUsage : ResourceUsage.intelGpuUsage
                    highlightColor: Appearance.colors.colPrimary

                    ColumnLayout {
                        visible: ResourceUsage.intelGpuAvailable && ResourceUsage.nvidiaGpuPresent
                        Layout.fillWidth: true
                        Layout.topMargin: -12 // Match the spacing of the main row
                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            StyledText {
                                text: ResourceUsage.nvidiaGpuName
                                font.pixelSize: Appearance.font.pixelSize.small
                                color: Appearance.colors.colOnSurfaceVariant
                            }
                            Item { Layout.fillWidth: true }
                            StyledText {
                                text: ResourceUsage.nvidiaGpuAwake ? `${Math.round(ResourceUsage.nvidiaGpuUsage * 100)}%` : Translation.tr("Asleep")
                                font.weight: Font.DemiBold
                            }
                        }

                        StyledProgressBar {
                            Layout.fillWidth: true
                            value: root.active ? ResourceUsage.nvidiaGpuUsage : 0
                            highlightColor: Appearance.colors.colPrimary

                            Behavior on value {
                                animation: Appearance.animation.elementMoveSlow.numberAnimation.createObject(this)
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                ResourceCard {
                    title: Translation.tr("Storage")
                    icon: "hard_drive"
                    shapeString: "Cookie9Sided"
                    shapeColor: Appearance.colors.colTertiaryContainer
                    symbolColor: Appearance.colors.colOnTertiaryContainer

                    resourceName: Translation.tr("Disk")
                    resourceValueText: `${root.formatGB(ResourceUsage.diskUsed).split(" ")[0]} / ${root.formatGB(ResourceUsage.diskTotal)}`
                    resourcePercentage: ResourceUsage.diskUsedPercentage
                    highlightColor: Appearance.colors.colTertiary
                }

                ResourceCard {
                    visible: Config.options.bar.tooltips.showSwap
                    title: Translation.tr("Swap")
                    icon: "swap_horiz"
                    shapeString: "Ghostish"
                    shapeColor: Appearance.colors.colSecondaryContainer
                    symbolColor: Appearance.colors.colOnSecondaryContainer

                    resourceName: Translation.tr("Used")
                    resourceValueText: `${Math.round(ResourceUsage.swapUsedPercentage * 100)}%`
                    resourcePercentage: ResourceUsage.swapUsedPercentage
                    highlightColor: Appearance.colors.colSecondary
                }
            }
        }
    }
}
