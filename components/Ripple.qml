import QtQuick
import QtQuick.Effects
import qs.configs

Item {
  id: root

  property color rippleColor: Theme.primary
  property real maxOpacity: 0.14
  property int cornerRadius: UserInterface.baseRadius
  property real topLeftRadius: root.cornerRadius
  property real topRightRadius: root.cornerRadius
  property real bottomLeftRadius: root.cornerRadius
  property real bottomRightRadius: root.cornerRadius
  property bool clipped: true

  readonly property bool running: rippleAnim.running
  readonly property bool useMask: root.clipped && (root.topLeftRadius > 0 || root.topRightRadius > 0 || root.bottomLeftRadius > 0 || root.bottomRightRadius > 0)

  anchors.fill: parent
  visible: rippleAnim.running

  function trigger(pressX, pressY) {
    const cx = (pressX >= 0) ? pressX : width / 2;
    const cy = (pressY >= 0) ? pressY : height / 2;

    const dx = Math.max(cx, width - cx);
    const dy = Math.max(cy, height - cy);
    const targetDiameter = Math.max(1, Math.hypot(dx, dy) * 2);

    wave.centerX = cx;
    wave.centerY = cy;
    wave.targetDiameter = targetDiameter;
    wave.scale = 0;
    wave.opacity = 0;
    rippleAnim.restart();
  }

  Component.onCompleted: {
    Motion.applyCurve(scaleAnim, Motion.emphasizedDecel);
    Motion.applyCurve(fadeAnim, Motion.expressiveEffects);
  }

  Item {
    id: waveCanvas
    anchors.fill: parent
    opacity: root.useMask ? 0.0 : 1.0

    Rectangle {
      id: wave
      property real centerX: 0
      property real centerY: 0
      property real targetDiameter: 100

      x: centerX - targetDiameter / 2
      y: centerY - targetDiameter / 2
      width: targetDiameter
      height: targetDiameter
      radius: targetDiameter / 2
      scale: 0
      color: root.rippleColor
      opacity: 0.0
    }
  }

  Item {
    id: rippleMask
    anchors.fill: parent
    visible: false
    layer.enabled: root.useMask && rippleAnim.running
    layer.smooth: true

    Rectangle {
      anchors.fill: parent
      topLeftRadius: root.topLeftRadius
      topRightRadius: root.topRightRadius
      bottomLeftRadius: root.bottomLeftRadius
      bottomRightRadius: root.bottomRightRadius
      color: "white"
    }
  }

  MultiEffect {
    anchors.fill: parent
    visible: root.useMask && rippleAnim.running
    source: waveCanvas
    maskEnabled: true
    maskSource: rippleMask
    maskThresholdMin: 0.5
    maskSpreadAtMin: 1.0
  }

  ParallelAnimation {
    id: rippleAnim

    onStopped: {
      wave.opacity = 0;
      wave.scale = 0;
    }

    NumberAnimation {
      id: scaleAnim
      target: wave
      property: "scale"
      from: 0
      to: 1
      duration: Motion.durationMedium
    }

    SequentialAnimation {
      EffectAnimation {
        target: wave
        property: "opacity"
        from: 0.0
        to: root.maxOpacity
        duration: Math.max(40, Math.round(Motion.durationMicro * 0.7))
      }

      PauseAnimation {
        duration: Math.round(Motion.durationMicro * 0.6)
      }

      EffectAnimation {
        id: fadeAnim
        target: wave
        property: "opacity"
        from: root.maxOpacity
        to: 0.0
        duration: Motion.durationShort
      }
    }
  }
}
