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
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property int statLabelFontSize: UserInterface.size(winW, winH, "labelSmall")
  readonly property var batteryStats: {
    const items = [];
    if (BatteryService.healthPercentage > 0)
      items.push({ label: "Health", value: BatteryService.healthPercentage + "%" });
    if (BatteryService.capacityText.length > 0)
      items.push({ label: "Capacity", value: BatteryService.capacityText });
    if (BatteryService.cycleCountText.length > 0)
      items.push({ label: "Cycles", value: BatteryService.cycleCountText });
    if (BatteryService.temperatureText.length > 0)
      items.push({ label: "Temp", value: BatteryService.temperatureText });
    return items;
  }

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: "Battery Settings"
      titleRole: "bodyLarge"
      onBackClicked: root.backClicked()
    }

    Flickable {
      id: batteryOptsFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: optsCol.implicitHeight
      clip: true

      SmoothScroll {
        view: batteryOptsFlick
      }

      ColumnLayout {
        id: optsCol
        width: batteryOptsFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "battery_saver"
          title: "Charge Care & Automation"

          SettingsRow {
            visible: BatteryService.chargeLimitSupported
            winW: root.winW
            winH: root.winH
            icon: "battery_charging_full"
            title: "Charge Limit"
            subtitle: BatteryService.chargeLimitError.length > 0
              ? BatteryService.chargeLimitError
              : ("Limit charging to " + BatteryService.chargeLimitEnd + "% to preserve battery health")
            subtitleColor: BatteryService.chargeLimitError.length > 0 ? Theme.error : Theme.muted

            Toggle {
              winW: root.winW
              winH: root.winH
              checked: BatteryService.chargeLimitEnabled
              onToggled: nextVal => BatteryService.setChargeLimitEnabled(nextVal)
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "eco"
            title: "Auto Power Saver"
            subtitle: "Switch to Power Saver automatically on low battery"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: Config.autoPowerSaverEnabled
              onToggled: nextVal => {
                Config.saveSettings({ autoPowerSaverEnabled: nextVal });
                BatteryService.evaluateAutoPowerSaver();
              }
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "battery_2_bar"
            title: "Auto Saver Threshold"
            subtitle: "Battery level where Power Saver turns on"
            enabled: Config.autoPowerSaverEnabled
            opacity: Config.autoPowerSaverEnabled ? 1.0 : 0.45

            Behavior on opacity {
              EffectAnimation {
                duration: Motion.durationShort
              }
            }

            Selector {
              winW: root.winW
              winH: root.winH
              value: Config.autoPowerSaverThreshold
              minValue: 5
              maxValue: 50
              step: 5
              onChanged: nextValue => Config.saveSettings({ autoPowerSaverThreshold: nextValue })
            }
          }
        }

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "battery_alert"
          title: "Thresholds & Alerts"

          SettingsRow {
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
              onToggled: Config.toggle("lowBatteryNotification")
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "battery_alert"
            title: "Low Battery Threshold"
            subtitle: "Percentage where battery shows as low"

            Selector {
              winW: root.winW
              winH: root.winH
              value: Config.batteryLowThreshold
              minValue: 5
              maxValue: 50
              onChanged: nextValue => SettingsService.setBatteryLowThreshold(nextValue)
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "battery_3_bar"
            title: "Warning Threshold"
            subtitle: "Percentage where battery shows as warning"

            Selector {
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
          visible: root.batteryStats.length > 0
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "info"
          title: "Details"

          RowLayout {
            Layout.fillWidth: true
            spacing: root.gutterSpace

            Repeater {
              model: root.batteryStats

              delegate: Rectangle {
                id: statDelegate
                required property var modelData
                Layout.fillWidth: true
                Layout.preferredHeight: root.rowHeight
                radius: UserInterface.baseRadius
                color: Theme.overlayBackdrop

                ColumnLayout {
                  anchors.centerIn: parent
                  spacing: 2

                  Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: statDelegate.modelData.label
                    font.family: UserInterface.textFont
                    font.pixelSize: root.statLabelFontSize
                    color: Theme.muted
                  }

                  Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: statDelegate.modelData.value
                    font.family: UserInterface.textFont
                    font.pixelSize: root.subLabelFontSize
                    font.weight: Font.DemiBold
                    color: Theme.text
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
