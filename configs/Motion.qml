pragma Singleton
import Quickshell
import QtQuick

Singleton {
  id: root

  readonly property int durationMicro: 140
  readonly property int durationShort: 220
  readonly property int durationMedium: 380
  readonly property int durationLong: 580
  readonly property int durationWallpaper: 720

  readonly property var expressiveSpatial: [0.25, 1.12, 0.5, 1.0, 1.0, 1.0]
  readonly property var expressiveEffects: [0.2, 0.0, 0.0, 1.0, 1.0, 1.0]
  readonly property var emphasizedDecel: [0.05, 0.7, 0.1, 1.0, 1.0, 1.0]
  readonly property var standardAccel: [0.3, 0.0, 0.8, 0.15, 1.0, 1.0]

  readonly property real wallpaperEnterScale: 1.03

  function applyCurve(anim, bezierPoints) {
    if (!anim || !anim.easing || !bezierPoints || bezierPoints.length < 6)
      return;
    anim.easing.type = Easing.Bezier;
    anim.easing.bezierCurve = bezierPoints;
  }
}
