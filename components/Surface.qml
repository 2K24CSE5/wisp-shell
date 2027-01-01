import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.components
import qs.services

Item {
  id: root

  property bool card: false
  property bool showResting: true
  property real winW: 0
  property real winH: 0
  property real padX: UserInterface.space(winW, winH, "layout")
  property real padY: UserInterface.space(winW, winH, "section")
  property real contentSpacing: UserInterface.space(winW, winH, "gutter")

  property bool active: false
  property bool hovered: false
  property bool pressed: false
  property color restingColor: Theme.background
  property color surfaceColor: Theme.surfaceBackdrop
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

  default property alias content: body.data

  Layout.fillWidth: root.card
  implicitHeight: root.card ? (body.implicitHeight + (root.padY * 2)) : 0
  anchors.fill: root.card ? undefined : parent
  anchors.margins: root.card ? 0 : -root.inset

  Rectangle {
    visible: root.card || root.showResting
    anchors.fill: parent
    radius: root.radius
    color: root.card ? root.surfaceColor : root.restingColor
    opacity: (root.card || WidgetsService.overviewSettled) ? 1.0 : 0.0

    Behavior on opacity {
      EffectAnimation {
        duration: Motion.durationShort
      }
    }
  }

  Rectangle {
    visible: !root.card
    anchors.fill: parent
    topLeftRadius: root.plateTopLeftRadius
    topRightRadius: root.plateTopRightRadius
    bottomLeftRadius: root.plateBottomLeftRadius
    bottomRightRadius: root.plateBottomRightRadius
    color: root.surfaceColor
    opacity: root.highlighted ? root.activeOpacity : 0.0
    scale: !root.highlighted ? root.inactiveScale : (root.pressed ? root.pressedScale : root.activeScale)

    Behavior on opacity {
      EffectAnimation {}
    }

    Behavior on scale {
      SpatialAnimation {}
    }
  }

  ColumnLayout {
    id: body
    visible: root.card
    anchors {
      left: parent.left
      right: parent.right
      verticalCenter: parent.verticalCenter
      leftMargin: root.padX
      rightMargin: root.padX
    }
    spacing: root.contentSpacing
  }
}
