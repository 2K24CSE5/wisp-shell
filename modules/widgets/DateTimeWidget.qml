import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.services
import qs.components

Widget {
  id: root

  readonly property int pad: UserInterface.sectionGap(root.winW, root.winH)
  readonly property int iconPx: UserInterface.iconSize(root.winW, root.winH, "action")
  readonly property int dayPx: Math.max(8, Math.round(UserInterface.fontSize(root.winW, root.winH, "badge") * 0.75))
  readonly property int datePx: Math.max(9, Math.round(UserInterface.fontSize(root.winW, root.winH, "badge") * 0.85))
  readonly property int timePx: UserInterface.fontSize(root.winW, root.winH, "label")

  readonly property int widgetWidth: Math.max(iconPx + pad, clockRow.implicitWidth + pad)
  readonly property int widgetHeight: iconPx + pad
  readonly property int size: widgetWidth

  width: widgetWidth
  height: widgetHeight
  implicitWidth: widgetWidth
  implicitHeight: widgetHeight

  RowLayout {
    id: clockRow
    anchors.centerIn: parent
    spacing: Math.max(6, Math.round(UserInterface.gutterSize(root.winW, root.winH) * 1.5))

    ColumnLayout {
      spacing: -1
      Layout.alignment: Qt.AlignVCenter

      Text {
        text: DateTimeService.weekdayText
        font.family: UserInterface.textFont
        font.pixelSize: root.dayPx
        font.bold: true
        color: Theme.primary
        lineHeight: 1.0
      }

      Text {
        text: DateTimeService.dayMonthText
        font.family: UserInterface.textFont
        font.pixelSize: root.datePx
        font.weight: Font.Medium
        color: Theme.text
        lineHeight: 1.0
      }
    }

    Rectangle {
      implicitWidth: 1
      implicitHeight: Math.round(root.timePx * 1.1)
      color: Theme.muted
      opacity: 0.65
      Layout.alignment: Qt.AlignVCenter
    }

    Text {
      text: DateTimeService.clockText
      font.family: UserInterface.textFont
      font.pixelSize: root.timePx
      font.bold: true
      color: Theme.text
      verticalAlignment: Text.AlignVCenter
      Layout.alignment: Qt.AlignVCenter
    }
  }
}
