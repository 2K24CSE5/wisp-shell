pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.services
import qs.components

Widget {
  id: root

  readonly property int sectionSpace: UserInterface.space(root.winW, root.winH, "section")
  readonly property int gutterSpace: UserInterface.space(root.winW, root.winH, "gutter")
  readonly property int iconPx: UserInterface.size(root.winW, root.winH, "bodyMedium")

  readonly property int count: PrivacyService.activeCount
  readonly property bool hasActive: PrivacyService.anyActive

  readonly property int widgetWidth: Math.max(root.iconPx + root.sectionSpace, iconsRow.implicitWidth + root.sectionSpace)
  readonly property int widgetHeight: root.iconPx + root.sectionSpace
  readonly property int size: widgetWidth

  available: true
  active: Boolean(PrivacyService.isOpen)
  width: widgetWidth
  height: widgetHeight
  implicitWidth: widgetWidth
  implicitHeight: widgetHeight
  onClicked: PrivacyService.toggleFromWidget(root.widgetRect)

  RowLayout {
    id: iconsRow
    anchors.centerIn: parent
    spacing: Math.max(root.gutterSpace * 2, Math.round(root.sectionSpace * 0.75))

    Text {
      visible: !root.hasActive
      text: "shield"
      font.family: UserInterface.iconFont
      font.pixelSize: root.iconPx
      color: Theme.text
      verticalAlignment: Text.AlignVCenter
      horizontalAlignment: Text.AlignHCenter
    }

    Repeater {
      model: PrivacyService.activeEntries

      delegate: Text {
        required property var modelData
        text: modelData.icon
        font.family: UserInterface.iconFont
        font.pixelSize: root.iconPx
        color: modelData.key === "screen" ? Theme.error : Theme.primary
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
      }
    }
  }
}
