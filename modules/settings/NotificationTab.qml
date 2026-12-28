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
