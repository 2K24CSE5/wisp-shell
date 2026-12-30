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

    Flickable {
      id: powerFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: sectionsColumn.implicitHeight
      clip: true

      SmoothScroll {
        view: powerFlick
      }

      ColumnLayout {
        id: sectionsColumn
        width: powerFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "bolt"
          title: "Power Profile"
          highlightable: true

          SegmentedControl {
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            fillWidth: true
            segmentColor: Theme.overlay
            hoverColor: Theme.subtle
            options: BatteryService.powerProfileOptions
            value: BatteryService.powerProfile
            onSelected: nextValue => BatteryService.setPowerProfile(nextValue)
          }
        }

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "battery_full"
          title: "Battery"

          SettingsRow {
            id: lowBatteryNotificationRow
            winW: root.winW
            winH: root.winH
            icon: "notifications_active"
            title: "Low Battery Notification"
            subtitle: "Notify when battery drops below the low threshold"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.lowBatteryNotification
              onToggled: SettingsService.toggleLowBatteryNotification()
            }
          }

          SettingsRow {
            id: lowThresholdRow
            winW: root.winW
            winH: root.winH
            icon: "battery_alert"
            title: "Low Battery Threshold"
            subtitle: "Percentage where battery shows as low"

            NumberStepper {
              winW: root.winW
              winH: root.winH
              value: Config.batteryLowThreshold
              minValue: 5
              maxValue: 50
              onChanged: nextValue => SettingsService.setBatteryLowThreshold(nextValue)
            }
          }

          SettingsRow {
            id: warningThresholdRow
            winW: root.winW
            winH: root.winH
            icon: "battery_3_bar"
            title: "Warning Threshold"
            subtitle: "Percentage where battery shows as warning"

            NumberStepper {
              winW: root.winW
              winH: root.winH
              value: Config.batteryWarningThreshold
              minValue: 10
              maxValue: 80
              onChanged: nextValue => SettingsService.setBatteryWarningThreshold(nextValue)
            }
          }
        }

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "schedule"
          title: "Idle"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "timer"
            title: "Auto Lock Timer"
            subtitle: "Lock the screen after a period of inactivity"

            NumberStepper {
              winW: root.winW
              winH: root.winH
              options: SettingsService.idleAutoLockOptions
              value: Config.idleAutoLockMinutes
              onChanged: nextValue => SettingsService.setIdleAutoLockMinutes(nextValue)
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "timelapse"
            title: "Lock Fade Period"
            subtitle: "Fade to black before locking the screen"
            enabled: Config.idleAutoLockMinutes > 0
            opacity: Config.idleAutoLockMinutes > 0 ? 1.0 : 0.45

            Behavior on opacity {
              EffectAnimation {
                duration: Motion.durationShort
              }
            }

            NumberStepper {
              winW: root.winW
              winH: root.winH
              options: SettingsService.idleFadePeriodOptions
              value: Config.idleFadeSeconds
              onChanged: nextValue => SettingsService.setIdleFadeSeconds(nextValue)
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "bedtime"
            title: "Auto Suspend"
            subtitle: "Suspend the system after a period of inactivity"

            NumberStepper {
              winW: root.winW
              winH: root.winH
              options: SettingsService.idleAutoSuspendOptions
              value: Config.idleSuspendMinutes
              onChanged: nextValue => SettingsService.setIdleSuspendMinutes(nextValue)
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "lock_person"
            title: "Lock on Suspend"
            subtitle: "Lock the screen before suspending or closing the lid"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.lockOnSuspend
              onToggled: SettingsService.toggleLockOnSuspend()
            }
          }
        }
      }
    }
  }
}
