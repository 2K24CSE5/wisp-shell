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

  readonly property int pad: UserInterface.sectionGap(root.winW, root.winH)
  readonly property int labelPx: Math.max(7, Math.round(UserInterface.fontSize(root.winW, root.winH, "badge") * 0.72))
  readonly property int pctPx: UserInterface.fontSize(root.winW, root.winH, "label")
  readonly property int iconPx: UserInterface.iconSize(root.winW, root.winH, "action")

  readonly property int widgetWidth: Math.max(iconPx + pad, batCol.implicitWidth + pad)
  readonly property int widgetHeight: iconPx + pad
  readonly property int size: widgetWidth

  available: hasBattery
  width: widgetWidth
  height: widgetHeight
  implicitWidth: widgetWidth
  implicitHeight: widgetHeight

  ColumnLayout {
    id: batCol
    anchors.centerIn: parent
    spacing: Math.round(-2 * (root.pctPx / 11))

    RowLayout {
      spacing: Math.max(1, Math.round(UserInterface.gutterSize(root.winW, root.winH) * 0.25))
      Layout.alignment: Qt.AlignRight

      Text {
        visible: root.isCharging
        text: "bolt"
        font.family: UserInterface.iconFont
        font.pixelSize: Math.max(8, root.labelPx + 1)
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
