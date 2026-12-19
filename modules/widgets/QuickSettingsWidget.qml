import QtQuick
import qs.configs
import qs.services
import qs.components

Widget {
  id: root

  readonly property int iconPx: UserInterface.iconSize(root.winW, root.winH, "action")
  readonly property int pad: UserInterface.sectionGap(root.winW, root.winH)
  readonly property int spacing: UserInterface.gutterSize(root.winW, root.winH) * 2
  readonly property int iconCount: BluetoothService.available ? 2 : 1
  readonly property bool quickSettingsOpen: (typeof QuickSettingsService !== "undefined" && Boolean(QuickSettingsService.isOpen))

  readonly property int widgetWidth: (iconPx * iconCount) + (spacing * Math.max(0, iconCount - 1)) + pad
  readonly property int widgetHeight: iconPx + pad
  readonly property int size: widgetWidth

  active: root.quickSettingsOpen
  width: widgetWidth
  height: widgetHeight
  implicitWidth: widgetWidth
  implicitHeight: widgetHeight
  onClicked: {
    if (typeof QuickSettingsService !== "undefined" && QuickSettingsService.toggle) {
      QuickSettingsService.toggle();
    }
  }

  Row {
    id: iconRow
    x: Math.round((parent.width - width) / 2)
    y: Math.round((parent.height - height) / 2)
    spacing: root.spacing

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
