import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects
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

      Item {
        id: overviewBlurBg
        anchors.fill: parent
        opacity: (Config.overviewBlur && NiriService.overviewOpen) ? 1.0 : 0.0
        visible: opacity > 0.01

        Behavior on opacity {
          EffectAnimation {
            duration: Motion.durationWallpaper
          }
        }

        Image {
          id: backdropSourceImg
          anchors.fill: parent
          scale: 1.08
          transformOrigin: Item.Center
          fillMode: WallpaperService.fillMode
          sourceSize: Qt.size(Math.max(1, Math.round(width / 4)), Math.max(1, Math.round(height / 4)))
          asynchronous: true
          cache: true
          smooth: true
          source: Config.overviewBlur ? WallpaperService.displayedSource : ""
          visible: false
        }

        MultiEffect {
          anchors.fill: parent
          source: backdropSourceImg
          blurEnabled: overviewBlurBg.visible
          blur: 1.0
          blurMax: Math.max(28, Math.min(64, Math.round(Config.blurPasses * 16)))
          brightness: Math.max(-0.22, Math.min(-0.08, -(Theme.activeBlur.backdrop * 0.22)))
          contrast: 0.06
          saturation: Math.max(0.0, Math.min(0.55, Theme.activeBlur.saturation - 0.95))
          autoPaddingEnabled: false

          Behavior on brightness {
            EffectAnimation {
              duration: Motion.durationMedium
            }
          }

          Behavior on saturation {
            EffectAnimation {
              duration: Motion.durationMedium
            }
          }
        }

        Rectangle {
          anchors.fill: parent
          color: Theme.background
          opacity: Math.max(0.28, Math.min(0.52, Theme.activeBlur.backdrop * 0.58))

          Behavior on opacity {
            EffectAnimation {
              duration: Motion.durationMedium
            }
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
          property bool useFallback: false
          anchors.fill: parent
          anchors.margins: -UserInterface.wallpaperBleedFor(wallpaperWindow.width, wallpaperWindow.height, Motion.wallpaperEnterScale)
          fillMode: WallpaperService.fillMode
          transformOrigin: Item.Center
          asynchronous: true
          cache: true
          smooth: true
          mipmap: true
          source: useFallback ? Directory.toFileUrl(Config.wallpaper) : WallpaperService.displayedSource
          opacity: (source.toString().length > 0 && !SettingsService.restarting && status === Image.Ready) ? 1.0 : 0.0

          onStatusChanged: {
            const fallbackUrl = Directory.toFileUrl(Config.wallpaper);
            if (status === Image.Error && !useFallback && fallbackUrl && source.toString() !== fallbackUrl)
              useFallback = true;
          }

          Connections {
            target: WallpaperService
            function onDisplayedSourceChanged() {
              currentImage.useFallback = false;
            }
          }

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
          fillMode: WallpaperService.fillMode
          transformOrigin: Item.Center
          asynchronous: true
          cache: true
          smooth: true
          mipmap: true
          opacity: 0.0
          scale: 1.0
          source: WallpaperService.stagedSource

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
