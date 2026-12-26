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
    const targetRadius = Math.hypot(dx, dy);

    wave.centerX = cx;
    wave.centerY = cy;
    scaleAnim.to = Math.max(1, targetRadius * 2);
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

      x: centerX - width / 2
      y: centerY - height / 2
      width: 0
      height: width
      radius: width / 2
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

    NumberAnimation {
      id: scaleAnim
      target: wave
      property: "width"
      from: 0
      to: 100
      duration: Motion.durationMedium
    }

    SequentialAnimation {
      NumberAnimation {
        target: wave
        property: "opacity"
        from: 0.0
        to: root.maxOpacity
        duration: Motion.durationMicro
      }

      NumberAnimation {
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
