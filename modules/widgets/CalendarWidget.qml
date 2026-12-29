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
  readonly property int dayPx: UserInterface.size(root.winW, root.winH, "labelSmall")
  readonly property int datePx: UserInterface.size(root.winW, root.winH, "labelMedium")
  readonly property int timePx: UserInterface.size(root.winW, root.winH, "bodyCompact")

  readonly property int rowSpacing: Math.max(6, Math.round(root.gutterSpace * 1.5))
  readonly property int dividerHeight: Math.round(root.timePx * 1.1)

  readonly property int widgetWidth: Math.max(root.iconPx + root.sectionSpace, clockRow.implicitWidth + root.sectionSpace)
  readonly property int widgetHeight: root.iconPx + root.sectionSpace
  readonly property int size: widgetWidth

  available: true
  active: Boolean(CalendarService.isOpen)
  width: widgetWidth
  height: widgetHeight
  implicitWidth: widgetWidth
  implicitHeight: widgetHeight
  onClicked: CalendarService.toggleFromWidget(root.widgetRect)

  RowLayout {
    id: clockRow
    anchors.centerIn: parent
    spacing: root.rowSpacing

    ColumnLayout {
      spacing: -1
      Layout.alignment: Qt.AlignVCenter

      Text {
        text: CalendarService.shortWeekdayText
        font.family: UserInterface.textFont
        font.pixelSize: root.dayPx
        font.bold: true
        color: Theme.primary
        lineHeight: 1.0
      }

      Text {
        text: CalendarService.shortDayMonthText
        font.family: UserInterface.textFont
        font.pixelSize: root.datePx
        font.weight: Font.Medium
        color: Theme.text
        lineHeight: 1.0
      }
    }

    Rectangle {
      implicitWidth: 1
      implicitHeight: root.dividerHeight
      color: Theme.muted
      opacity: 0.65
      Layout.alignment: Qt.AlignVCenter
    }

    Text {
      text: CalendarService.clockText
      font.family: UserInterface.textFont
      font.pixelSize: root.timePx
      font.bold: true
      color: Theme.text
      verticalAlignment: Text.AlignVCenter
      Layout.alignment: Qt.AlignVCenter
    }
  }
}
