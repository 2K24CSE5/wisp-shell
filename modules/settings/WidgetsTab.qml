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

  readonly property var widgetItems: [
    {
      key: "showSettingsWidget",
      icon: "settings",
      title: "Settings",
      subtitle: "Show the settings button widget"
    },
    {
      key: "showLauncherWidget",
      icon: "apps",
      title: "Launcher",
      subtitle: "Show the app launcher widget"
    },
    {
      key: "showNotificationWidget",
      icon: "notifications",
      title: "Notification",
      subtitle: "Show the notification center widget"
    },
    {
      key: "showCalendarWidget",
      icon: "calendar_today",
      title: "Calendar",
      subtitle: "Show the clock and date widget"
    },
    {
      key: "showBatteryWidget",
      icon: "battery_full",
      title: "Battery",
      subtitle: "Show the battery percentage widget"
    },
    {
      key: "showQuickSettingsWidget",
      icon: "tune",
      title: "Quick Settings",
      subtitle: "Show the network and bluetooth widget"
    },
    {
      key: "showTrayWidget",
      icon: "expand_more",
      title: "Tray",
      subtitle: "Show system tray icons"
    },
    {
      key: "showWorkspaceWidget",
      icon: "view_carousel",
      title: "Workspaces",
      subtitle: "Show the workspace indicator rail"
    },
    {
      key: "showActiveWindowWidget",
      icon: "web_asset",
      title: "Active Window",
      subtitle: "Show the active window strip"
    }
  ]

  ColumnLayout {
    id: layout
    anchors.fill: parent
    spacing: root.layoutSpace

    Flickable {
      id: widgetsBody
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: sectionsColumn.implicitHeight

      SmoothScroll {}

      ColumnLayout {
        id: sectionsColumn
        width: widgetsBody.width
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
              checked: !WidgetsService.desiredAtTop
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
            icon: "dock_to_bottom"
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

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "visibility"
          title: "Visibility"

          Repeater {
            model: root.widgetItems

            delegate: SettingsRow {
              required property var modelData
              winW: root.winW
              winH: root.winH
              icon: modelData.icon
              title: modelData.title
              subtitle: modelData.subtitle

              Toggle {
                winW: root.winW
                winH: root.winH
                leftText: "Off"
                rightText: "On"
                checked: Boolean(Config[modelData.key])
                onToggled: SettingsService.toggleWidget(modelData.key)
              }
            }
          }
        }
      }
    }
  }
}
