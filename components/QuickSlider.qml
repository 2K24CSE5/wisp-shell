import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.components

Rectangle {
  id: root

  property real winW: 0
  property real winH: 0

  property string icon: ""
  property string label: ""
  property real value: 0.0
  property real maxValue: 1.0
  property bool muted: false
  property bool iconInteractive: false
  property bool expandable: false
  property bool expanded: false
  property bool interactive: true
  property string valueText: Math.round(clampedValue * 100) + "%"
  property color cardColor: Theme.surface
  property color trackColor: Theme.overlay

  signal moved(real newValue)
  signal iconClicked
  signal expandClicked

  readonly property real clampedValue: Math.max(0.0, Math.min(maxValue, value))
  readonly property real normalizedValue: maxValue > 0 ? Math.max(0.0, Math.min(1.0, clampedValue / maxValue)) : 0.0
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int actionSize: UserInterface.size(winW, winH, "titleMedium")
  readonly property int iconPx: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int labelFontPx: UserInterface.size(winW, winH, "labelMedium")
  readonly property int valueFontPx: UserInterface.size(winW, winH, "labelMedium")
  readonly property int trackHeight: UserInterface.size(winW, winH, "bodyMedium")

  Layout.fillWidth: true
  implicitHeight: contentCol.implicitHeight + (sectionSpace * 2)
  radius: UserInterface.baseRadius
  color: cardColor

  ColumnLayout {
    id: contentCol
    anchors {
      left: parent.left
      right: parent.right
      top: parent.top
      margins: root.sectionSpace
    }
    spacing: root.gutterSpace

    RowLayout {
      Layout.fillWidth: true
      spacing: root.gutterSpace

      InteractiveSurface {
        Layout.preferredWidth: root.actionSize
        Layout.preferredHeight: root.actionSize
        Layout.alignment: Qt.AlignVCenter
        radius: UserInterface.baseRadius
        color: "transparent"
        hoverColor: root.muted ? Theme.mutedTint : Theme.subtleTint
        rippleColor: root.muted ? Theme.muted : Theme.primary
        interactive: root.iconInteractive && root.interactive
        showHover: interactive
        showRipple: interactive
        onClicked: root.iconClicked()

        Text {
          anchors.centerIn: parent
          text: root.icon
          font.family: UserInterface.iconFont
          font.pixelSize: root.iconPx
          color: root.muted ? Theme.muted : Theme.text
        }
      }

      Text {
        Layout.fillWidth: true
        text: root.label
        font.family: UserInterface.textFont
        font.pixelSize: root.labelFontPx
        font.weight: Font.Medium
        color: Theme.muted
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
      }

      Text {
        visible: root.valueText.length > 0
        text: root.valueText
        font.family: UserInterface.textFont
        font.pixelSize: root.valueFontPx
        font.weight: Font.DemiBold
        color: root.muted ? Theme.muted : Theme.text
        verticalAlignment: Text.AlignVCenter
      }

      IconButton {
        visible: root.expandable
        winW: root.winW
        winH: root.winH
        Layout.preferredWidth: root.actionSize
        Layout.preferredHeight: root.actionSize
        Layout.alignment: Qt.AlignVCenter
        buttonSize: root.actionSize
        iconSize: root.iconPx
        radius: UserInterface.baseRadius
        icon: "chevron_right"
        backgroundColor: "transparent"
        inactiveHoverColor: Theme.subtleTint
        inactiveRippleColor: Theme.primary
        iconColor: Theme.muted
        hoverIconColor: Theme.text
        interactive: root.interactive
        onClicked: root.expandClicked()
      }
    }

    CapsuleBar {
      id: sliderArea
      Layout.fillWidth: true
      Layout.preferredHeight: root.trackHeight
      value: root.normalizedValue
      gap: root.gutterSpace
      fillColor: root.muted ? Theme.subtle : Theme.primary
      trackColor: root.trackColor
      animate: !sliderMouse.pressed

      function emitFromX(xPos: real): void {
        const ratio = Math.max(0.0, Math.min(1.0, xPos / Math.max(1, sliderArea.width)));
        root.moved(ratio * root.maxValue);
      }

      MouseArea {
        id: sliderMouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        enabled: root.interactive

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

          const next = Math.max(0.0, Math.min(root.maxValue, Math.round((root.clampedValue + notches * 0.05) * 20) / 20));
          if (next !== root.clampedValue)
            root.moved(next);
        }
      }
    }
  }
}
