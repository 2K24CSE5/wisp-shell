pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.components
import qs.services
import qs.configs

Modal {
  id: batteryModal
  namespace: "wisp-battery"
  open: BatteryService.isOpen
  needsKeyboard: true
  anchoredToRect: BatteryService.anchorRect.width > 0
  anchorRect: BatteryService.anchorRect
  anchorAbove: !WidgetsService.widgetsAtTop
  cardWidthFor: (w, h) => UserInterface.size(w, h, "batteryWidth")
  cardHeightFor: (w, h) => 0
  onDismissed: BatteryService.close()

  Item {
    id: root

    property real winW: 0
    property real winH: 0

    readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
    readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
    readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")

    readonly property int headerFontSize: UserInterface.size(winW, winH, "bodyLarge")
    readonly property int labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
    readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")
    readonly property int statIconSize: UserInterface.size(winW, winH, "bodyLarge")

    readonly property color accentColor: {
      if (BatteryService.isLow)
        return Theme.error;
      if (BatteryService.isWarning)
        return Theme.warning;
      if (BatteryService.charging)
        return Theme.primary;
      if (BatteryService.fullyCharged || !BatteryService.onBattery)
        return Theme.info;
      return Theme.primary;
    }

    readonly property bool accentStatus: BatteryService.charging || BatteryService.fullyCharged || !BatteryService.onBattery || BatteryService.isLow || BatteryService.isWarning

    readonly property var statItems: {
      const list = [];
      if (BatteryService.healthAvailable) {
        list.push({
          icon: "monitor_heart",
          label: "Health",
          value: BatteryService.healthPercentage + "%"
        });
      }
      if (BatteryService.capacityText.length > 0) {
        list.push({
          icon: "battery_full",
          label: "Capacity",
          value: BatteryService.capacityText
        });
      }
      if (BatteryService.powerText.length > 0) {
        list.push({
          icon: "power",
          label: "Power",
          value: BatteryService.powerText
        });
      }
      if (BatteryService.cycleCountText.length > 0) {
        list.push({
          icon: "cycle",
          label: "Cycles",
          value: BatteryService.cycleCountText
        });
      }
      if (BatteryService.temperatureText.length > 0) {
        list.push({
          icon: "thermostat",
          label: "Temperature",
          value: BatteryService.temperatureText
        });
      }
      return list;
    }

    readonly property var profileItems: {
      const list = [
        {
          value: PowerProfile.PowerSaver,
          label: "Saver",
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

    implicitHeight: bodyLayout.implicitHeight + (layoutSpace * 2)

    ColumnLayout {
      id: bodyLayout
      anchors {
        left: parent.left
        right: parent.right
        top: parent.top
        margins: root.layoutSpace
      }
      spacing: root.sectionSpace

      RowLayout {
        Layout.fillWidth: true
        spacing: root.sectionSpace

        Text {
          Layout.fillWidth: true
          text: "Battery"
          font.family: UserInterface.textFont
          font.pixelSize: root.headerFontSize
          font.weight: Font.Bold
          color: Theme.text
          verticalAlignment: Text.AlignVCenter
        }

        SegmentedControl {
          Layout.alignment: Qt.AlignVCenter
          winW: root.winW
          winH: root.winH
          options: root.profileItems
          value: BatteryService.powerProfile
          onSelected: nextValue => BatteryService.setPowerProfile(nextValue)
        }
      }

      Rectangle {
        id: heroCard
        Layout.fillWidth: true
        implicitHeight: heroCol.implicitHeight + (root.layoutSpace * 2)
        radius: UserInterface.baseRadius
        color: Theme.surface

        readonly property real barHeight: UserInterface.size(root.winW, root.winH, "bodyCompact")
        readonly property real ratio: Math.max(0.0, Math.min(1.0, BatteryService.percentage / 100.0))

        ColumnLayout {
          id: heroCol
          anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: root.layoutSpace
          }
          spacing: root.sectionSpace

          RowLayout {
            Layout.fillWidth: true
            spacing: root.sectionSpace

            Text {
              text: BatteryService.available ? (BatteryService.percentage + "%") : "--"
              font.family: UserInterface.textFont
              font.pixelSize: UserInterface.size(root.winW, root.winH, "headlineMedium")
              font.weight: Font.Bold
              color: Theme.text
              lineHeight: 1.0
              Layout.alignment: Qt.AlignVCenter
            }

            Item {
              Layout.fillWidth: true
            }

            ColumnLayout {
              Layout.alignment: Qt.AlignVCenter
              spacing: root.gutterSpace

              RowLayout {
                Layout.alignment: Qt.AlignRight
                spacing: root.gutterSpace

                Text {
                  text: BatteryService.iconName
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.statIconSize
                  color: root.accentColor

                  Behavior on color {
                    ColorAnimation {
                      duration: Motion.durationShort
                    }
                  }
                }

                Text {
                  text: BatteryService.statusText
                  font.family: UserInterface.textFont
                  font.pixelSize: root.labelFontSize
                  font.weight: Font.DemiBold
                  color: root.accentStatus ? root.accentColor : Theme.text

                  Behavior on color {
                    ColorAnimation {
                      duration: Motion.durationShort
                    }
                  }
                }
              }

              Text {
                Layout.alignment: Qt.AlignRight
                horizontalAlignment: Text.AlignRight
                text: {
                  if (BatteryService.timeRemainingText.length > 0)
                    return BatteryService.timeRemainingText;
                  if (!BatteryService.available)
                    return "No battery detected";
                  if (BatteryService.charging)
                    return "Calculating time...";
                  if (BatteryService.fullyCharged || !BatteryService.onBattery)
                    return "Running on AC power";
                  return "On battery power";
                }
                font.family: UserInterface.textFont
                font.pixelSize: root.subLabelFontSize
                color: Theme.muted
              }
            }
          }

          Item {
            id: batteryTrack
            Layout.fillWidth: true
            Layout.preferredHeight: heroCard.barHeight

            readonly property real effectiveGap: (heroCard.ratio > 0.001 && heroCard.ratio < 0.999) ? root.gutterSpace : 0
            property real fillWidth: width * heroCard.ratio

            Behavior on fillWidth {
              SpatialAnimation {
                duration: Motion.durationMedium
              }
            }

            Rectangle {
              anchors.verticalCenter: parent.verticalCenter
              x: 0
              width: Math.max(0, batteryTrack.fillWidth - (batteryTrack.effectiveGap * 0.5))
              height: parent.height
              radius: height * 0.5
              visible: width > 1
              color: root.accentColor

              Behavior on color {
                ColorAnimation {
                  duration: Motion.durationShort
                }
              }
            }

            Rectangle {
              anchors.verticalCenter: parent.verticalCenter
              x: Math.min(batteryTrack.width, batteryTrack.fillWidth + (batteryTrack.effectiveGap * 0.5))
              width: Math.max(0, batteryTrack.width - x)
              height: parent.height
              radius: height * 0.5
              visible: width > 1
              color: Theme.overlay
            }
          }
        }
      }

      ColumnLayout {
        visible: root.statItems.length > 0
        Layout.fillWidth: true
        spacing: root.gutterSpace

        Repeater {
          model: root.statItems

          delegate: Rectangle {
            id: statCard
            required property var modelData

            Layout.fillWidth: true
            radius: UserInterface.baseRadius
            color: Theme.surface
            implicitHeight: statRow.implicitHeight + (root.sectionSpace * 2)

            RowLayout {
              id: statRow
              anchors {
                left: parent.left
                right: parent.right
                verticalCenter: parent.verticalCenter
                leftMargin: root.layoutSpace
                rightMargin: root.layoutSpace
              }
              spacing: root.sectionSpace

              Text {
                text: statCard.modelData.icon
                font.family: UserInterface.iconFont
                font.pixelSize: root.statIconSize
                color: Theme.text
                verticalAlignment: Text.AlignVCenter
                Layout.alignment: Qt.AlignVCenter
              }

              Text {
                Layout.fillWidth: true
                text: statCard.modelData.label
                font.family: UserInterface.textFont
                font.pixelSize: root.labelFontSize
                color: Theme.muted
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
              }

              Text {
                text: statCard.modelData.value
                font.family: UserInterface.textFont
                font.pixelSize: root.labelFontSize
                font.weight: Font.DemiBold
                color: Theme.text
                verticalAlignment: Text.AlignVCenter
              }
            }
          }
        }
      }

      ColumnLayout {
        visible: BatteryService.peripheralDevices.length > 0
        Layout.fillWidth: true
        Layout.topMargin: root.gutterSpace
        spacing: root.gutterSpace

        Text {
          text: "Connected Devices"
          font.family: UserInterface.textFont
          font.pixelSize: root.subLabelFontSize
          font.weight: Font.DemiBold
          color: Theme.muted
        }

        ColumnLayout {
          Layout.fillWidth: true
          spacing: root.gutterSpace

          Repeater {
            model: BatteryService.peripheralDevices

            delegate: Rectangle {
              id: deviceTile
              required property var modelData
              readonly property color deviceAccent: modelData.isLow ? Theme.error : Theme.primary
              readonly property real ratio: Math.max(0.0, Math.min(1.0, modelData.percentage / 100.0))

              Layout.fillWidth: true
              radius: UserInterface.baseRadius
              color: Theme.surface
              implicitHeight: deviceCol.implicitHeight + (root.sectionSpace * 2)

              ColumnLayout {
                id: deviceCol
                anchors {
                  left: parent.left
                  right: parent.right
                  top: parent.top
                  margins: root.sectionSpace
                }
                spacing: root.gutterSpace

                RowLayout {
                  Layout.fillWidth: true
                  spacing: root.gutterSpace

                  Text {
                    text: deviceTile.modelData.icon
                    font.family: UserInterface.iconFont
                    font.pixelSize: root.statIconSize
                    color: deviceTile.modelData.isLow ? Theme.error : (deviceTile.modelData.charging ? Theme.primary : Theme.text)
                  }

                  Text {
                    Layout.fillWidth: true
                    text: deviceTile.modelData.name
                    font.family: UserInterface.textFont
                    font.pixelSize: root.subLabelFontSize
                    font.weight: Font.Medium
                    color: Theme.muted
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                  }

                  Text {
                    text: deviceTile.modelData.percentage + "%"
                    font.family: UserInterface.textFont
                    font.pixelSize: root.labelFontSize
                    font.weight: Font.DemiBold
                    color: deviceTile.modelData.isLow ? Theme.error : Theme.text
                  }
                }

                Item {
                  id: deviceTrack
                  Layout.fillWidth: true
                  Layout.preferredHeight: UserInterface.size(root.winW, root.winH, "micro")

                  readonly property real effectiveGap: (deviceTile.ratio > 0.001 && deviceTile.ratio < 0.999) ? root.gutterSpace : 0
                  property real fillWidth: width * deviceTile.ratio

                  Behavior on fillWidth {
                    SpatialAnimation {
                      duration: Motion.durationMedium
                    }
                  }

                  Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    x: 0
                    width: Math.max(0, deviceTrack.fillWidth - (deviceTrack.effectiveGap * 0.5))
                    height: parent.height
                    radius: height * 0.5
                    visible: width > 1
                    color: deviceTile.deviceAccent
                  }

                  Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    x: Math.min(deviceTrack.width, deviceTrack.fillWidth + (deviceTrack.effectiveGap * 0.5))
                    width: Math.max(0, deviceTrack.width - x)
                    height: parent.height
                    radius: height * 0.5
                    visible: width > 1
                    color: Theme.overlay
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
