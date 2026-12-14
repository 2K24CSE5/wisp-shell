import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.services

Item {
  id: root

  property real winW: 0
  property real winH: 0

  readonly property int layoutSpace: UserInterface.layoutSpacing(root.winW, root.winH)
  readonly property int sectionGap: UserInterface.sectionGap(root.winW, root.winH)
  readonly property int gutter: UserInterface.gutterSize(root.winW, root.winH)
  readonly property int rowH: UserInterface.controlSize(root.winW, root.winH, "bar")
  readonly property int actionH: UserInterface.controlSize(root.winW, root.winH, "action")
  readonly property int pillH: UserInterface.controlSize(root.winW, root.winH, "pill")
  readonly property int featuredIcon: UserInterface.iconSize(root.winW, root.winH, "featured")
  readonly property int mediumIcon: UserInterface.iconSize(root.winW, root.winH, "medium")
  readonly property int actionIcon: UserInterface.iconSize(root.winW, root.winH, "action")
  readonly property int subhead: UserInterface.fontSize(root.winW, root.winH, "subhead")
  readonly property int subtitle: UserInterface.fontSize(root.winW, root.winH, "subtitle")
  readonly property int badge: UserInterface.fontSize(root.winW, root.winH, "badge")

  ColumnLayout {
    id: layout
    anchors.fill: parent
    spacing: root.layoutSpace

    Item {
      id: niriBody
      Layout.fillWidth: true
      Layout.fillHeight: true

      ColumnLayout {
        id: layoutSection
        anchors {
          top: parent.top
          left: parent.left
          right: parent.right
        }
        spacing: root.sectionGap

        RowLayout {
          id: sectionHeaderRow
          Layout.fillWidth: true
          spacing: root.sectionGap

          Text {
            text: "space_dashboard"
            font.family: UserInterface.iconFont
            font.pixelSize: root.featuredIcon
            color: Color.text
          }

          Text {
            Layout.fillWidth: true
            text: "Layout"
            font.family: UserInterface.textFont
            font.pixelSize: root.subhead
            font.weight: Font.DemiBold
            color: Color.text
          }
        }

        Rectangle {
          id: layoutCard
          Layout.fillWidth: true
          radius: UserInterface.baseRadius
          color: Color.surface
          implicitHeight: layoutCardLayout.implicitHeight + root.layoutSpace * 2

          ColumnLayout {
            id: layoutCardLayout
            anchors {
              fill: parent
              margins: root.layoutSpace
            }
            spacing: root.sectionGap

            RowLayout {
              id: openMaximizedRow
              Layout.fillWidth: true
              Layout.preferredHeight: root.rowH
              spacing: root.sectionGap

              Text {
                text: "open_in_full"
                font.family: UserInterface.iconFont
                font.pixelSize: root.mediumIcon
                color: Color.text
              }

              ColumnLayout {
                Layout.fillWidth: true
                spacing: root.gutter

                Text {
                  Layout.fillWidth: true
                  text: "Window Maximized"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.subtitle
                  font.weight: Font.DemiBold
                  color: Color.text
                }

                Text {
                  Layout.fillWidth: true
                  text: "Open new windows maximized by default"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.badge
                  color: Color.muted
                }
              }

              Rectangle {
                id: openMaximizedSwitch
                readonly property bool checked: Boolean(Config.openWindowMaximized)
                readonly property real thumbSize: Math.max(14, root.pillH - 6)
                Layout.preferredWidth: Math.max(root.actionH * 1.6, thumbSize * 2 + 8)
                Layout.preferredHeight: root.pillH
                radius: height / 2
                color: checked ? Color.primary : Color.overlay

                Behavior on color {
                  ColorAnimation {
                    duration: Motion.durationShort
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Motion.expressiveEffects
                  }
                }

                Rectangle {
                  id: openMaximizedThumb
                  width: openMaximizedSwitch.thumbSize
                  height: openMaximizedSwitch.thumbSize
                  radius: width / 2
                  anchors.verticalCenter: parent.verticalCenter
                  x: openMaximizedSwitch.checked ? (parent.width - width - 3) : 3
                  color: openMaximizedSwitch.checked ? Color.background : Color.text

                  Behavior on x {
                    NumberAnimation {
                      duration: Motion.durationShort
                      easing.type: Easing.Bezier
                      easing.bezierCurve: Motion.expressiveSpatial
                    }
                  }

                  Behavior on color {
                    ColorAnimation {
                      duration: Motion.durationShort
                      easing.type: Easing.Bezier
                      easing.bezierCurve: Motion.expressiveEffects
                    }
                  }
                }

                MouseArea {
                  id: openMaximizedMouse
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onClicked: SettingsService.toggleOpenWindowMaximized()
                }
              }
            }

            RowLayout {
              id: gapsRow
              Layout.fillWidth: true
              Layout.preferredHeight: root.rowH
              spacing: root.sectionGap

              Text {
                text: "horizontal_distribute"
                font.family: UserInterface.iconFont
                font.pixelSize: root.mediumIcon
                color: Color.text
              }

              ColumnLayout {
                Layout.fillWidth: true
                spacing: root.gutter

                Text {
                  Layout.fillWidth: true
                  text: "Gaps"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.subtitle
                  font.weight: Font.DemiBold
                  color: Color.text
                }

                Text {
                  Layout.fillWidth: true
                  text: "Adjust the spacing around windows"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.badge
                  color: Color.muted
                }
              }

              Rectangle {
                id: gapMinusBtn
                Layout.preferredWidth: root.actionH
                Layout.preferredHeight: root.actionH
                radius: UserInterface.baseRadius
                color: gapMinusMouse.containsMouse ? Color.overlay : "transparent"

                Text {
                  anchors.centerIn: parent
                  text: "remove"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.actionIcon
                  color: Color.text
                }

                MouseArea {
                  id: gapMinusMouse
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onClicked: SettingsService.setLayoutGap(Config.layoutGap - 1)
                }
              }

              Rectangle {
                id: gapValueBox
                Layout.preferredWidth: Math.max(root.actionH * 1.4, gapValueText.implicitWidth + root.sectionGap * 2)
                Layout.preferredHeight: root.actionH
                radius: UserInterface.baseRadius
                color: Color.overlay

                Text {
                  id: gapValueText
                  anchors.centerIn: parent
                  text: String(Config.layoutGap)
                  font.family: UserInterface.textFont
                  font.pixelSize: root.subtitle
                  font.weight: Font.Medium
                  color: Color.text
                }
              }

              Rectangle {
                id: gapPlusBtn
                Layout.preferredWidth: root.actionH
                Layout.preferredHeight: root.actionH
                radius: UserInterface.baseRadius
                color: gapPlusMouse.containsMouse ? Color.overlay : "transparent"

                Text {
                  anchors.centerIn: parent
                  text: "add"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.actionIcon
                  color: Color.text
                }

                MouseArea {
                  id: gapPlusMouse
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onClicked: SettingsService.setLayoutGap(Config.layoutGap + 1)
                }
              }
            }

            RowLayout {
              id: radiusRow
              Layout.fillWidth: true
              Layout.preferredHeight: root.rowH
              spacing: root.sectionGap

              Text {
                text: "rounded_corner"
                font.family: UserInterface.iconFont
                font.pixelSize: root.mediumIcon
                color: Color.text
              }

              ColumnLayout {
                Layout.fillWidth: true
                spacing: root.gutter

                Text {
                  Layout.fillWidth: true
                  text: "Corner Radius"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.subtitle
                  font.weight: Font.DemiBold
                  color: Color.text
                }

                Text {
                  Layout.fillWidth: true
                  text: "Adjust the corner radius of windows"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.badge
                  color: Color.muted
                }
              }

              Rectangle {
                id: radiusMinusBtn
                Layout.preferredWidth: root.actionH
                Layout.preferredHeight: root.actionH
                radius: UserInterface.baseRadius
                color: radiusMinusMouse.containsMouse ? Color.overlay : "transparent"

                Text {
                  anchors.centerIn: parent
                  text: "remove"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.actionIcon
                  color: Color.text
                }

                MouseArea {
                  id: radiusMinusMouse
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onClicked: SettingsService.setWindowRadius(Config.windowRadius - 1)
                }
              }

              Rectangle {
                id: radiusValueBox
                Layout.preferredWidth: Math.max(root.actionH * 1.4, radiusValueText.implicitWidth + root.sectionGap * 2)
                Layout.preferredHeight: root.actionH
                radius: UserInterface.baseRadius
                color: Color.overlay

                Text {
                  id: radiusValueText
                  anchors.centerIn: parent
                  text: String(Config.windowRadius)
                  font.family: UserInterface.textFont
                  font.pixelSize: root.subtitle
                  font.weight: Font.Medium
                  color: Color.text
                }
              }

              Rectangle {
                id: radiusPlusBtn
                Layout.preferredWidth: root.actionH
                Layout.preferredHeight: root.actionH
                radius: UserInterface.baseRadius
                color: radiusPlusMouse.containsMouse ? Color.overlay : "transparent"

                Text {
                  anchors.centerIn: parent
                  text: "add"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.actionIcon
                  color: Color.text
                }

                MouseArea {
                  id: radiusPlusMouse
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onClicked: SettingsService.setWindowRadius(Config.windowRadius + 1)
                }
              }
            }
          }
        }
      }
    }
  }
}
