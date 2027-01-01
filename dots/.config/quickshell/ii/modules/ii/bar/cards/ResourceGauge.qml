import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.widgets

// A resource shown as a ring with its icon in the middle, value and name below
Rectangle {
    id: gaugeRoot

    property string icon: ""
    property string name: ""
    property string valueText: ""
    property real percentage: 0
    property color highlightColor: Appearance.colors.colPrimary
    property color trackColor: Appearance.colors.colSecondaryContainer
    property bool active: true // Animate from 0 each time the popup opens

    Layout.fillWidth: true
    Layout.preferredWidth: 110
    implicitHeight: column.implicitHeight + 16 * 2
    radius: Appearance.rounding.normal
    color: Appearance.colors.colSurfaceContainerHigh

    ColumnLayout {
        id: column
        anchors.centerIn: parent
        spacing: 8

        CircularProgress {
            Layout.alignment: Qt.AlignHCenter
            implicitSize: 64
            lineWidth: 5
            value: gaugeRoot.active ? gaugeRoot.percentage : 0
            colPrimary: gaugeRoot.highlightColor
            colSecondary: gaugeRoot.trackColor

            MaterialSymbol {
                anchors.centerIn: parent
                text: gaugeRoot.icon
                iconSize: Appearance.font.pixelSize.huge
                color: gaugeRoot.highlightColor
            }
        }

        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 0

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: gaugeRoot.valueText
                font.weight: Font.DemiBold
            }
            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: gaugeRoot.name
                font.pixelSize: Appearance.font.pixelSize.small
                color: Appearance.colors.colOnSurfaceVariant
            }
        }
    }
}
