pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.services
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Flickable {
      id: calendarBody
      Layout.fillWidth: true
      Layout.fillHeight: true
      clip: true
      contentWidth: width
      contentHeight: sectionsColumn.implicitHeight
      boundsBehavior: Flickable.StopAtBounds

      SmoothScroll {}

      ColumnLayout {
        id: sectionsColumn
        width: calendarBody.width
        spacing: root.layoutSpace

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "schedule"
          title: "Clock"

          SettingsRow {
            id: clockFormatRow
            winW: root.winW
            winH: root.winH
            icon: "schedule"
            title: "Clock Format"
            subtitle: "Switch between 12-hour and 24-hour time"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "12h"
              rightText: "24h"
              checked: Config.clock24Hour
              onToggled: SettingsService.toggleClock24Hour()
            }
          }
        }
      }
    }
  }
}
