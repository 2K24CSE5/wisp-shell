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

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")

  readonly property int previewHeight: UserInterface.size(root.winW, root.winH, "previewHeight")
  readonly property int rowHeight: UserInterface.size(root.winW, root.winH, "displaySmall")

  readonly property int sectionIconSize: UserInterface.size(root.winW, root.winH, "bodyWide")
  readonly property int sectionTitleFontSize: UserInterface.size(root.winW, root.winH, "bodySmall")
  readonly property int rowIconSize: UserInterface.size(root.winW, root.winH, "bodyLarge")
  readonly property int rowTitleFontSize: UserInterface.size(root.winW, root.winH, "bodyCompact")
  readonly property int rowSubtitleFontSize: UserInterface.size(root.winW, root.winH, "labelMedium")
  readonly property int emptyStateFontSize: UserInterface.size(root.winW, root.winH, "bodyCompact")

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
          spacing: root.sectionSpace

          RowLayout {
            id: sectionHeaderRow
            Layout.fillWidth: true
            spacing: root.sectionSpace

            Text {
              text: "wallpaper"
              font.family: UserInterface.iconFont
              font.pixelSize: root.sectionIconSize
              color: Theme.text
            }

            Text {
              Layout.fillWidth: true
              text: "Wallpaper"
              font.family: UserInterface.textFont
              font.pixelSize: root.sectionTitleFontSize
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
              spacing: root.sectionSpace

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
                  font.pixelSize: root.emptyStateFontSize
                  color: Theme.text
                }
              }

              Rectangle {
                id: wallpaperActionRow
                Layout.fillWidth: true
                Layout.preferredHeight: root.rowHeight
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
                    leftMargin: root.sectionSpace
                    rightMargin: root.sectionSpace
                  }
                  spacing: root.sectionSpace

                  Text {
                    text: "wallpaper"
                    font.family: UserInterface.iconFont
                    font.pixelSize: root.rowIconSize
                    color: Theme.text
                  }

                  ColumnLayout {
                    Layout.fillWidth: true
                    spacing: root.gutterSpace

                    Text {
                      Layout.fillWidth: true
                      text: "Wallpaper"
                      elide: Text.ElideRight
                      font.family: UserInterface.textFont
                      font.pixelSize: root.rowTitleFontSize
                      font.weight: Font.DemiBold
                      color: Theme.text
                    }

                    Text {
                      Layout.fillWidth: true
                      text: "Choose a wallpaper"
                      elide: Text.ElideRight
                      font.family: UserInterface.textFont
                      font.pixelSize: root.rowSubtitleFontSize
                      color: Theme.muted
                    }
                  }

                  Text {
                    text: "chevron_right"
                    font.family: UserInterface.iconFont
                    font.pixelSize: root.rowIconSize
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
          spacing: root.sectionSpace

          RowLayout {
            id: styleHeaderRow
            Layout.fillWidth: true
            spacing: root.sectionSpace

            Text {
              text: "style"
              font.family: UserInterface.iconFont
              font.pixelSize: root.sectionIconSize
              color: Theme.text
            }

            Text {
              Layout.fillWidth: true
              text: "Style"
              font.family: UserInterface.textFont
              font.pixelSize: root.sectionTitleFontSize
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
              spacing: root.sectionSpace

              RowLayout {
                id: paletteSourceRow
                Layout.fillWidth: true
                Layout.preferredHeight: root.rowHeight
                spacing: root.sectionSpace

                Text {
                  text: "colors"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.rowIconSize
                  color: Theme.text
                }

                ColumnLayout {
                  Layout.fillWidth: true
                  spacing: root.gutterSpace

                  Text {
                    Layout.fillWidth: true
                    text: "Palette Source"
                    elide: Text.ElideRight
                    font.family: UserInterface.textFont
                    font.pixelSize: root.rowTitleFontSize
                    font.weight: Font.DemiBold
                    color: Theme.text
                  }

                  Text {
                    Layout.fillWidth: true
                    text: "Switch between default and dynamic palette"
                    elide: Text.ElideRight
                    font.family: UserInterface.textFont
                    font.pixelSize: root.rowSubtitleFontSize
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
                Layout.preferredHeight: root.rowHeight
                spacing: root.sectionSpace

                Text {
                  text: "brightness_medium"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.rowIconSize
                  color: Theme.text
                }

                ColumnLayout {
                  Layout.fillWidth: true
                  spacing: root.gutterSpace

                  Text {
                    Layout.fillWidth: true
                    text: "Palette Mode"
                    elide: Text.ElideRight
                    font.family: UserInterface.textFont
                    font.pixelSize: root.rowTitleFontSize
                    font.weight: Font.DemiBold
                    color: Theme.text
                  }

                  Text {
                    Layout.fillWidth: true
                    text: "Switch between dark and light palette"
                    elide: Text.ElideRight
                    font.family: UserInterface.textFont
                    font.pixelSize: root.rowSubtitleFontSize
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
                Layout.preferredHeight: root.rowHeight
                spacing: root.sectionSpace

                Text {
                  text: "rounded_corner"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.rowIconSize
                  color: Theme.text
                }

                ColumnLayout {
                  Layout.fillWidth: true
                  spacing: root.gutterSpace

                  Text {
                    Layout.fillWidth: true
                    text: "Corner Radius"
                    elide: Text.ElideRight
                    font.family: UserInterface.textFont
                    font.pixelSize: root.rowTitleFontSize
                    font.weight: Font.DemiBold
                    color: Theme.text
                  }

                  Text {
                    Layout.fillWidth: true
                    text: "Choose a roundness for the shell"
                    elide: Text.ElideRight
                    font.family: UserInterface.textFont
                    font.pixelSize: root.rowSubtitleFontSize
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
