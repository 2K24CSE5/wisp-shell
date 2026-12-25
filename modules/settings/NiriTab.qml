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
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int rowIconSize: UserInterface.size(winW, winH, "bodyLarge")

  SettingsViewStack {
    id: viewStack
    anchors.fill: parent
    winW: root.winW
    winH: root.winH

    ColumnLayout {
      id: layout
      anchors.fill: parent
      spacing: root.layoutSpace

      Item {
        id: niriBody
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
            icon: "space_dashboard"
            title: "Layout"

            SettingsRow {
              id: openMaximizedRow
              winW: root.winW
              winH: root.winH
              icon: "open_in_full"
              title: "Window Maximized"
              subtitle: "Open new windows maximized by default"

              Toggle {
                winW: root.winW
                winH: root.winH
                checked: Boolean(Config.openWindowMaximized)
                onToggled: SettingsService.toggleOpenWindowMaximized()
              }
            }

            SettingsRow {
              id: gapsRow
              winW: root.winW
              winH: root.winH
              icon: "horizontal_distribute"
              title: "Gaps"
              subtitle: "Adjust the spacing around windows"

              NumberStepper {
                winW: root.winW
                winH: root.winH
                value: Config.layoutGap
                minValue: 0
                maxValue: 48
                onChanged: nextValue => SettingsService.setLayoutGap(nextValue)
              }
            }

            SettingsRow {
              id: radiusRow
              winW: root.winW
              winH: root.winH
              icon: "rounded_corner"
              title: "Corner Radius"
              subtitle: "Adjust the corner radius of windows"

              NumberStepper {
                winW: root.winW
                winH: root.winH
                value: Config.windowRadius
                minValue: 0
                maxValue: 28
                onChanged: nextValue => SettingsService.setWindowRadius(nextValue)
              }
            }

            SettingsRow {
              id: focusRingRow
              winW: root.winW
              winH: root.winH
              icon: "select_window"
              title: "Focus Ring"
              subtitle: "Highlight the active window"

              Toggle {
                winW: root.winW
                winH: root.winH
                leftText: "Off"
                rightText: "On"
                checked: Boolean(Config.focusRingEnabled)
                onToggled: SettingsService.toggleFocusRing()
              }
            }

            SettingsRow {
              id: focusRingWidthRow
              visible: Boolean(Config.focusRingEnabled)
              winW: root.winW
              winH: root.winH
              icon: "line_weight"
              title: "Focus Ring Width"
              subtitle: "Adjust the thickness of the focus ring"

              NumberStepper {
                winW: root.winW
                winH: root.winH
                value: Config.focusRingWidth
                minValue: 1
                maxValue: 10
                onChanged: nextValue => SettingsService.setFocusRingWidth(nextValue)
              }
            }
          }

          SettingsSection {
            winW: root.winW
            winH: root.winH
            icon: "more_horiz"
            title: "Misc"

            Item {
              Layout.fillWidth: true
              Layout.preferredHeight: root.rowHeight

              Rectangle {
                anchors {
                  fill: parent
                  leftMargin: -root.sectionSpace
                  rightMargin: -root.sectionSpace
                }
                radius: UserInterface.baseRadius
                color: "transparent"
                scale: keybindsMouse.pressed ? 0.99 : 1.0

                Behavior on scale {
                  NumberAnimation {
                    duration: Motion.durationMicro
                    easing.type: Easing.OutCubic
                  }
                }

                HoverPlate {
                  surfaceColor: Theme.overlay
                  hovered: keybindsMouse.containsMouse
                  pressed: keybindsMouse.pressed
                  pressedScale: 1.0
                }

                SettingsRow {
                  anchors {
                    fill: parent
                    leftMargin: root.sectionSpace
                    rightMargin: root.sectionSpace
                  }
                  winW: root.winW
                  winH: root.winH
                  icon: "keyboard"
                  title: "Configure Keybinds"
                  subtitle: "Customize keyboard shortcuts"

                  Text {
                    text: "chevron_right"
                    font.family: UserInterface.iconFont
                    font.pixelSize: root.rowIconSize
                    color: Theme.text
                  }
                }

                Ripple {
                  id: keybindsRipple
                  cornerRadius: parent.radius
                  rippleColor: Theme.primary
                }

                MouseArea {
                  id: keybindsMouse
                  anchors.fill: parent
                  enabled: !viewStack.showingSubView
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onPressed: mouse => keybindsRipple.trigger(mouse.x, mouse.y)
                  onClicked: viewStack.push(Qt.resolvedUrl("KeybindsView.qml"))
                }
              }
            }
          }
        }
      }
    }
  }
}
