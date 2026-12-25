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
      readonly property int heroFontSize: UserInterface.size(winW, winH, "titleLarge")
      readonly property int heroIconSize: UserInterface.size(winW, winH, "titleLarge")
      readonly property int labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
      readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")
      readonly property int smallIconSize: UserInterface.size(winW, winH, "bodyMedium")
      readonly property int barHeight: Math.max(8, UserInterface.size(winW, winH, "nano"))
      readonly property int profileHeight: UserInterface.size(winW, winH, "headlineSmall")

      readonly property color accentColor: {
        if (BatteryService.isLow)
          return Theme.error;
        if (BatteryService.isWarning)
          return Theme.warning;
        return Theme.primary;
      }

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
        return list;
      }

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

      implicitHeight: bodyLayout.implicitHeight + (layoutSpace * 2)

      ColumnLayout {
        id: bodyLayout
        anchors {
          left: parent.left
          right: parent.right
          top: parent.top
          margins: root.layoutSpace
        }
        spacing: root.layoutSpace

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

          Text {
            id: statusBadgeText
            text: BatteryService.statusText
            font.family: UserInterface.textFont
            font.pixelSize: root.labelFontSize
            font.weight: Font.DemiBold
            color: Theme.text
            verticalAlignment: Text.AlignVCenter
            Layout.alignment: Qt.AlignVCenter
          }
        }

        Rectangle {
          Layout.fillWidth: true
          radius: UserInterface.baseRadius
          color: Theme.surface
          implicitHeight: heroColumn.implicitHeight + (root.layoutSpace * 2)

          ColumnLayout {
            id: heroColumn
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
                text: BatteryService.iconName
                font.family: UserInterface.iconFont
                font.pixelSize: root.heroIconSize
                color: root.accentColor
                verticalAlignment: Text.AlignVCenter
              }

              ColumnLayout {
                Layout.fillWidth: true
                spacing: root.gutterSpace

                Text {
                  text: BatteryService.available ? (BatteryService.percentage + "%") : "--"
                  font.family: UserInterface.textFont
                  font.pixelSize: root.heroFontSize
                  font.weight: Font.Bold
                  color: Theme.text
                  lineHeight: 1.0
                }

                Text {
                  visible: BatteryService.timeRemainingText.length > 0
                  text: BatteryService.timeRemainingText
                  font.family: UserInterface.textFont
                  font.pixelSize: root.subLabelFontSize
                  color: Theme.muted
                  elide: Text.ElideRight
                  Layout.fillWidth: true
                }
              }
            }

            Rectangle {
              Layout.fillWidth: true
              Layout.preferredHeight: root.barHeight
              radius: height / 2
              color: Theme.overlay
              clip: true

              Rectangle {
                anchors {
                  left: parent.left
                  top: parent.top
                  bottom: parent.bottom
                }
                width: Math.round(parent.width * (BatteryService.percentage / 100.0))
                radius: height / 2
                color: root.accentColor

                Behavior on width {
                  NumberAnimation {
                    duration: Motion.durationMedium
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Motion.expressiveSpatial
                  }
                }
              }
            }
          }
        }

        Rectangle {
          visible: root.statItems.length > 0
          Layout.fillWidth: true
          radius: UserInterface.baseRadius
          color: Theme.surface
          implicitHeight: statsRow.implicitHeight + (root.layoutSpace * 2)

          RowLayout {
            id: statsRow
            anchors {
              left: parent.left
              right: parent.right
              top: parent.top
              margins: root.layoutSpace
            }
            spacing: root.sectionSpace

            Repeater {
              model: root.statItems

              delegate: RowLayout {
                id: statItem
                required property var modelData
                Layout.fillWidth: true
                spacing: root.sectionSpace

                Text {
                  text: statItem.modelData.icon
                  font.family: UserInterface.iconFont
                  font.pixelSize: UserInterface.size(root.winW, root.winH, "bodyWide")
                  color: root.accentColor
                  verticalAlignment: Text.AlignVCenter
                  Layout.alignment: Qt.AlignVCenter
                }

                ColumnLayout {
                  Layout.fillWidth: true
                  spacing: 0

                  Text {
                    text: statItem.modelData.label
                    font.family: UserInterface.textFont
                    font.pixelSize: root.subLabelFontSize
                    color: Theme.muted
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                  }

                  Text {
                    text: statItem.modelData.value
                    font.family: UserInterface.textFont
                    font.pixelSize: root.labelFontSize
                    font.weight: Font.DemiBold
                    color: Theme.text
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                  }
                }
              }
            }
          }
        }

        ColumnLayout {
          Layout.fillWidth: true
          spacing: root.sectionSpace

          Text {
            text: "Power Profile"
            font.family: UserInterface.textFont
            font.pixelSize: root.subLabelFontSize
            font.weight: Font.DemiBold
            color: Theme.muted
          }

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
                    font.pixelSize: root.subLabelFontSize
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
      }
    }
  }
