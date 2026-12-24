pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.components

RowLayout {
  id: root

  property real winW: 0
  property real winH: 0

  property string icon: ""
  property real value: 0.0
  property bool muted: false
  property bool iconInteractive: false
  property bool expandable: false
  property bool expanded: false
  property string valueText: Math.round(clampedValue * 100) + "%"

  signal moved(real newValue)
  signal iconClicked
  signal expandClicked

  readonly property real clampedValue: Math.max(0.0, Math.min(1.0, value))
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int slotHeight: UserInterface.size(winW, winH, "headlineSmall")
  readonly property int iconSlotWidth: slotHeight
  readonly property int expandSlotWidth: slotHeight
  readonly property int iconPx: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int expandIconPx: UserInterface.size(winW, winH, "bodyWide")
  readonly property int valueFontPx: UserInterface.size(winW, winH, "labelMedium")

  readonly property real outerRadius: UserInterface.baseRadius
  readonly property real innerRadius: Math.min(4, outerRadius)

  Layout.fillWidth: true
  Layout.preferredHeight: slotHeight
  implicitHeight: slotHeight

  Rectangle {
    id: mainPill
    Layout.fillWidth: true
    Layout.fillHeight: true
    clip: true
    radius: root.outerRadius
    color: Theme.surface

    readonly property real sliderLeft: root.iconInteractive ? root.iconSlotWidth : 0
    readonly property real sliderRight: root.expandable ? root.expandSlotWidth : 0

    readonly property real fillWidth: {
      const minW = mainPill.height;
      return minW + Math.max(0, mainPill.width - minW) * root.clampedValue;
    }

    function emitFromX(xPos: real): void {
      const trackStart = root.iconSlotWidth;
      const trackWidth = Math.max(1, mainPill.width - trackStart - mainPill.sliderRight - root.sectionSpace);
      const ratio = Math.max(0.0, Math.min(1.0, (xPos - trackStart) / trackWidth));
      root.moved(ratio);
    }

    Rectangle {
      id: activeFill
      anchors {
        left: parent.left
        top: parent.top
        bottom: parent.bottom
      }
      width: mainPill.fillWidth
      radius: mainPill.radius
      color: root.muted ? Theme.subtle : Theme.primary

      Behavior on width {
        enabled: !sliderMouse.pressed
        NumberAnimation {
          duration: Motion.durationMicro
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveSpatial
        }
      }
    }

    MouseArea {
      id: sliderMouse
      anchors {
        left: parent.left
        top: parent.top
        bottom: parent.bottom
        right: parent.right
        leftMargin: mainPill.sliderLeft
        rightMargin: mainPill.sliderRight
      }
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor

      onPressed: mouse => mainPill.emitFromX(mainPill.sliderLeft + mouse.x)
      onPositionChanged: mouse => {
        if (pressed)
          mainPill.emitFromX(mainPill.sliderLeft + mouse.x);
      }
      onWheel: wheel => {
        const step = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
        root.moved(Math.max(0.0, Math.min(1.0, root.clampedValue + step)));
      }
    }

    RowLayout {
      anchors.fill: parent
      spacing: 0

      Item {
        Layout.preferredWidth: root.iconSlotWidth
        Layout.fillHeight: true

        readonly property real iconPlateRadius: Math.max(4, root.outerRadius - root.gutterSpace)

        HoverPlate {
          visible: root.iconInteractive
          anchors.fill: parent
          anchors.margins: root.gutterSpace
          radius: parent.iconPlateRadius
          plateTopLeftRadius: parent.iconPlateRadius
          plateTopRightRadius: parent.iconPlateRadius
          plateBottomLeftRadius: parent.iconPlateRadius
          plateBottomRightRadius: parent.iconPlateRadius
          surfaceColor: Theme.background
          hovered: iconMouse.containsMouse
          pressed: iconMouse.pressed
          pressedScale: 0.94
        }

        Text {
          anchors.centerIn: parent
          text: root.icon
          font.family: UserInterface.iconFont
          font.pixelSize: root.iconPx
          color: (root.iconInteractive && iconMouse.containsMouse) ? (root.muted ? Theme.text : Theme.primary) : Theme.background
          horizontalAlignment: Text.AlignHCenter
          verticalAlignment: Text.AlignVCenter
        }

        Ripple {
          id: iconRipple
          visible: root.iconInteractive
          cornerRadius: parent.iconPlateRadius
          topLeftRadius: parent.iconPlateRadius
          topRightRadius: parent.iconPlateRadius
          bottomLeftRadius: parent.iconPlateRadius
          bottomRightRadius: parent.iconPlateRadius
          rippleColor: Theme.background
        }

        MouseArea {
          id: iconMouse
          anchors.fill: parent
          enabled: root.iconInteractive
          hoverEnabled: root.iconInteractive
          cursorShape: root.iconInteractive ? Qt.PointingHandCursor : Qt.ArrowCursor
          onPressed: mouse => iconRipple.trigger(mouse.x, mouse.y)
          onClicked: root.iconClicked()
        }
      }

      Item {
        Layout.fillWidth: true
        Layout.fillHeight: true
      }

      Text {
        id: valueLabel
        Layout.rightMargin: root.expandable ? root.gutterSpace : Math.round(root.sectionSpace * 1.15)
        text: root.valueText
        font.family: UserInterface.textFont
        font.pixelSize: root.valueFontPx
        font.weight: Font.DemiBold
        color: Theme.text
      }

      Item {
        id: expandSlot
        visible: root.expandable
        Layout.preferredWidth: root.expandSlotWidth
        Layout.fillHeight: true

        readonly property real expandPlateRadius: Math.max(4, root.outerRadius - root.gutterSpace)

        HoverPlate {
          anchors.fill: parent
          anchors.margins: root.gutterSpace
          radius: parent.expandPlateRadius
          plateTopLeftRadius: parent.expandPlateRadius
          plateTopRightRadius: parent.expandPlateRadius
          plateBottomLeftRadius: parent.expandPlateRadius
          plateBottomRightRadius: parent.expandPlateRadius
          surfaceColor: Theme.background
          hovered: expandMouse.containsMouse
          pressed: expandMouse.pressed
          pressedScale: 0.94
        }

        Text {
          anchors.centerIn: parent
          text: "chevron_right"
          font.family: UserInterface.iconFont
          font.pixelSize: root.expandIconPx
          color: expandMouse.containsMouse ? Theme.primary : Theme.muted
          rotation: root.expanded ? 90 : 0

          Behavior on rotation {
            NumberAnimation {
              duration: Motion.durationShort
              easing.type: Easing.Bezier
              easing.bezierCurve: Motion.expressiveSpatial
            }
          }
        }

        Ripple {
          id: expandRipple
          cornerRadius: parent.expandPlateRadius
          topLeftRadius: parent.expandPlateRadius
          topRightRadius: parent.expandPlateRadius
          bottomLeftRadius: parent.expandPlateRadius
          bottomRightRadius: parent.expandPlateRadius
          rippleColor: Theme.primary
        }

        MouseArea {
          id: expandMouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onPressed: mouse => expandRipple.trigger(mouse.x, mouse.y)
          onClicked: root.expandClicked()
        }
      }
    }

    Item {
      anchors {
        left: parent.left
        top: parent.top
        bottom: parent.bottom
      }
      width: activeFill.width
      clip: true

      Text {
        x: valueLabel.x
        y: valueLabel.y
        width: valueLabel.width
        height: valueLabel.height
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignRight
        text: root.valueText
        font: valueLabel.font
        color: Theme.background
      }
    }
  }
}
