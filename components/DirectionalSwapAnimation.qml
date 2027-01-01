import QtQuick
import qs.configs

ParallelAnimation {
  id: root

  property var fadeTargets: []
  property var translateTargets: []
  property int direction: 1
  property real distance: 16
  property int duration: Motion.durationShort

  NumberAnimation {
    targets: root.fadeTargets
    property: "opacity"
    from: 0.0
    to: 1.0
    duration: root.duration
    easing.type: Easing.Bezier
    easing.bezierCurve: Motion.expressiveEffects
  }

  NumberAnimation {
    targets: root.translateTargets
    property: "x"
    from: root.direction * root.distance
    to: 0
    duration: root.duration
    easing.type: Easing.Bezier
    easing.bezierCurve: Motion.expressiveSpatial
  }
}
