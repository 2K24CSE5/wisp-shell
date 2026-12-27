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

  readonly property var layoutOptions: [
    {
      value: "grid",
      label: "Grid",
      icon: "grid_view"
    },
    {
      value: "list",
      label: "List",
      icon: "view_list"
    }
  ]

  readonly property int historyCount: {
    const usage = (Config.launcherUsage && typeof Config.launcherUsage === "object") ? Config.launcherUsage : {};
    return Object.keys(usage).length;
  }

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Flickable {
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: sectionsColumn.implicitHeight
      clip: true

      SmoothScroll {}

      ColumnLayout {
        id: sectionsColumn
        width: parent.width
        spacing: root.layoutSpace

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "grid_view"
          title: "Layout"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "dashboard"
            title: "View Mode"
            subtitle: "Display apps as a grid or list"

            SegmentedControl {
              winW: root.winW
              winH: root.winH
              segmentColor: Theme.overlay
              hoverColor: Theme.subtle
              options: root.layoutOptions
              value: Config.launcherLayout
              onSelected: nextValue => SettingsService.setLauncherLayout(nextValue)
            }
          }

          SettingsRow {
            enabled: Config.launcherLayout === "grid"
            opacity: Config.launcherLayout === "grid" ? 1.0 : 0.45
            winW: root.winW
            winH: root.winH
            icon: "view_column"
            title: "Grid Columns"
            subtitle: "Number of apps per row in grid mode"

            Behavior on opacity {
              NumberAnimation {
                duration: Motion.durationShort
                easing.type: Easing.OutCubic
              }
            }

            NumberStepper {
              winW: root.winW
              winH: root.winH
              value: Config.launcherColumns
              minValue: 2
              maxValue: 6
              onChanged: nextValue => SettingsService.setLauncherColumns(nextValue)
            }
          }
        }

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "tune"
          title: "Behavior"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "history"
            title: "Sort by Recent"
            subtitle: "Float frequently launched apps to the top"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.launcherSortByRecent
              onToggled: SettingsService.toggleLauncherSortByRecent()
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "info"
            title: "Show Tooltips"
            subtitle: "Show full app name when truncated"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.launcherShowTooltips
              onToggled: SettingsService.toggleLauncherShowTooltips()
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "calculate"
            title: "Calculator"
            subtitle: "Evaluate math expressions in search"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.launcherCalculator
              onToggled: SettingsService.toggleLauncherCalculator()
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "terminal"
            title: "Shell Commands"
            subtitle: "Prefix search with > to run a command"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.launcherShellCommands
              onToggled: SettingsService.toggleLauncherShellCommands()
            }
          }
        }

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "delete_sweep"
          title: "History"

          SettingsRow {
            enabled: root.historyCount > 0
            opacity: root.historyCount > 0 ? 1.0 : 0.45
            winW: root.winW
            winH: root.winH
            icon: "restart_alt"
            title: "Clear Launch History"
            subtitle: clearHistoryBtn.confirming ? "Confirm clearing all tracked apps?" : (root.historyCount > 0 ? (root.historyCount + " tracked app" + (root.historyCount === 1 ? "" : "s")) : "No launch history yet")
            subtitleColor: clearHistoryBtn.confirming ? Theme.error : Theme.muted

            ConfirmActionButton {
              id: clearHistoryBtn
              winW: root.winW
              winH: root.winH
              actionEnabled: root.historyCount > 0
              onConfirmed: SettingsService.resetLauncherUsage()
            }
          }
        }
      }
    }
  }
}
