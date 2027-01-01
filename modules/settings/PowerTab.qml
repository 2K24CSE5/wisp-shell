pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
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
  readonly property int iconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property int barWidth: Math.max(120, Math.min(200, Math.round(winW * 0.13)))
  readonly property int barHeight: UserInterface.size(winW, winH, "bodyMedium")

  Connections {
    target: SettingsService
    function onTabSubViewsChanged() {
      if (!SettingsService.tabSubView("power") && viewStack.showingSubView)
        viewStack.pop();
    }
  }

  ViewStack {
    id: viewStack
    anchors.fill: parent
    winW: root.winW
    winH: root.winH

    Component.onCompleted: {
      const saved = SettingsService.tabSubView("power");
      if (saved.length > 0)
        push(saved);
    }

    onActiveSubViewChanged: {
      SettingsService.setTabSubView("power", activeSubView ? subViewSource : "");
    }

    Flickable {
      id: powerFlick
      anchors.fill: parent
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
          visible: BatteryService.available || BatteryService.peripheralDevices.length > 0
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "battery_full"
          title: "Battery"

          SettingsRow {
            visible: BatteryService.available
            winW: root.winW
            winH: root.winH
            icon: BatteryService.iconName
            title: BatteryService.statusText
            subtitle: {
              const parts = [];
              if (BatteryService.timeRemainingText.length > 0)
                parts.push(BatteryService.timeRemainingText);
              if (BatteryService.powerText.length > 0 && BatteryService.powerWatts > 0.05)
                parts.push(BatteryService.powerText);
              return parts.length > 0 ? parts.join(" • ") : "System battery";
            }
            subtitleColor: BatteryService.isLow ? Theme.error : (BatteryService.charging ? Theme.primary : Theme.muted)

            RowLayout {
              spacing: root.sectionSpace

              Text {
                text: BatteryService.percentage + "%"
                font.family: UserInterface.textFont
                font.pixelSize: root.subLabelFontSize
                font.weight: Font.DemiBold
                color: BatteryService.isLow ? Theme.error : Theme.text
              }

              CapsuleBar {
                Layout.preferredWidth: root.barWidth
                Layout.preferredHeight: root.barHeight
                value: BatteryService.percentage / 100.0
                gap: root.gutterSpace
                fillColor: BatteryService.isLow ? Theme.errorBackdrop : (BatteryService.isWarning ? Theme.warningBackdrop : Theme.primaryBackdrop)
                trackColor: Theme.overlayBackdrop
              }
            }
          }

          AnimatedListView {
            id: peripheralList
            visible: BatteryService.peripheralDevices.length > 0
            animationsEnabled: SettingsService.isOpen
            Layout.fillWidth: true
            Layout.preferredHeight: contentHeight
            interactive: false
            clip: false
            spacing: root.gutterSpace
            model: ScriptModel {
              values: BatteryService.peripheralDevices
              objectProp: "name"
            }

            delegate: SettingsRow {
              id: pRow
              required property var modelData
              width: peripheralList.width
              height: root.rowHeight
              winW: root.winW
              winH: root.winH
              icon: modelData.icon
              title: modelData.name
              subtitle: modelData.charging ? "Charging" : (modelData.isLow ? "Low battery" : "Connected")
              subtitleColor: modelData.isLow ? Theme.error : (modelData.charging ? Theme.primary : Theme.muted)

              RowLayout {
                spacing: root.sectionSpace

                Text {
                  text: pRow.modelData.percentage + "%"
                  font.family: UserInterface.textFont
                  font.pixelSize: root.subLabelFontSize
                  font.weight: Font.DemiBold
                  color: pRow.modelData.isLow ? Theme.error : Theme.text
                }

                CapsuleBar {
                  Layout.preferredWidth: root.barWidth
                  Layout.preferredHeight: root.barHeight
                  value: pRow.modelData.percentage / 100.0
                  gap: root.gutterSpace
                  fillColor: pRow.modelData.isLow ? Theme.errorBackdrop : Theme.primaryBackdrop
                  trackColor: Theme.overlayBackdrop
                }
              }
            }
          }
        }

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "bolt"
          title: "Power Profile"
          highlightable: true

          Repeater {
            model: BatteryService.powerProfileOptions

            delegate: Item {
              id: profileItem
              required property var modelData
              readonly property bool isActive: BatteryService.powerProfile === modelData.value

              Layout.fillWidth: true
              Layout.preferredHeight: root.rowHeight

              InteractiveSurface {
                anchors {
                  fill: parent
                  leftMargin: -root.sectionSpace
                  rightMargin: -root.sectionSpace
                }
                radius: UserInterface.baseRadius
                color: "transparent"
                hoverColor: Theme.subtleTint
                interactive: !profileItem.isActive
                rippleColor: Theme.primary
                pressedScale: 0.99
                onClicked: BatteryService.setPowerProfile(profileItem.modelData.value)

                SettingsRow {
                  anchors {
                    fill: parent
                    leftMargin: root.sectionSpace
                    rightMargin: root.sectionSpace
                  }
                  winW: root.winW
                  winH: root.winH
                  icon: profileItem.modelData.icon
                  title: profileItem.modelData.label
                  subtitle: {
                    if (profileItem.modelData.value === PowerProfile.PowerSaver)
                      return "Extends battery life by reducing performance";
                    if (profileItem.modelData.value === PowerProfile.Performance)
                      return "Prioritizes speed over battery life";
                    return "Balances everyday performance and efficiency";
                  }
                  subtitleColor: profileItem.isActive ? Theme.primary : Theme.muted

                  Text {
                    text: profileItem.isActive ? "check_circle" : "radio_button_unchecked"
                    font.family: UserInterface.iconFont
                    font.pixelSize: root.iconSize
                    color: profileItem.isActive ? Theme.primary : Theme.muted
                    scale: profileItem.isActive ? 1.0 : 0.9

                    Behavior on scale {
                      SpatialAnimation {}
                    }
                  }
                }
              }
            }
          }
        }

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "tune"
          title: "Manage"

          Item {
            visible: BatteryService.available
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.subtleTint
              rippleColor: Theme.primary
              pressedScale: 0.99
              interactive: !viewStack.showingSubView
              onClicked: viewStack.push(Qt.resolvedUrl("BatteryOptionsView.qml"))

              SettingsRow {
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: "battery_full"
                title: "Battery Settings"
                subtitle: {
                  const parts = [];
                  if (BatteryService.chargeLimitSupported)
                    parts.push("Charge limit");
                  parts.push("auto saver", "alerts", "health");
                  const text = parts.join(", ");
                  return text.charAt(0).toUpperCase() + text.slice(1);
                }

                Text {
                  text: "chevron_right"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.iconSize
                  color: Theme.text
                }
              }
            }
          }

          Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.subtleTint
              rippleColor: Theme.primary
              pressedScale: 0.99
              interactive: !viewStack.showingSubView
              onClicked: viewStack.push(Qt.resolvedUrl("IdleView.qml"))

              SettingsRow {
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: "schedule"
                title: "Idle & Lock"
                subtitle: {
                  const parts = ["Timers"];
                  if (BrightnessService.available)
                    parts.push("dim before lock");
                  if (BatteryService.available)
                    parts.push("lid action", "battery overrides");
                  else
                    parts.push("power button");
                  return parts.join(", ");
                }

                Text {
                  text: "chevron_right"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.iconSize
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
