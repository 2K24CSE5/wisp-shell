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
    id: layout
    anchors.fill: parent
    spacing: root.layoutSpace

    Item {
      id: widgetsBody
      Layout.fillWidth: true
      Layout.fillHeight: true

      ColumnLayout {
        id: sectionsColumn
        anchors {
          top: parent.top
          left: parent.left
          right: parent.right
        }
        spacing: root.layoutSpace

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "vertical_align_center"
          title: "Position"

          SettingsRow {
            id: widgetsPositionRow
            winW: root.winW
            winH: root.winH
            icon: WidgetsService.desiredAtTop ? "align_vertical_top" : "align_vertical_bottom"
            title: "Widgets Position"
            subtitle: "Place clock, battery, and quick settings at top or bottom"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Top"
              rightText: "Bottom"
              checked: WidgetsService.desiredAtTop
              enabled: !WidgetsService.positionSwapping
              onToggled: SettingsService.toggleWidgetsPosition()
            }
          }
        }

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "widgets"
          title: "Behavior"

          SettingsRow {
            id: alwaysShowRow
            winW: root.winW
            winH: root.winH
            icon: WidgetsService.barAtTop ? "dock_to_top" : "dock_to_bottom"
            title: "Always Show Widgets"
            subtitle: "Dock widgets as a bar and reserve screen space"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: WidgetsService.alwaysShowWidgets
              onToggled: SettingsService.toggleAlwaysShowWidgets()
            }
          }
        }
      }
    }
  }
}
