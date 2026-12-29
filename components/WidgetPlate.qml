import QtQuick
import qs.configs
import qs.components
import qs.services

Item {
  id: root

  property bool active: false
  property bool hovered: false
  property bool pressed: false
  property color restingColor: Theme.background
  property color surfaceColor: Theme.surface
  property int inset: 0
  property real radius: UserInterface.baseRadius
  property real inactiveScale: 0.96
  property real activeScale: 1.0
  property real pressedScale: 0.98
  property real activeOpacity: 1.0

  anchors {
    fill: parent
    margins: -root.inset
  }

  Rectangle {
    anchors.fill: parent
    radius: root.radius
    color: root.restingColor
    opacity: WidgetsService.overviewSettled ? 1.0 : 0.0

    Behavior on opacity {
      EffectAnimation {
        duration: Motion.durationShort
      }
    }
  }

  HoverPlate {
    surfaceColor: root.surfaceColor
    inset: 0
    radius: root.radius
    active: root.active
    hovered: root.hovered
    pressed: root.pressed
    inactiveScale: root.inactiveScale
    activeScale: root.activeScale
    pressedScale: root.pressedScale
    activeOpacity: root.activeOpacity
  }
}
