import QtQuick
import qs.configs
import qs.services
import qs.components

Widget {
  id: root

  readonly property int sectionSpace: UserInterface.space(root.winW, root.winH, "section")
  readonly property int iconPx: UserInterface.size(root.winW, root.winH, "bodyMedium")
  readonly property int size: iconPx + sectionSpace
  readonly property bool launcherOpen: Boolean(LauncherService.isOpen)

  available: true
  active: root.launcherOpen
  width: size
  height: size
  implicitWidth: size
  implicitHeight: size
  onClicked: LauncherService.toggleFromWidget(root.widgetRect)

  Text {
    id: iconText
    x: Math.round((parent.width - width) / 2)
    y: Math.round((parent.height - height) / 2)
    text: "apps"
    font.family: UserInterface.iconFont
    font.pixelSize: root.iconPx
    color: Theme.text
  }
}
