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

                ResourceGauge {
                    active: root.active
                    icon: "memory"
                    name: Translation.tr("RAM")
                    valueText: `${Math.round(ResourceUsage.memoryUsedPercentage * 100)}%`
                    percentage: ResourceUsage.memoryUsedPercentage
                    highlightColor: Appearance.colors.colSecondary
                    trackColor: Appearance.colors.colSecondaryContainer
                }

                ResourceGauge {
                    visible: Config.options.bar.tooltips.showSwap
                    active: root.active
                    icon: "swap_horiz"
                    name: Translation.tr("Swap")
                    valueText: `${Math.round(ResourceUsage.swapUsedPercentage * 100)}%`
                    percentage: ResourceUsage.swapUsedPercentage
                    highlightColor: Appearance.colors.colPrimary
                    trackColor: Appearance.colors.colPrimaryContainer
                }

                ResourceGauge {
                    active: root.active
                    icon: "hard_drive"
                    name: `${root.formatGB(ResourceUsage.diskUsed).split(" ")[0]} / ${root.formatGB(ResourceUsage.diskTotal)}`
                    valueText: `${Math.round(ResourceUsage.diskUsedPercentage * 100)}%`
                    percentage: ResourceUsage.diskUsedPercentage
                    highlightColor: Appearance.colors.colTertiary
                    trackColor: Appearance.colors.colTertiaryContainer
                }
            }

            RowLayout {
                visible: ResourceUsage.gpuAvailable
                Layout.fillWidth: true
                spacing: 8

                ResourceGauge {
                    visible: ResourceUsage.intelGpuAvailable
                    active: root.active
                    icon: "videogame_asset"
                    name: "Intel"
                    valueText: `${Math.round(ResourceUsage.intelGpuUsage * 100)}%`
                    percentage: ResourceUsage.intelGpuUsage
                    highlightColor: Appearance.colors.colPrimary
                    trackColor: Appearance.colors.colPrimaryContainer
                }

                ResourceGauge {
                    visible: ResourceUsage.nvidiaGpuPresent
                    active: root.active
                    icon: "videogame_asset"
                    name: ResourceUsage.nvidiaGpuName
                    // Not polled while asleep, so polling never wakes the dGPU
                    valueText: ResourceUsage.nvidiaGpuAwake ? `${Math.round(ResourceUsage.nvidiaGpuUsage * 100)}%` : Translation.tr("Asleep")
                    percentage: ResourceUsage.nvidiaGpuUsage
                    highlightColor: Appearance.colors.colSecondary
                    trackColor: Appearance.colors.colSecondaryContainer
                }
            }
        }
    }
}
