pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.configs
import qs.services
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")

  readonly property var profileItems: {
    const list = [
      {
        value: PowerProfile.PowerSaver,
        label: "Power Saver",
        icon: "eco"
      },
      {
        value: PowerProfile.Balanced,
        label: "Balanced",
        icon: "balance"
      }
    ];
    if (BatteryService.hasPerformanceProfile) {
      list.push({
        value: PowerProfile.Performance,
        label: "Performance",
        icon: "bolt"
      });
    }
    return list;
  }

  ColumnLayout {
    id: layout
    anchors.fill: parent
    spacing: root.layoutSpace

    Item {
      id: powerBody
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
          icon: "bolt"
          title: "Power Profile"

          SegmentedControl {
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            fillWidth: true
            segmentColor: Theme.overlay
            hoverColor: Theme.subtle
            options: root.profileItems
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
      }
    }
  }
}
