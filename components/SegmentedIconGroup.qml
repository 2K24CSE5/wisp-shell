pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.components

RowLayout {
  id: root

  property real winW: 0
  property real winH: 0
  property var items: []
  property bool fillButtons: false
  property real buttonSize: UserInterface.size(winW, winH, "titleMedium")
  property real iconSize: UserInterface.size(winW, winH, "bodyLarge")
  property color inactiveColor: Theme.surface
  property color inactiveHoverColor: Theme.overlay

  signal triggered(string key, int index)

  spacing: UserInterface.space(winW, winH, "gutter")

  Repeater {
    model: root.items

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
      topLeftRadius: isFirst ? UserInterface.baseRadius : UserInterface.innerRadius
      bottomLeftRadius: isFirst ? UserInterface.baseRadius : UserInterface.innerRadius
      topRightRadius: isLast ? UserInterface.baseRadius : UserInterface.innerRadius
      bottomRightRadius: isLast ? UserInterface.baseRadius : UserInterface.innerRadius
      active: isActive
      activeColor: Theme.primary
      activeHoverColor: Qt.lighter(Theme.primary, 1.1)
      activeIconColor: Theme.background
      backgroundColor: root.inactiveColor
      inactiveHoverColor: root.inactiveHoverColor
      interactive: true
      onClicked: root.triggered((segBtn.modelData && segBtn.modelData.key) ? String(segBtn.modelData.key) : String(segBtn.index), segBtn.index)
    }
  }
}
