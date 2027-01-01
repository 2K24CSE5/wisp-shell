pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  property bool actionMode: false
  property var options: []
  property var value: null
  property bool fillWidth: false
  property color segmentColor: Theme.overlayBackdrop
  property color hoverColor: Theme.subtleTint

  property var items: []
  property bool fillButtons: false
  property real buttonSize: UserInterface.size(winW, winH, "titleMedium")
  property real iconSize: UserInterface.size(winW, winH, "bodyLarge")
  property color activeColor: Theme.primaryBackdrop
  property color inactiveColor: Theme.overlayBackdrop
  property color inactiveHoverColor: Theme.subtleTint

  signal selected(var optionValue, int index)
  signal triggered(string key, int index)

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

  implicitWidth: root.actionMode ? actionRow.implicitWidth : rowLayout.implicitWidth
  implicitHeight: root.actionMode ? root.buttonSize : root.controlHeight

  RowLayout {
    id: actionRow
    visible: root.actionMode
    anchors.fill: parent
    spacing: root.gutterSpace

    Repeater {
      model: root.actionMode ? root.items : []

      delegate: IconButton {
        id: segBtn
        required property var modelData
        required property int index

        readonly property bool isFirst: index === 0
        readonly property bool isLast: index === root.items.length - 1
        readonly property bool isActive: Boolean(modelData && modelData.active)

        Layout.fillWidth: root.fillButtons
        Layout.preferredWidth: root.buttonSize
        Layout.preferredHeight: root.buttonSize
        winW: root.winW
        winH: root.winH
        icon: (modelData && modelData.icon) ? String(modelData.icon) : ""
        buttonSize: root.buttonSize
        iconSize: root.iconSize
        topLeftRadius: isFirst ? root.outerRadius : root.innerRadius
        bottomLeftRadius: isFirst ? root.outerRadius : root.innerRadius
        topRightRadius: isLast ? root.outerRadius : root.innerRadius
        bottomRightRadius: isLast ? root.outerRadius : root.innerRadius
        active: isActive
        activeColor: root.activeColor
        activeHoverColor: Qt.lighter(Theme.primary, 1.1)
        activeIconColor: Theme.background
        backgroundColor: root.inactiveColor
        inactiveHoverColor: root.inactiveHoverColor
        interactive: true
        onClicked: root.triggered((segBtn.modelData && segBtn.modelData.key) ? String(segBtn.modelData.key) : String(segBtn.index), segBtn.index)
      }
    }
  }

  RowLayout {
    id: rowLayout
    visible: !root.actionMode
    anchors.fill: parent
    spacing: root.segmentGap

    Repeater {
      model: root.actionMode ? [] : root.options

      delegate: InteractiveSurface {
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

        color: isSelected ? Theme.primaryBackdrop : root.segmentColor
        hoverColor: segment.isSelected ? Qt.lighter(Theme.primary, 1.12) : root.hoverColor
        rippleColor: segment.isSelected ? Theme.background : Theme.primary
        pressedScale: 0.96
        onClicked: root.selected(segment.itemValue, segment.index)

        Behavior on topLeftRadius {
          EffectAnimation {
            duration: Motion.durationMedium
}
        }

        Behavior on bottomLeftRadius {
          EffectAnimation {
            duration: Motion.durationMedium
}
        }

        Behavior on topRightRadius {
          EffectAnimation {
            duration: Motion.durationMedium
}
        }

        Behavior on bottomRightRadius {
          EffectAnimation {
            duration: Motion.durationMedium
}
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
      }
    }
  }
}
