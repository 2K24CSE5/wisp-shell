import QtQuick
import qs.configs

Rectangle {
  id: root

  property bool active: false
  property bool hovered: false
  property bool pressed: false
  property color surfaceColor: Theme.surface
  property int inset: 0
  property real radius: UserInterface.baseRadius
  property real plateTopLeftRadius: root.radius
  property real plateTopRightRadius: root.radius
  property real plateBottomLeftRadius: root.radius
  property real plateBottomRightRadius: root.radius
  property real inactiveScale: 0.96
  property real activeScale: 1.0
  property real pressedScale: 0.98
  property real activeOpacity: 1.0

  readonly property bool highlighted: active || hovered

  anchors {
    fill: parent
    margins: -root.inset
  }

  topLeftRadius: root.plateTopLeftRadius
  topRightRadius: root.plateTopRightRadius
  bottomLeftRadius: root.plateBottomLeftRadius
  bottomRightRadius: root.plateBottomRightRadius
  color: root.surfaceColor
  opacity: highlighted ? root.activeOpacity : 0.0
  scale: !highlighted ? root.inactiveScale : (pressed ? root.pressedScale : root.activeScale)

  Behavior on opacity {
    NumberAnimation {
      duration: Motion.durationShort
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }

  Behavior on scale {
    NumberAnimation {
      duration: Motion.durationShort
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveSpatial
    }
  }
}
