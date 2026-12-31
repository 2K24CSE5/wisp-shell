import QtQuick
import qs.configs
import qs.components

Rectangle {
  id: root

  property bool interactive: true
  property color hoverColor: Theme.subtleTint
  property color rippleColor: Theme.primary
  property real rippleMaxOpacity: 0.14
  property real pressedScale: 0.96
  property bool showHover: true
  property bool showRipple: true
  property int acceptedButtons: Qt.LeftButton
  property int cursorShape: Qt.PointingHandCursor

  readonly property bool hovered: surfaceMouse.containsMouse
  readonly property bool isPressed: surfaceMouse.pressed

  default property alias content: contentSlot.data

  signal clicked(var mouse)
  signal pressed(var mouse)

  clip: true
  scale: (root.interactive && surfaceMouse.pressed) ? root.pressedScale : 1.0

  Behavior on scale {
    NumberAnimation {
      duration: Motion.durationMicro
      easing.type: Easing.OutCubic
    }
  }

  SurfacePlate {
    visible: root.showHover
    showResting: false
    plateTopLeftRadius: root.topLeftRadius
    plateBottomLeftRadius: root.bottomLeftRadius
    plateTopRightRadius: root.topRightRadius
    plateBottomRightRadius: root.bottomRightRadius
    surfaceColor: root.hoverColor
    hovered: root.interactive && surfaceMouse.containsMouse
    pressed: root.interactive && surfaceMouse.pressed
    pressedScale: 1.0
  }

  Ripple {
    id: surfaceRipple
    visible: root.showRipple && running
    topLeftRadius: root.topLeftRadius
    bottomLeftRadius: root.bottomLeftRadius
    topRightRadius: root.topRightRadius
    bottomRightRadius: root.bottomRightRadius
    rippleColor: root.rippleColor
    maxOpacity: root.rippleMaxOpacity
  }

  MouseArea {
    id: surfaceMouse
    anchors.fill: parent
    enabled: root.interactive
    hoverEnabled: root.interactive
    acceptedButtons: root.acceptedButtons
    cursorShape: root.interactive ? root.cursorShape : Qt.ArrowCursor
    onPressed: mouse => {
      if (root.showRipple)
        surfaceRipple.trigger(mouse.x, mouse.y);
      root.pressed(mouse);
    }
    onClicked: mouse => root.clicked(mouse)
  }

  Item {
    id: contentSlot
    anchors.fill: parent
  }
}
