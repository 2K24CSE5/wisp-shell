pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  property var options: []
  property var value: null
  property bool fillWidth: false
  property color segmentColor: Theme.surface
  property color hoverColor: Theme.overlay

  signal selected(var optionValue, int index)

  readonly property int sectionSpace: UserInterface.space(root.winW, root.winH, "section")
  readonly property int gutterSpace: UserInterface.space(root.winW, root.winH, "gutter")

  readonly property int controlHeight: UserInterface.size(root.winW, root.winH, "titleLarge")
  readonly property int labelFontSize: UserInterface.size(root.winW, root.winH, "labelLarge")
  readonly property int iconFontSize: UserInterface.size(root.winW, root.winH, "bodyMedium")
  readonly property int segmentGap: Math.max(2, root.gutterSpace)
  readonly property int outerRadius: UserInterface.baseRadius
  readonly property int innerRadius: UserInterface.innerRadius
  readonly property int horizontalPad: root.sectionSpace + root.gutterSpace * 2

  function optionValue(item): var {
    if (item !== null && typeof item === "object" && "value" in item)
      return item.value;
    return item;
  }

  function optionLabel(item): string {
    if (item !== null && typeof item === "object") {
      if ("label" in item && item.label !== undefined)
        return String(item.label);
      if ("value" in item && item.value !== undefined)
        return String(item.value);
      return "";
    }
    return item !== undefined && item !== null ? String(item) : "";
  }

  function optionIcon(item): string {
    if (item !== null && typeof item === "object" && typeof item.icon === "string")
      return item.icon;
    return "";
  }

  implicitWidth: rowLayout.implicitWidth
  implicitHeight: root.controlHeight

  RowLayout {
    id: rowLayout
    anchors.fill: parent
    spacing: root.segmentGap

    Repeater {
      model: root.options

      delegate: Rectangle {
        id: segment
        required property var modelData
        required property int index

        readonly property var itemValue: root.optionValue(modelData)
        readonly property string itemLabel: root.optionLabel(modelData)
        readonly property string itemIcon: root.optionIcon(modelData)
        readonly property bool isFirst: index === 0
        readonly property bool isLast: index === root.options.length - 1
        readonly property bool isSelected: itemValue === root.value

        readonly property real leftRadius: (isSelected || isFirst) ? root.outerRadius : root.innerRadius
        readonly property real rightRadius: (isSelected || isLast) ? root.outerRadius : root.innerRadius

        Layout.fillWidth: root.fillWidth
        Layout.preferredHeight: root.controlHeight
        implicitWidth: Math.max(root.controlHeight, contentRow.implicitWidth + root.horizontalPad * 2)

        topLeftRadius: leftRadius
        bottomLeftRadius: leftRadius
        topRightRadius: rightRadius
        bottomRightRadius: rightRadius

        color: isSelected ? Theme.primary : root.segmentColor
        clip: true
        scale: segmentMouse.pressed ? 0.96 : 1.0

        Behavior on color {
          ColorAnimation {
            duration: Motion.durationShort
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveEffects
          }
        }

        Behavior on topLeftRadius {
          NumberAnimation {
            duration: Motion.durationMedium
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveEffects
          }
        }

        Behavior on bottomLeftRadius {
          NumberAnimation {
            duration: Motion.durationMedium
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveEffects
          }
        }

        Behavior on topRightRadius {
          NumberAnimation {
            duration: Motion.durationMedium
            easing.type: Easing.Bezier
            easing.bezierCurve: Motion.expressiveEffects
          }
        }

        Behavior on bottomRightRadius {
          NumberAnimation {
            duration: Motion.durationMedium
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
          plateTopLeftRadius: segment.leftRadius
          plateBottomLeftRadius: segment.leftRadius
          plateTopRightRadius: segment.rightRadius
          plateBottomRightRadius: segment.rightRadius
          surfaceColor: segment.isSelected ? Qt.lighter(Theme.primary, 1.12) : root.hoverColor
          hovered: segmentMouse.containsMouse
          pressed: segmentMouse.pressed
          pressedScale: 1.0
        }

        Ripple {
          id: segmentRipple
          topLeftRadius: segment.leftRadius
          bottomLeftRadius: segment.leftRadius
          topRightRadius: segment.rightRadius
          bottomRightRadius: segment.rightRadius
          rippleColor: segment.isSelected ? Theme.background : Theme.primary
        }

        RowLayout {
          id: contentRow
          anchors.centerIn: parent
          spacing: root.gutterSpace * 2

          Text {
            visible: segment.itemIcon.length > 0
            text: segment.itemIcon
            font.family: UserInterface.iconFont
            font.pixelSize: root.iconFontSize
            color: segment.isSelected ? Theme.background : Theme.text
            verticalAlignment: Text.AlignVCenter
          }

          Text {
            visible: segment.itemLabel.length > 0
            text: segment.itemLabel
            font.family: UserInterface.textFont
            font.pixelSize: root.labelFontSize
            font.weight: segment.isSelected ? Font.Bold : Font.Medium
            color: segment.isSelected ? Theme.background : Theme.text
            verticalAlignment: Text.AlignVCenter
          }
        }

        MouseArea {
          id: segmentMouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onPressed: mouse => segmentRipple.trigger(mouse.x, mouse.y)
          onClicked: root.selected(segment.itemValue, segment.index)
        }
      }
    }
  }
}
