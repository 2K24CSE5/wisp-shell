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
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int profileHeight: UserInterface.size(winW, winH, "titleLarge")
  readonly property int smallIconSize: UserInterface.size(winW, winH, "bodyMedium")
  readonly property int labelFontSize: UserInterface.size(winW, winH, "labelLarge")

  readonly property var profileItems: {
    const list = [
      {
        id: PowerProfile.PowerSaver,
        label: "Power Saver",
        icon: "eco"
      },
      {
        id: PowerProfile.Balanced,
        label: "Balanced",
        icon: "balance"
      }
    ];
    if (BatteryService.hasPerformanceProfile) {
      list.push({
        id: PowerProfile.Performance,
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

          RowLayout {
            Layout.fillWidth: true
            spacing: root.sectionSpace

            Repeater {
              model: root.profileItems

              delegate: Rectangle {
                id: profileTile
                required property var modelData
                readonly property bool selected: BatteryService.powerProfile === modelData.id

                Layout.fillWidth: true
                Layout.preferredHeight: root.profileHeight
                radius: UserInterface.baseRadius
                color: selected ? Theme.primary : Theme.surface
                clip: true
                scale: profileMouse.pressed ? 0.97 : 1.0

                Behavior on scale {
                  NumberAnimation {
                    duration: Motion.durationMicro
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Motion.expressiveSpatial
                  }
                }

                HoverPlate {
                  radius: profileTile.radius
                  surfaceColor: profileTile.selected ? Qt.lighter(Theme.primary, 1.12) : Theme.overlay
                  hovered: profileMouse.containsMouse
                  pressed: profileMouse.pressed
                  pressedScale: 1.0
                }

                Ripple {
                  id: profileRipple
                  cornerRadius: profileTile.radius
                  rippleColor: profileTile.selected ? Theme.background : Theme.primary
                }

                RowLayout {
                  anchors.centerIn: parent
                  spacing: root.gutterSpace * 2

                  Text {
                    text: profileTile.modelData.icon
                    font.family: UserInterface.iconFont
                    font.pixelSize: root.smallIconSize
                    color: profileTile.selected ? Theme.background : Theme.text
                  }

                  Text {
                    text: profileTile.modelData.label
                    font.family: UserInterface.textFont
                    font.pixelSize: root.labelFontSize
                    font.weight: Font.DemiBold
                    color: profileTile.selected ? Theme.background : Theme.text
                  }
                }

                MouseArea {
                  id: profileMouse
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onPressed: mouse => profileRipple.trigger(mouse.x, mouse.y)
                  onClicked: BatteryService.setPowerProfile(profileTile.modelData.id)
                }
              }
            }
          }
        }

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "battery_full"
          title: "Battery"

          SettingsRow {
            id: lowThresholdRow
            winW: root.winW
            winH: root.winH
            icon: "battery_alert"
            title: "Low Battery Threshold"
            subtitle: "Percentage where battery shows as low"

            Stepper {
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

            Stepper {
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
