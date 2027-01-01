import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.services
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  signal backClicked

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: "Idle & Lock"
      titleRole: "bodyLarge"
      onBackClicked: root.backClicked()
    }

    Flickable {
      id: idleFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: idleCol.implicitHeight
      clip: true

      SmoothScroll {
        view: idleFlick
      }

      ColumnLayout {
        id: idleCol
        width: idleFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "schedule"
          title: "Idle"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "coffee"
            title: "Keep Awake"
            subtitle: "Temporarily prevent idle lock and auto suspend"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: IdleService.keepAwake
              onToggled: IdleService.toggleKeepAwake()
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "brightness_low"
            title: "Dim Screen Before Lock"
            subtitle: "Lower display brightness during the fade period"
            visible: BrightnessService.available
            enabled: Config.idleAutoLockMinutes > 0 && Config.idleFadeSeconds > 0
            opacity: (Config.idleAutoLockMinutes > 0 && Config.idleFadeSeconds > 0) ? 1.0 : 0.45

            Behavior on opacity {
              EffectAnimation {
                duration: Motion.durationShort
              }
            }

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.idleDimBeforeLock
              onToggled: nextVal => Config.saveSettings({ idleDimBeforeLock: nextVal })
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
              onToggled: Config.toggle("lockOnSuspend")
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "timer"
            title: "Auto Lock Timer"
            subtitle: "Lock the screen after a period of inactivity"

            Selector {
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

            Selector {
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

            Selector {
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
            icon: "power_settings_new"
            title: "Power Button"
            subtitle: "Action when pressing the hardware power button"

            SegmentedControl {
              winW: root.winW
              winH: root.winH
              segmentColor: Theme.overlayBackdrop
              hoverColor: Theme.subtleTint
              options: [
                { value: "suspend", label: "Suspend" },
                { value: "lock", label: "Lock" },
                { value: "poweroff", label: "Shutdown" },
                { value: "ignore", label: "Nothing" }
              ]
              value: Config.powerButtonAction
              onSelected: nextVal => IdleService.setPowerButtonAction(nextVal)
            }
          }
        }

        SettingsSection {
          visible: BatteryService.available
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "battery_full"
          title: "On Battery"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "timer"
            title: "Auto Lock on Battery"
            subtitle: "Override lock timer while unplugged (Off = same as AC)"

            Selector {
              winW: root.winW
              winH: root.winH
              options: SettingsService.idleAutoLockOptions
              value: Config.idleBatteryAutoLockMinutes
              onChanged: nextValue => Config.saveSettings({ idleBatteryAutoLockMinutes: nextValue })
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "bedtime"
            title: "Auto Suspend on Battery"
            subtitle: "Override suspend timer while unplugged (Off = same as AC)"

            Selector {
              winW: root.winW
              winH: root.winH
              options: SettingsService.idleAutoSuspendOptions
              value: Config.idleBatterySuspendMinutes
              onChanged: nextValue => Config.saveSettings({ idleBatterySuspendMinutes: nextValue })
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "laptop"
            title: "Lid Close Action"
            subtitle: "Action when closing the laptop lid"

            SegmentedControl {
              winW: root.winW
              winH: root.winH
              segmentColor: Theme.overlayBackdrop
              hoverColor: Theme.subtleTint
              options: [
                { value: "suspend", label: "Suspend" },
                { value: "lock", label: "Lock" },
                { value: "nothing", label: "Nothing" }
              ]
              value: Config.lidCloseAction
              onSelected: nextVal => Config.saveSettings({ lidCloseAction: nextVal })
            }
          }
        }
      }
    }
  }
}
