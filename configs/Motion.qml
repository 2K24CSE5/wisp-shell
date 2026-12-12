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

  readonly property var expressiveSpatial: [0.2, 0.0, 0.0, 1.0, 1.0, 1.0]
  readonly property var expressiveEffects: [0.2, 0.0, 0.0, 1.0, 1.0, 1.0]
  readonly property var emphasizedDecel: [0.05, 0.7, 0.1, 1.0, 1.0, 1.0]
  readonly property var standardAccel: [0.3, 0.0, 0.8, 0.15, 1.0, 1.0]

  readonly property var expressiveSpatialFast: ({
      dampingRatio: "1.0",
      stiffness: 800,
      epsilon: "0.0001"
    })
  readonly property var expressiveSpatialDefault: ({
      dampingRatio: "1.0",
      stiffness: 380,
      epsilon: "0.0001"
    })
  readonly property var expressiveSpatialSlow: ({
      dampingRatio: "1.0",
      stiffness: 200,
      epsilon: "0.0001"
    })

  readonly property var expressiveEffectsFast: ({
      dampingRatio: "1.0",
      stiffness: 3800,
      epsilon: "0.0001"
    })
  readonly property var expressiveEffectsDefault: ({
      dampingRatio: "1.0",
      stiffness: 1600,
      epsilon: "0.0001"
    })
  readonly property var expressiveEffectsSlow: ({
      dampingRatio: "1.0",
      stiffness: 800,
      epsilon: "0.0001"
    })

  readonly property real wallpaperEnterScale: 1.03

  function applyCurve(anim, bezierPoints) {
    if (!anim || !anim.easing || !bezierPoints || bezierPoints.length < 6)
      return;
    anim.easing.type = Easing.Bezier;
    anim.easing.bezierCurve = bezierPoints;
  }
}
