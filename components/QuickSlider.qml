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
  property bool interactive: true
  property string valueText: Math.round(clampedValue * 100) + "%"

  signal moved(real newValue)
  signal iconClicked
  signal expandClicked

  readonly property real clampedValue: Math.max(0.0, Math.min(1.0, value))
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int slotHeight: UserInterface.size(winW, winH, "titleLarge")
  readonly property int iconPx: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int expandIconPx: UserInterface.size(winW, winH, "bodyWide")
  readonly property int valueFontPx: UserInterface.size(winW, winH, "labelMedium")

  readonly property real outerRadius: UserInterface.baseRadius
  readonly property int trackHeight: UserInterface.size(winW, winH, "bodyMedium")
  readonly property int trackGap: UserInterface.space(winW, winH, "gutter")

  Layout.fillWidth: true
  Layout.preferredHeight: slotHeight
  implicitHeight: slotHeight
  spacing: sectionSpace

  IconButton {
    id: iconButton
    winW: root.winW
    winH: root.winH
    Layout.preferredWidth: root.slotHeight
    Layout.preferredHeight: root.slotHeight
    buttonSize: root.slotHeight
    radius: root.outerRadius
    icon: root.icon
    iconSize: root.iconPx
    interactive: root.iconInteractive
    showHover: root.iconInteractive
    showRipple: root.iconInteractive
    backgroundColor: Theme.overlay
    inactiveHoverColor: Theme.subtle
    inactiveRippleColor: Theme.primary
    iconColor: root.muted ? Theme.muted : Theme.text
    hoverIconColor: Theme.text
    onClicked: root.iconClicked()
  }

  Item {
    id: sliderArea
    Layout.fillWidth: true
    Layout.fillHeight: true

    readonly property real rawFillWidth: sliderArea.width * root.clampedValue
    readonly property real effectiveGap: (root.clampedValue > 0.001 && root.clampedValue < 0.999) ? root.trackGap : 0

    property real fillWidth: rawFillWidth

    Behavior on fillWidth {
      enabled: !sliderMouse.pressed
      SpatialAnimation {
        duration: Motion.durationMicro
      }
    }

    function emitFromX(xPos: real): void {
      const ratio = Math.max(0.0, Math.min(1.0, xPos / Math.max(1, sliderArea.width)));
      root.moved(ratio);
    }

    Rectangle {
      id: activeTrack
      anchors.verticalCenter: parent.verticalCenter
      x: 0
      width: Math.max(0, sliderArea.fillWidth - (sliderArea.effectiveGap * 0.5))
      height: root.trackHeight
      radius: height * 0.5
      visible: width > 1
      color: root.muted ? Theme.subtle : Theme.primary
    }

    Rectangle {
      id: inactiveTrack
      anchors.verticalCenter: parent.verticalCenter
      x: Math.min(sliderArea.width, sliderArea.fillWidth + (sliderArea.effectiveGap * 0.5))
      width: Math.max(0, sliderArea.width - x)
      height: root.trackHeight
      radius: height * 0.5
      visible: width > 1
      color: Theme.overlay
    }

    MouseArea {
      id: sliderMouse
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      enabled: root.interactive && sliderArea.visible

      property real wheelAccum: 0

      onPressed: mouse => sliderArea.emitFromX(mouse.x)
      onPositionChanged: mouse => {
        if (pressed)
          sliderArea.emitFromX(mouse.x);
      }

      onWheel: wheel => {
        if (!root.interactive)
          return;
        wheel.accepted = true;

        const dy = wheel.angleDelta.y;
        if (dy === 0)
          return;

        if (wheelAccum * dy < 0)
          wheelAccum = 0;
        wheelAccum += dy;

        const notches = Math.trunc(wheelAccum / 120);
        if (notches === 0)
          return;
        wheelAccum -= notches * 120;

        const next = Math.max(0.0, Math.min(1.0, Math.round((root.clampedValue + notches * 0.05) * 20) / 20));
        if (next !== root.clampedValue)
          root.moved(next);
      }
    }
  }

  TextMetrics {
    id: valueMetrics
    font.family: UserInterface.textFont
    font.pixelSize: root.valueFontPx
    font.weight: Font.DemiBold
    text: "100%"
  }

  Text {
    id: valueLabel
    visible: root.valueText.length > 0
    Layout.preferredWidth: Math.max(valueMetrics.advanceWidth, valueLabel.implicitWidth)
    text: root.valueText
    font.family: UserInterface.textFont
    font.pixelSize: root.valueFontPx
    font.weight: Font.DemiBold
    color: root.muted ? Theme.muted : Theme.text
    horizontalAlignment: Text.AlignRight
    verticalAlignment: Text.AlignVCenter
  }

  IconButton {
    id: expandButton
    visible: root.expandable
    winW: root.winW
    winH: root.winH
    Layout.preferredWidth: root.slotHeight
    Layout.preferredHeight: root.slotHeight
    buttonSize: root.slotHeight
    radius: root.outerRadius
    icon: "chevron_right"
    iconSize: root.expandIconPx
    backgroundColor: "transparent"
    inactiveHoverColor: Theme.overlay
    inactiveRippleColor: Theme.primary
    iconColor: Theme.muted
    hoverIconColor: Theme.text
    onClicked: root.expandClicked()
  }
}
