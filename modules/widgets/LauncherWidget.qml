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

  WispIcon {
    id: iconGraphic
    anchors.centerIn: parent
    screenWidth: root.winW
    screenHeight: root.winH
    iconRole: "action"
    iconSizePx: root.iconPx
    iconColor: Theme.text
    iconScale: root.containsMouse ? 1.06 : 1.0
  }
}
