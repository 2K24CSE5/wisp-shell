pragma ComponentBehavior: Bound
import QtQuick
import qs.configs
import qs.services
import qs.components

Widget {
  id: root

  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int iconPx: UserInterface.size(winW, winH, "bodyMedium")
  readonly property int size: iconPx + sectionSpace
  readonly property bool centerOpen: Boolean(NotificationService.centerOpen)
  readonly property bool dndEnabled: Boolean(NotificationService.doNotDisturb)
  readonly property bool hasUnread: NotificationService.unreadCount > 0

  available: true
  active: root.centerOpen
  width: size
  height: size
  implicitWidth: size
  implicitHeight: size
  onClicked: NotificationService.toggleCenterFromWidget(root.widgetRect)

  Text {
    id: iconText
    x: Math.round((parent.width - width) / 2)
    y: Math.round((parent.height - height) / 2)
    text: root.dndEnabled ? "notifications_off" : (root.hasUnread ? "notifications_active" : "notifications")
    font.family: UserInterface.iconFont
    font.pixelSize: root.iconPx
    color: root.dndEnabled ? Theme.muted : Theme.text
  }

  Rectangle {
    visible: root.hasUnread && !root.dndEnabled
    width: Math.max(6, Math.round(root.iconPx * 0.28))
    height: width
    radius: width / 2
    color: Theme.primary
    anchors {
      top: iconText.top
      right: iconText.right
      topMargin: -1
      rightMargin: -1
    }
  }
}
