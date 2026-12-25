import QtQuick
import qs.configs
import qs.services
import qs.components

Widget {
  id: root

  readonly property int sectionSpace: UserInterface.space(root.winW, root.winH, "section")
  readonly property int gutterSpace: UserInterface.space(root.winW, root.winH, "gutter")

  readonly property int iconPx: UserInterface.size(root.winW, root.winH, "bodyLarge")
  readonly property int rowSpacing: root.gutterSpace * 2
  readonly property int iconCount: BluetoothService.available ? 2 : 1

  readonly property int widgetWidth: (root.iconPx * root.iconCount) + (root.rowSpacing * Math.max(0, root.iconCount - 1)) + root.sectionSpace
  readonly property int widgetHeight: root.iconPx + root.sectionSpace
  readonly property int size: widgetWidth

  available: Config.showQuickSettingsWidget
  active: Boolean(QuickSettingsService.isOpen)
  width: widgetWidth
  height: widgetHeight
  implicitWidth: widgetWidth
  implicitHeight: widgetHeight
  onClicked: QuickSettingsService.toggle()

  Row {
    id: iconRow
    anchors.centerIn: parent
    spacing: root.rowSpacing

    Text {
      id: networkIcon
      text: NetworkService.iconName
      font.family: UserInterface.iconFont
      font.pixelSize: root.iconPx
      color: NetworkService.connected ? Theme.text : Theme.muted
    }

    Text {
      id: bluetoothIcon
      visible: BluetoothService.available
      text: BluetoothService.iconName
      font.family: UserInterface.iconFont
      font.pixelSize: root.iconPx
      color: (BluetoothService.connected || BluetoothService.powered) ? Theme.text : Theme.muted
    }
  }
}
