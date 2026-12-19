import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.configs
import qs.services
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  readonly property int layoutSpace: UserInterface.layoutSpacing(root.winW, root.winH)
  readonly property int sectionGap: UserInterface.sectionGap(root.winW, root.winH)
  readonly property int gutter: UserInterface.gutterSize(root.winW, root.winH)
  readonly property int previewHeight: UserInterface.wallpaperPreviewHeight(root.winW, root.winH)
  readonly property int rowH: UserInterface.controlSize(root.winW, root.winH, "bar")
  readonly property int featuredIcon: UserInterface.iconSize(root.winW, root.winH, "featured")
  readonly property int mediumIcon: UserInterface.iconSize(root.winW, root.winH, "medium")
  readonly property int subhead: UserInterface.fontSize(root.winW, root.winH, "subhead")
  readonly property int subtitle: UserInterface.fontSize(root.winW, root.winH, "subtitle")
  readonly property int badge: UserInterface.fontSize(root.winW, root.winH, "badge")

  ColumnLayout {
    id: layout
    anchors.fill: parent
    spacing: root.layoutSpace

    Item {
      id: appearanceBody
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

        ColumnLayout {
          id: wallpaperSection
          Layout.fillWidth: true
          spacing: root.sectionGap

          RowLayout {
            id: sectionHeaderRow
            Layout.fillWidth: true
            spacing: root.sectionGap

            Text {
              text: "wallpaper"
              font.family: UserInterface.iconFont
              font.pixelSize: root.featuredIcon
              color: Theme.text
            }

            Text {
              Layout.fillWidth: true
              text: "Wallpaper"
              font.family: UserInterface.textFont
              font.pixelSize: root.subhead
              font.weight: Font.DemiBold
              color: Theme.text
            }
          }

          Rectangle {
            id: wallpaperCard
            Layout.fillWidth: true
            radius: UserInterface.baseRadius
            color: Theme.surface
            implicitHeight: wallpaperCardLayout.implicitHeight + root.layoutSpace * 2

            ColumnLayout {
              id: wallpaperCardLayout
              anchors {
                fill: parent
                margins: root.layoutSpace
              }
              spacing: root.sectionGap

              ClippingRectangle {
                id: previewBox
                Layout.fillWidth: true
                Layout.preferredHeight: root.previewHeight
                radius: UserInterface.baseRadius
                color: Theme.overlay

                Image {
                  id: wallpaperPreview
                  anchors.fill: parent
                  source: Config.wallpaper
                  fillMode: Image.PreserveAspectCrop
                  asynchronous: true
                  cache: true
                  visible: status === Image.Ready
                }

                Text {
                  anchors.centerIn: parent
                  readonly property bool hasSource: typeof Config.wallpaper === "string" && Config.wallpaper.trim().length > 0
                  visible: !hasSource || wallpaperPreview.status === Image.Error
                  text: wallpaperPreview.status === Image.Error ? "Unable to load image" : "No wallpaper preview"
                  font.family: UserInterface.textFont
                  font.pixelSize: root.subtitle
                  color: Theme.text
                }
              }

              Rectangle {
                id: wallpaperActionRow
                Layout.fillWidth: true
                Layout.preferredHeight: root.rowH
                radius: UserInterface.baseRadius
                color: "transparent"
                scale: actionRowMouse.pressed ? 0.99 : 1.0

                Behavior on scale {
                  NumberAnimation {
                    duration: Motion.durationMicro
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Motion.expressiveSpatial
                  }
                }

                HoverPlate {
                  id: actionRowHover
                  surfaceColor: Theme.overlay
                  hovered: actionRowMouse.containsMouse
                  pressed: actionRowMouse.pressed
                  pressedScale: 1.0
                }

                RowLayout {
                  anchors {
                    fill: parent
                    leftMargin: root.sectionGap
                    rightMargin: root.sectionGap
                  }
                  spacing: root.sectionGap

                  Text {
                    text: "wallpaper"
                    font.family: UserInterface.iconFont
                    font.pixelSize: root.mediumIcon
                    color: Theme.text
                  }

                  ColumnLayout {
                    Layout.fillWidth: true
                    spacing: root.gutter

                    Text {
                      Layout.fillWidth: true
                      text: "Wallpaper"
                      elide: Text.ElideRight
                      font.family: UserInterface.textFont
                      font.pixelSize: root.subtitle
                      font.weight: Font.DemiBold
                      color: Theme.text
                    }

                    Text {
                      Layout.fillWidth: true
                      text: "Choose a wallpaper"
                      elide: Text.ElideRight
                      font.family: UserInterface.textFont
                      font.pixelSize: root.badge
                      color: Theme.muted
                    }
                  }

                  Text {
                    text: "chevron_right"
                    font.family: UserInterface.iconFont
                    font.pixelSize: root.mediumIcon
                    color: Theme.text
                  }
                }

                Ripple {
                  id: actionRowRipple
                  cornerRadius: parent.radius
                  rippleColor: Theme.primary
                }

                MouseArea {
                  id: actionRowMouse
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onPressed: mouse => actionRowRipple.trigger(mouse.x, mouse.y)
                }
              }
            }
          }
        }

        ColumnLayout {
          id: styleSection
          Layout.fillWidth: true
          spacing: root.sectionGap

          RowLayout {
            id: styleHeaderRow
            Layout.fillWidth: true
            spacing: root.sectionGap

            Text {
              text: "style"
              font.family: UserInterface.iconFont
              font.pixelSize: root.featuredIcon
              color: Theme.text
            }

            Text {
              Layout.fillWidth: true
              text: "Style"
              font.family: UserInterface.textFont
              font.pixelSize: root.subhead
              font.weight: Font.DemiBold
              color: Theme.text
            }
          }

          Rectangle {
            id: styleCard
            Layout.fillWidth: true
            radius: UserInterface.baseRadius
            color: Theme.surface
            implicitHeight: styleCardLayout.implicitHeight + root.layoutSpace * 2

            ColumnLayout {
              id: styleCardLayout
              anchors {
                fill: parent
                margins: root.layoutSpace
              }
              spacing: root.sectionGap

              RowLayout {
                id: paletteSourceRow
                Layout.fillWidth: true
                Layout.preferredHeight: root.rowH
                spacing: root.sectionGap

                Text {
                  text: "colors"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.mediumIcon
                  color: Theme.text
                }

                ColumnLayout {
                  Layout.fillWidth: true
                  spacing: root.gutter

                  Text {
                    Layout.fillWidth: true
                    text: "Palette Source"
                    elide: Text.ElideRight
                    font.family: UserInterface.textFont
                    font.pixelSize: root.subtitle
                    font.weight: Font.DemiBold
                    color: Theme.text
                  }

                  Text {
                    Layout.fillWidth: true
                    text: "Switch between default and dynamic palette"
                    elide: Text.ElideRight
                    font.family: UserInterface.textFont
                    font.pixelSize: root.badge
                    color: Theme.muted
                  }
                }

                Toggle {
                  winW: root.winW
                  winH: root.winH
                  leftText: "Default"
                  rightText: "Dynamic"
                  checked: Config.paletteSource === "dynamic"
                  onToggled: SettingsService.togglePaletteSource()
                }
              }

              RowLayout {
                id: darkModeRow
                Layout.fillWidth: true
                Layout.preferredHeight: root.rowH
                spacing: root.sectionGap

                Text {
                  text: "brightness_medium"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.mediumIcon
                  color: Theme.text
                }

                ColumnLayout {
                  Layout.fillWidth: true
                  spacing: root.gutter

                  Text {
                    Layout.fillWidth: true
                    text: "Palette Mode"
                    elide: Text.ElideRight
                    font.family: UserInterface.textFont
                    font.pixelSize: root.subtitle
                    font.weight: Font.DemiBold
                    color: Theme.text
                  }

                  Text {
                    Layout.fillWidth: true
                    text: "Switch between dark and light palette"
                    elide: Text.ElideRight
                    font.family: UserInterface.textFont
                    font.pixelSize: root.badge
                    color: Theme.muted
                  }
                }

                Toggle {
                  winW: root.winW
                  winH: root.winH
                  leftText: "Light"
                  rightText: "Dark"
                  checked: Config.paletteMode === "dark"
                  onToggled: SettingsService.togglePaletteMode()
                }
              }

              RowLayout {
                id: cornerRadiusRow
                Layout.fillWidth: true
                Layout.preferredHeight: root.rowH
                spacing: root.sectionGap

                Text {
                  text: "rounded_corner"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.mediumIcon
                  color: Theme.text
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
                    color: Theme.text
                  }

                  Text {
                    Layout.fillWidth: true
                    text: "Choose a roundness for the shell"
                    elide: Text.ElideRight
                    font.family: UserInterface.textFont
                    font.pixelSize: root.badge
                    color: Theme.muted
                  }
                }

                Stepper {
                  winW: root.winW
                  winH: root.winH
                  value: Config.baseRadius
                  minValue: 0
                  maxValue: 28
                  onChanged: nextValue => SettingsService.setBaseRadius(nextValue)
                }
              }
            }
          }
        }
      }
    }
  }
}
