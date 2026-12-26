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

  property bool confirmingClear: false

  Timer {
    id: confirmTimer
    interval: 4000
    onTriggered: root.confirmingClear = false
  }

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
            subtitle: root.confirmingClear ? "Confirm clearing all tracked apps?" : (root.historyCount > 0 ? (root.historyCount + " tracked app" + (root.historyCount === 1 ? "" : "s")) : "No launch history yet")
            subtitleColor: root.confirmingClear ? Theme.error : Theme.muted

            RowLayout {
              readonly property int btnSize: UserInterface.size(root.winW, root.winH, "titleMedium")
              readonly property int iconPx: UserInterface.size(root.winW, root.winH, "bodySmall")
              readonly property int gap: Math.max(2, UserInterface.space(root.winW, root.winH, "gutter"))

              spacing: root.confirmingClear ? gap : 0

              Behavior on spacing {
                NumberAnimation {
                  duration: Motion.durationShort
                  easing.type: Easing.OutCubic
                }
              }

              IconButton {
                id: confirmBtn
                Layout.preferredWidth: root.confirmingClear ? parent.btnSize : 0
                Layout.preferredHeight: parent.btnSize
                opacity: root.confirmingClear ? 1.0 : 0.0
                interactive: root.confirmingClear
                winW: root.winW
                winH: root.winH
                icon: "check"
                buttonSize: parent.btnSize
                iconSize: parent.iconPx
                topLeftRadius: UserInterface.baseRadius
                bottomLeftRadius: UserInterface.baseRadius
                topRightRadius: UserInterface.innerRadius
                bottomRightRadius: UserInterface.innerRadius
                active: true
                activeColor: Theme.error
                activeHoverColor: Qt.lighter(Theme.error, 1.12)
                activeIconColor: Theme.background
                onClicked: {
                  confirmTimer.stop();
                  root.confirmingClear = false;
                  SettingsService.resetLauncherUsage();
                }

                Behavior on Layout.preferredWidth {
                  NumberAnimation {
                    duration: Motion.durationShort
                    easing.type: Easing.OutCubic
                  }
                }

                Behavior on opacity {
                  NumberAnimation {
                    duration: Motion.durationShort
                    easing.type: Easing.OutCubic
                  }
                }
              }

              IconButton {
                id: actionBtn
                Layout.preferredWidth: parent.btnSize
                Layout.preferredHeight: parent.btnSize
                winW: root.winW
                winH: root.winH
                icon: root.confirmingClear ? "close" : "delete"
                buttonSize: parent.btnSize
                iconSize: parent.iconPx
                topLeftRadius: root.confirmingClear ? UserInterface.innerRadius : UserInterface.baseRadius
                bottomLeftRadius: root.confirmingClear ? UserInterface.innerRadius : UserInterface.baseRadius
                topRightRadius: UserInterface.baseRadius
                bottomRightRadius: UserInterface.baseRadius
                backgroundColor: Theme.overlay
                hoverColor: Theme.subtle
                iconColor: Theme.text
                hoverIconColor: root.confirmingClear ? Theme.text : Theme.error
                interactive: root.historyCount > 0
                onClicked: {
                  if (root.confirmingClear) {
                    confirmTimer.stop();
                    root.confirmingClear = false;
                  } else {
                    root.confirmingClear = true;
                    confirmTimer.restart();
                  }
                }

                Behavior on topLeftRadius {
                  NumberAnimation {
                    duration: Motion.durationShort
                    easing.type: Easing.OutCubic
                  }
                }

                Behavior on bottomLeftRadius {
                  NumberAnimation {
                    duration: Motion.durationShort
                    easing.type: Easing.OutCubic
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
