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
  readonly property int historyCount: NotificationHistoryService.count

  readonly property var positionOptions: [
    {
      value: "top-left",
      label: "Top Left"
    },
    {
      value: "top-right",
      label: "Top Right"
    },
    {
      value: "bottom-left",
      label: "Bottom Left"
    },
    {
      value: "bottom-right",
      label: "Bottom Right"
    }
  ]

  ColumnLayout {
    id: layout
    anchors.fill: parent
    spacing: root.layoutSpace

    Flickable {
      id: notificationsBody
      Layout.fillWidth: true
      Layout.fillHeight: true
      clip: true
      contentWidth: width
      contentHeight: sectionsColumn.implicitHeight
      boundsBehavior: Flickable.StopAtBounds

      SmoothScroll {}

      ColumnLayout {
        id: sectionsColumn
        width: notificationsBody.width
        spacing: root.layoutSpace

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "place"
          title: "Toast Position"

          SegmentedControl {
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            fillWidth: true
            segmentColor: Theme.overlay
            hoverColor: Theme.subtle
            options: root.positionOptions
            value: Config.toastPosition
            onSelected: nextValue => SettingsService.setToastPosition(nextValue)
          }
        }

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "notifications"
          title: "Behavior"

          SettingsRow {
            id: dndRow
            winW: root.winW
            winH: root.winH
            icon: NotificationService.doNotDisturb ? "notifications_off" : "notifications_active"
            title: "Do Not Disturb"
            subtitle: "Silence incoming notification toasts"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: NotificationService.doNotDisturb
              onToggled: SettingsService.toggleDoNotDisturb()
            }
          }

          SettingsRow {
            id: dndFullscreenRow
            winW: root.winW
            winH: root.winH
            icon: "fullscreen"
            title: "DND on Fullscreen"
            subtitle: "Hide toasts while a window is fullscreen"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.dndOnFullscreen
              onToggled: SettingsService.toggleDndOnFullscreen()
            }
          }

          SettingsRow {
            id: timeoutRow
            winW: root.winW
            winH: root.winH
            icon: "timer"
            title: "Toast Timeout"
            subtitle: "How long toasts stay on screen"

            NumberStepper {
              winW: root.winW
              winH: root.winH
              value: Config.toastTimeout
              minValue: 2
              maxValue: 30
              onChanged: nextValue => SettingsService.setToastTimeout(nextValue)
            }
          }

          SettingsRow {
            id: maxToastsRow
            winW: root.winW
            winH: root.winH
            icon: "layers"
            title: "Max Visible Toasts"
            subtitle: "Maximum toasts stacked on screen"

            NumberStepper {
              winW: root.winW
              winH: root.winH
              value: Config.maxVisibleToasts
              minValue: 1
              maxValue: 8
              onChanged: nextValue => SettingsService.setMaxVisibleToasts(nextValue)
            }
          }

          SettingsRow {
            id: pauseOnHoverRow
            winW: root.winW
            winH: root.winH
            icon: "pause_circle"
            title: "Pause on Hover"
            subtitle: "Keep toasts open while hovering over them"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.toastPauseOnHover
              onToggled: SettingsService.toggleToastPauseOnHover()
            }
          }

          SettingsRow {
            id: criticalAutoDismissRow
            winW: root.winW
            winH: root.winH
            icon: "priority_high"
            title: "Critical Auto-Dismiss"
            subtitle: "Allow urgent notifications to time out"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.criticalAutoDismiss
              onToggled: SettingsService.toggleCriticalAutoDismiss()
            }
          }

          SettingsRow {
            id: soundRow
            winW: root.winW
            winH: root.winH
            icon: Config.notificationSound ? "volume_up" : "volume_off"
            title: "Notification Sound"
            subtitle: "Play a chime on incoming notifications"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.notificationSound
              onToggled: SettingsService.toggleNotificationSound()
            }
          }
        }

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "history"
          title: "History"

          SettingsRow {
            id: saveHistoryRow
            winW: root.winW
            winH: root.winH
            icon: "save"
            title: "Save History"
            subtitle: "Keep dismissed notifications on disk"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.saveNotificationHistory
              onToggled: SettingsService.toggleSaveNotificationHistory()
            }
          }

          SettingsRow {
            id: historyLimitRow
            enabled: Config.saveNotificationHistory
            opacity: Config.saveNotificationHistory ? 1.0 : 0.45
            winW: root.winW
            winH: root.winH
            icon: "format_list_numbered"
            title: "History Limit"
            subtitle: "Maximum dismissed notifications to keep"

            NumberStepper {
              winW: root.winW
              winH: root.winH
              value: Config.notificationHistoryLimit
              minValue: 10
              maxValue: 100
              onChanged: nextValue => SettingsService.setNotificationHistoryLimit(nextValue)
            }
          }

          SettingsRow {
            enabled: root.historyCount > 0
            opacity: root.historyCount > 0 ? 1.0 : 0.45
            winW: root.winW
            winH: root.winH
            icon: "delete_sweep"
            title: "Clear History"
            subtitle: clearHistoryBtn.confirming ? "Confirm clearing saved notifications?" : (root.historyCount > 0 ? (root.historyCount + " saved notification" + (root.historyCount === 1 ? "" : "s")) : "No notification history yet")
            subtitleColor: clearHistoryBtn.confirming ? Theme.error : Theme.muted

            ConfirmActionButton {
              id: clearHistoryBtn
              winW: root.winW
              winH: root.winH
              actionEnabled: root.historyCount > 0
              onConfirmed: NotificationHistoryService.clear()
            }
          }
        }
      }
    }
  }
}
