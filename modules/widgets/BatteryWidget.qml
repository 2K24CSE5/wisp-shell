import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.services
import qs.components

Widget {
  id: root

  readonly property bool hasBattery: (typeof BatteryService !== "undefined") && Boolean(BatteryService.available)
  readonly property bool isCharging: hasBattery && Boolean(BatteryService.charging)
  readonly property int pct: hasBattery ? BatteryService.percentage : 0
  readonly property bool isLow: hasBattery && !isCharging && pct <= 15
  readonly property bool isWarning: hasBattery && !isCharging && pct > 15 && pct <= 30

  readonly property color accentColor: {
    if (root.isCharging)
      return Theme.primary;
    if (root.isLow)
      return Theme.error;
    if (root.isWarning && typeof Theme.warning !== "undefined")
      return Theme.warning;
    return Theme.primary;
  }

  readonly property int sectionSpace: UserInterface.space(root.winW, root.winH, "section")
  readonly property int gutterSpace: UserInterface.space(root.winW, root.winH, "gutter")

  readonly property int labelPx: UserInterface.size(root.winW, root.winH, "labelSmall")
  readonly property int pctPx: UserInterface.size(root.winW, root.winH, "bodyCompact")
  readonly property int iconPx: UserInterface.size(root.winW, root.winH, "bodyLarge")
  readonly property int boltPx: UserInterface.size(root.winW, root.winH, "labelMedium")
  readonly property int rowSpacing: Math.max(1, root.gutterSpace)
  readonly property int colSpacing: Math.round(-2 * (root.pctPx / 11))

  readonly property int widgetWidth: Math.max(root.iconPx + root.sectionSpace, batCol.implicitWidth + root.sectionSpace)
  readonly property int widgetHeight: root.iconPx + root.sectionSpace
  readonly property int size: widgetWidth

  available: hasBattery
  width: widgetWidth
  height: widgetHeight
  implicitWidth: widgetWidth
  implicitHeight: widgetHeight

  ColumnLayout {
    id: batCol
    anchors.centerIn: parent
    spacing: root.colSpacing

    RowLayout {
      spacing: root.rowSpacing
      Layout.alignment: Qt.AlignRight

      Text {
        visible: root.isCharging
        text: "bolt"
        font.family: UserInterface.iconFont
        font.pixelSize: root.boltPx
        color: root.accentColor
        verticalAlignment: Text.AlignVCenter
      }

      Text {
        text: root.isCharging ? "PWR" : "BAT"
        font.family: UserInterface.textFont
        font.pixelSize: root.labelPx
        font.bold: true
        color: root.accentColor
        lineHeight: 1.0
        verticalAlignment: Text.AlignVCenter
      }
    }

    Text {
      text: root.pct + "%"
      font.family: UserInterface.textFont
      font.pixelSize: root.pctPx
      font.weight: Font.DemiBold
      color: Theme.text
      lineHeight: 1.0
      Layout.alignment: Qt.AlignHCenter
    }
  }
}
