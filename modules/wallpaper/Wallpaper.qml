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

      readonly property string targetSource: WallpaperService.currentWallpaper
      readonly property int bleedMargin: Math.max(24, Math.ceil(Math.max(width, height) * 0.04))
      property string stagedSource: ""

      function applyInitial(url) {
        crossfadeAnim.stop();
        stagedSource = "";
        nextImage.source = "";
        nextImage.opacity = 0.0;
        nextImage.scale = 1.0;
        currentImage.source = url;
        currentImage.opacity = 1.0;
        currentImage.scale = 1.0;
      }

      function startCrossfade() {
        if (!stagedSource || nextImage.source.toString() !== stagedSource)
          return;
        crossfadeAnim.stop();
        nextImage.opacity = 0.0;
        nextImage.scale = Motion.wallpaperEnterScale;
        currentImage.opacity = 1.0;
        currentImage.scale = 1.0;
        crossfadeAnim.start();
      }

      function finishCrossfade() {
        if (nextImage.status === Image.Ready && nextImage.source.toString().length > 0) {
          currentImage.source = nextImage.source;
          currentImage.opacity = 1.0;
          currentImage.scale = 1.0;
        }
        stagedSource = "";
        nextImage.opacity = 0.0;
        nextImage.scale = 1.0;
        nextImage.source = "";
      }

      function handleSourceChange(url) {
        if (!url) {
          crossfadeAnim.stop();
          stagedSource = "";
          nextImage.source = "";
          nextImage.opacity = 0.0;
          nextImage.scale = 1.0;
          currentImage.source = "";
          currentImage.opacity = 0.0;
          currentImage.scale = 1.0;
          return;
        }

        if (currentImage.source.toString() === "") {
          applyInitial(url);
          return;
        }

        if (currentImage.source.toString() === url && !crossfadeAnim.running)
          return;

        stagedSource = url;
        nextImage.source = url;

        if (nextImage.status === Image.Ready) {
          startCrossfade();
        }
      }

      onTargetSourceChanged: handleSourceChange(targetSource)

      Component.onCompleted: {
        Motion.applyCurve(fadeInAnim, Motion.expressiveEffects);
        Motion.applyCurve(scaleSettleAnim, Motion.expressiveEffects);
        if (targetSource)
          applyInitial(targetSource);
      }

      Item {
        anchors.fill: parent
        clip: true

        Image {
          id: currentImage
          anchors.fill: parent
          anchors.margins: -wallpaperWindow.bleedMargin
          fillMode: Image.PreserveAspectCrop
          transformOrigin: Item.Center
          asynchronous: true
          cache: true
          smooth: true
        }

        Image {
          id: nextImage
          anchors.fill: parent
          anchors.margins: -wallpaperWindow.bleedMargin
          fillMode: Image.PreserveAspectCrop
          transformOrigin: Item.Center
          asynchronous: true
          cache: true
          smooth: true
          opacity: 0.0
          scale: 1.0

          onStatusChanged: {
            if (status === Image.Ready && source.toString() === wallpaperWindow.stagedSource) {
              wallpaperWindow.startCrossfade();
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

        onFinished: wallpaperWindow.finishCrossfade()
      }
    }
  }
}
