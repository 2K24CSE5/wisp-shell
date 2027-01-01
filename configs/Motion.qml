pragma Singleton
import Quickshell
import QtQuick
import qs.configs

Singleton {
  id: root

  readonly property var speedOptions: [
    { value: "off", label: "Off" },
    { value: "fast", label: "Fast" },
    { value: "default", label: "Default" },
    { value: "slow", label: "Slow" }
  ]

  readonly property real speedMultiplier: {
    if (Config.animationSpeed === "off")
      return 0.0;
    if (Config.animationSpeed === "fast")
      return 0.65;
    if (Config.animationSpeed === "slow")
      return 1.45;
    return 1.0;
  }

  readonly property int durationMicro: Math.round(140 * speedMultiplier)
  readonly property int durationShort: Math.round(220 * speedMultiplier)
  readonly property int durationMedium: Math.round(380 * speedMultiplier)
  readonly property int durationLong: Math.round(580 * speedMultiplier)
  readonly property int durationWallpaper: Math.round(720 * speedMultiplier)

  readonly property var styleOptions: [
    { value: "crisp", label: "Crisp" },
    { value: "smooth", label: "Smooth" },
    { value: "expressive", label: "Expressive" },
    { value: "snappy", label: "Snappy" },
    { value: "bouncy", label: "Bouncy" },
    { value: "elastic", label: "Elastic" }
  ]

  readonly property var expressiveSpatial: {
    if (Config.animationStyle === "crisp")
      return [0.25, 0.1, 0.25, 1.0, 1.0, 1.0];
    if (Config.animationStyle === "smooth")
      return [0.4, 0.0, 0.2, 1.0, 1.0, 1.0];
    if (Config.animationStyle === "snappy")
      return [0.12, 0.9, 0.2, 1.0, 1.0, 1.0];
    if (Config.animationStyle === "bouncy")
      return [0.34, 1.25, 0.64, 1.0, 1.0, 1.0];
    if (Config.animationStyle === "elastic")
      return [0.28, 1.42, 0.52, 1.0, 1.0, 1.0];
    return [0.2, 0.0, 0.0, 1.0, 1.0, 1.0];
  }
  readonly property var expressiveEffects: {
    if (Config.animationStyle === "crisp")
      return [0.25, 0.1, 0.25, 1.0, 1.0, 1.0];
    if (Config.animationStyle === "smooth")
      return [0.4, 0.0, 0.2, 1.0, 1.0, 1.0];
    if (Config.animationStyle === "snappy")
      return [0.12, 0.9, 0.2, 1.0, 1.0, 1.0];
    if (Config.animationStyle === "bouncy" || Config.animationStyle === "elastic")
      return [0.22, 1.0, 0.36, 1.0, 1.0, 1.0];
    return [0.2, 0.0, 0.0, 1.0, 1.0, 1.0];
  }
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
