import QtQuick
import qs.configs
import qs.services
import qs.components

Widget {
  id: root

  readonly property int iconPx: UserInterface.iconSize(root.winW, root.winH, "action")
  readonly property int size: iconPx + UserInterface.sectionGap(root.winW, root.winH)

  active: Boolean(SettingsService.isOpen)
  width: size
  height: size
  implicitWidth: size
  implicitHeight: size
  onClicked: SettingsService.open()

  Text {
    id: iconText
    x: Math.round((parent.width - width) / 2)
    y: Math.round((parent.height - height) / 2)
    text: "settings"
    font.family: UserInterface.iconFont
    font.pixelSize: root.iconPx
    color: Theme.text
  }
}
