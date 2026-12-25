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

    Item {
      id: notificationsBody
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
        }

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
      }
    }
  }
}
