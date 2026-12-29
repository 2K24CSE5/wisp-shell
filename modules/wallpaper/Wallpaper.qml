import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import qs.configs
import qs.components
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

      color: Theme.background

      Component.onCompleted: {
        Motion.applyCurve(fadeInAnim, Motion.expressiveEffects);
        Motion.applyCurve(scaleSettleAnim, Motion.expressiveEffects);
      }

      Connections {
        target: WallpaperService

        function onTransitionActiveChanged() {
          if (WallpaperService.transitionActive) {
            nextImage.opacity = WallpaperService.incomingOpacity;
            nextImage.scale = WallpaperService.incomingScale;
            crossfadeAnim.restart();
          } else {
            crossfadeAnim.stop();
            nextImage.opacity = 0.0;
            nextImage.scale = 1.0;
          }
        }
      }

      ClippingRectangle {
        id: wallpaperStage

        property real inset: UserInterface.overviewInset(wallpaperWindow.width, wallpaperWindow.height)

        anchors {
          fill: parent
          margins: wallpaperStage.inset
        }
        radius: NiriService.overviewOpen ? UserInterface.baseRadius : 0
        color: Theme.background

        Behavior on inset {
          EffectAnimation {
            duration: Motion.durationWallpaper
}
        }

        Behavior on radius {
          EffectAnimation {
            duration: Motion.durationWallpaper
}
        }

        Image {
          id: currentImage
          anchors.fill: parent
          anchors.margins: -UserInterface.wallpaperBleedFor(wallpaperWindow.width, wallpaperWindow.height, Motion.wallpaperEnterScale)
          fillMode: Image.PreserveAspectCrop
          transformOrigin: Item.Center
          asynchronous: true
          cache: true
          smooth: true
          source: WallpaperService.displayedSource
          sourceSize: Qt.size(Math.max(1, wallpaperWindow.width), Math.max(1, wallpaperWindow.height))
          opacity: (WallpaperService.displayedSource.length > 0 && !SettingsService.restarting && status === Image.Ready) ? 1.0 : 0.0

          Behavior on opacity {
            EffectAnimation {
              duration: Motion.durationMedium
            }
          }
        }

        Image {
          id: nextImage
          anchors.fill: parent
          anchors.margins: -UserInterface.wallpaperBleedFor(wallpaperWindow.width, wallpaperWindow.height, Motion.wallpaperEnterScale)
          fillMode: Image.PreserveAspectCrop
          transformOrigin: Item.Center
          asynchronous: true
          cache: true
          smooth: true
          opacity: 0.0
          scale: 1.0
          source: WallpaperService.stagedSource
          sourceSize: Qt.size(Math.max(1, wallpaperWindow.width), Math.max(1, wallpaperWindow.height))

          onStatusChanged: {
            if (status === Image.Ready && source.toString() === WallpaperService.stagedSource) {
              WallpaperService.notifyStagedReady(source.toString());
            }
          }
        }
      }

      ParallelAnimation {
        id: crossfadeAnim

        NumberAnimation {
          id: fadeInAnim
          target: nextImage
          property: "opacity"
          from: 0.0
          to: 1.0
          duration: Motion.durationWallpaper
        }

        NumberAnimation {
          id: scaleSettleAnim
          target: nextImage
          property: "scale"
          from: Motion.wallpaperEnterScale
          to: 1.0
          duration: Motion.durationWallpaper
        }

        onFinished: WallpaperService.completeTransition()
      }
    }
  }
}
