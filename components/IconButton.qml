import QtQuick
import qs.configs
import qs.components

Rectangle {
  id: root

  property real winW: 0
  property real winH: 0

  property string icon: ""
  property real buttonSize: UserInterface.size(winW, winH, "titleMedium")
  property real iconSize: UserInterface.size(winW, winH, "bodyMedium")
  property color backgroundColor: Theme.surface
  property color hoverColor: Theme.overlay
  property color iconColor: Theme.text
  property color hoverIconColor: root.iconColor
  property color rippleColor: Theme.primary

  property bool active: false
  property color activeColor: Theme.primary
  property color activeHoverColor: Qt.lighter(Theme.primary, 1.12)
  property color activeIconColor: Theme.background
  property color activeRippleColor: Theme.background

  property real pressedScale: 0.94

  signal clicked

  implicitWidth: root.buttonSize
  implicitHeight: root.buttonSize
  radius: UserInterface.baseRadius
  color: root.active ? root.activeColor : root.backgroundColor
  clip: true
  scale: buttonMouse.pressed ? root.pressedScale : 1.0

  Behavior on color {
    ColorAnimation {
      duration: Motion.durationShort
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }

  Behavior on scale {
    NumberAnimation {
      duration: Motion.durationMicro
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveSpatial
    }
  }

  HoverPlate {
    radius: root.radius
    surfaceColor: root.active ? root.activeHoverColor : root.hoverColor
    hovered: buttonMouse.containsMouse
    pressed: buttonMouse.pressed
    pressedScale: 1.0
  }

  Text {
    anchors.centerIn: parent
    text: root.icon
    font.family: UserInterface.iconFont
    font.pixelSize: root.iconSize
    color: root.active ? root.activeIconColor : (buttonMouse.containsMouse ? root.hoverIconColor : root.iconColor)
  }

  Ripple {
    id: buttonRipple
    cornerRadius: root.radius
    rippleColor: root.active ? root.activeRippleColor : root.rippleColor
  }

  MouseArea {
    id: buttonMouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onPressed: mouse => buttonRipple.trigger(mouse.x, mouse.y)
    onClicked: root.clicked()
  }
}
