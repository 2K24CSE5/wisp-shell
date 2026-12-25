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
      id: niriBody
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
          icon: "space_dashboard"
          title: "Layout"

          SettingsRow {
            id: openMaximizedRow
            winW: root.winW
            winH: root.winH
            icon: "open_in_full"
            title: "Window Maximized"
            subtitle: "Open new windows maximized by default"

            Toggle {
              winW: root.winW
              winH: root.winH
              checked: Boolean(Config.openWindowMaximized)
              onToggled: SettingsService.toggleOpenWindowMaximized()
            }
          }

          SettingsRow {
            id: gapsRow
            winW: root.winW
            winH: root.winH
            icon: "horizontal_distribute"
            title: "Gaps"
            subtitle: "Adjust the spacing around windows"

            NumberStepper {
              winW: root.winW
              winH: root.winH
              value: Config.layoutGap
              minValue: 0
              maxValue: 48
              onChanged: nextValue => SettingsService.setLayoutGap(nextValue)
            }
          }

          SettingsRow {
            id: radiusRow
            winW: root.winW
            winH: root.winH
            icon: "rounded_corner"
            title: "Corner Radius"
            subtitle: "Adjust the corner radius of windows"

            NumberStepper {
              winW: root.winW
              winH: root.winH
              value: Config.windowRadius
              minValue: 0
              maxValue: 28
              onChanged: nextValue => SettingsService.setWindowRadius(nextValue)
            }
          }
        }
      }
    }
  }
}
