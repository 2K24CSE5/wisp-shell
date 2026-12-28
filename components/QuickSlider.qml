pragma ComponentBehavior: Bound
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
  property bool muted: false
  property bool iconInteractive: false
  property bool expandable: false
  property bool expanded: false
  property bool interactive: true
  property string valueText: Math.round(clampedValue * 100) + "%"
  property color cardColor: Theme.surface

  signal moved(real newValue)
  signal iconClicked
  signal expandClicked

  readonly property real clampedValue: Math.max(0.0, Math.min(1.0, value))
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int actionSize: UserInterface.size(winW, winH, "titleMedium")
  readonly property int iconPx: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int labelFontPx: UserInterface.size(winW, winH, "labelMedium")
  readonly property int valueFontPx: UserInterface.size(winW, winH, "bodyCompact")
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
        hoverColor: Theme.overlay
        rippleColor: Theme.primary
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
        inactiveHoverColor: Theme.overlay
        inactiveRippleColor: Theme.primary
        iconColor: Theme.muted
        hoverIconColor: Theme.text
        interactive: root.interactive
        onClicked: root.expandClicked()
      }
    }

    Item {
      id: sliderArea
      Layout.fillWidth: true
      Layout.preferredHeight: root.trackHeight

      readonly property real rawFillWidth: sliderArea.width * root.clampedValue
      readonly property real effectiveGap: (root.clampedValue > 0.001 && root.clampedValue < 0.999) ? root.gutterSpace : 0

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
        anchors.verticalCenter: parent.verticalCenter
        x: 0
        width: Math.max(0, sliderArea.fillWidth - (sliderArea.effectiveGap * 0.5))
        height: parent.height
        radius: height * 0.5
        visible: width > 1
        color: root.muted ? Theme.subtle : Theme.primary
      }

      Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: Math.min(sliderArea.width, sliderArea.fillWidth + (sliderArea.effectiveGap * 0.5))
        width: Math.max(0, sliderArea.width - x)
        height: parent.height
        radius: height * 0.5
        visible: width > 1
        color: Theme.overlay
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

          const next = Math.max(0.0, Math.min(1.0, Math.round((root.clampedValue + notches * 0.05) * 20) / 20));
          if (next !== root.clampedValue)
            root.moved(next);
        }
      }
    }
  }
}
