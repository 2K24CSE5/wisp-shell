import QtQuick
import qs.configs
import qs.services
import qs.components

Widget {
  id: root

  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int iconPx: UserInterface.size(winW, winH, "bodyMedium")
  readonly property int size: iconPx + sectionSpace

  available: true
  active: Boolean(ClipboardService.isOpen)
  width: size
  height: size
  implicitWidth: size
  implicitHeight: size
  onClicked: ClipboardService.toggleFromWidget(root.widgetRect)

  Text {
    id: iconText
    x: Math.round((parent.width - width) / 2)
    y: Math.round((parent.height - height) / 2)
    text: "content_paste"
    font.family: UserInterface.iconFont
    font.pixelSize: root.iconPx
    color: Theme.text
  }
}
