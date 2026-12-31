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

  signal backClicked

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: "Night Light"
      onBackClicked: root.backClicked()
    }

    Flickable {
      id: nightLightFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: pageColumn.implicitHeight
      clip: true

      SmoothScroll {
        view: nightLightFlick
      }

      ColumnLayout {
        id: pageColumn
        width: nightLightFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "nightlight"
          title: "Night Light"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "bedtime"
            title: "Night Light"
            subtitle: "Reduce blue light for comfortable viewing"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: BrightnessService.nightLightEnabled
              onToggled: BrightnessService.toggleNightLight()
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "thermostat"
            title: "Color Temperature"
            subtitle: BrightnessService.nightLightTemp + "K"
            enabled: BrightnessService.nightLightEnabled
            opacity: BrightnessService.nightLightEnabled ? 1.0 : 0.45

            Behavior on opacity {
              NumberAnimation {
                duration: Motion.durationShort
                easing.type: Easing.OutCubic
              }
            }

            Stepper {
              winW: root.winW
              winH: root.winH
              value: BrightnessService.nightLightTemp
              minValue: 2500
              maxValue: 6000
              step: 250
              onChanged: nextValue => BrightnessService.setNightLightTemp(nextValue)
            }
          }
        }

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "schedule"
          title: "Schedule"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "schedule"
            title: "Custom Schedule"
            subtitle: "Automatically turn on and off at set times"
            enabled: BrightnessService.nightLightEnabled
            opacity: BrightnessService.nightLightEnabled ? 1.0 : 0.45

            Behavior on opacity {
              NumberAnimation {
                duration: Motion.durationShort
                easing.type: Easing.OutCubic
              }
            }

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: BrightnessService.nightLightScheduleEnabled
              onToggled: BrightnessService.toggleNightLightSchedule()
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "wb_twilight"
            title: "Start Time"
            subtitle: "Turn on warm light"
            enabled: BrightnessService.nightLightEnabled && BrightnessService.nightLightScheduleEnabled
            opacity: (BrightnessService.nightLightEnabled && BrightnessService.nightLightScheduleEnabled) ? 1.0 : 0.45

            Behavior on opacity {
              NumberAnimation {
                duration: Motion.durationShort
                easing.type: Easing.OutCubic
              }
            }

            Stepper {
              winW: root.winW
              winH: root.winH
              options: BrightnessService.nightLightTimeOptions
              value: BrightnessService.nightLightStartTime
              onChanged: nextValue => BrightnessService.setNightLightStartTime(nextValue)
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "wb_sunny"
            title: "End Time"
            subtitle: "Return to normal color temperature"
            enabled: BrightnessService.nightLightEnabled && BrightnessService.nightLightScheduleEnabled
            opacity: (BrightnessService.nightLightEnabled && BrightnessService.nightLightScheduleEnabled) ? 1.0 : 0.45

            Behavior on opacity {
              NumberAnimation {
                duration: Motion.durationShort
                easing.type: Easing.OutCubic
              }
            }

            Stepper {
              winW: root.winW
              winH: root.winH
              options: BrightnessService.nightLightTimeOptions
              value: BrightnessService.nightLightEndTime
              onChanged: nextValue => BrightnessService.setNightLightEndTime(nextValue)
            }
          }
        }
      }
    }
  }
}
