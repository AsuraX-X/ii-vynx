import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import Quickshell

Toolbar {
    id: imageToolbar
    visible: modelData !== null
    
    property var modelData: wallpaperSelectorContent.moreOptionsModelData ?? null

    Behavior on implicitWidth {
        animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
    }

    IconToolbarButton {
        implicitWidth: height
        colText: Appearance.colors.colOnPrimary
        onClicked: {
            wallpaperSelectorContent.toggleFavourite(modelData.filePath);
        }
        text: "favorite"
        iconFill: Persistent.states.wallpaper.favourites.includes(modelData?.filePath) ?? false
        StyledToolTip {
            text: Translation.tr("Favourite this wallpaper")
        }
    }
    IconToolbarButton {
        implicitWidth: height
        colText: Appearance.colors.colOnPrimary
        onClicked: {
            wallpaperSelectorContent.selectWallpaperPath(modelData.filePath);
        }
        text: "wallpaper"
        StyledToolTip {
            text: Translation.tr("Set as walpaper")
        }
    }
    IconToolbarButton {
        implicitWidth: height
        colText: Appearance.colors.colOnPrimary
        visible: modelData?.fileUrl.length > 0 ?? false
        onClicked: {
            Qt.openUrlExternally(modelData?.fileUrl)
        }
        text: "link"
        StyledToolTip {
            text: Translation.tr("Open file link")
        }
    }
}