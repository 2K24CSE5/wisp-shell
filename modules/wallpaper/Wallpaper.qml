import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.configs
import qs.services

Scope {
  id: root

  Variants {
    model: Quickshell.screens

    // qmllint disable uncreatable-type
    PanelWindow {
      id: wallpaperWindow
      required property var modelData
      screen: modelData

      WlrLayershell.layer: WlrLayer.Background
      WlrLayershell.namespace: "wisp-wallpaper"
      exclusionMode: ExclusionMode.Ignore

      anchors {
        top: true
        bottom: true
        left: true
        right: true
      }

      color: Color.background

      Image {
        anchors.fill: parent
        source: WallpaperService.currentWallpaper
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
      }
    }
  }
}
