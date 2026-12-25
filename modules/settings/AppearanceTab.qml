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

  readonly property int rowIconSize: UserInterface.size(root.winW, root.winH, "bodyLarge")
  readonly property int rowTitleFontSize: UserInterface.size(root.winW, root.winH, "bodyCompact")
  readonly property int rowSubtitleFontSize: UserInterface.size(root.winW, root.winH, "labelMedium")
  readonly property int emptyStateFontSize: UserInterface.size(root.winW, root.winH, "bodyCompact")

  readonly property var sourceOptions: [
    {
      value: "matugen",
      label: "Dynamic"
    },
    {
      value: "builtin",
      label: "Preset"
    },
    {
      value: "custom",
      label: "Custom"
    }
  ]

  readonly property string paletteRowIcon: {
    if (Config.paletteSource === "matugen")
      return "tonality";
    if (Config.paletteSource === "custom")
      return "tune";
    return "palette";
  }

  readonly property string paletteRowTitle: {
    if (Config.paletteSource === "matugen")
      return "Tonal Scheme";
    if (Config.paletteSource === "custom")
      return "Custom Colors";
    return "Presets & Accents";
  }

  readonly property string activePaletteSummary: {
    if (Config.paletteSource === "matugen") {
      for (let i = 0; i < Palettes.matugenSchemeOptions.length; i++) {
        if (Palettes.matugenSchemeOptions[i].value === Config.paletteScheme)
          return Palettes.matugenSchemeOptions[i].label;
      }
      return "Tonal Spot";
    }
    if (Config.paletteSource === "custom")
      return "Edit theme color tokens";
    const presetId = Config.palettePreset;
    for (let i = 0; i < Palettes.presetOptions.length; i++) {
      if (Palettes.presetOptions[i].value === presetId)
        return Palettes.presetOptions[i].label + (Config.paletteAccent ? " · Custom accent" : "");
    }
    return "Choose a built-in preset";
  }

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

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "wallpaper"
          title: "Wallpaper"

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
              readonly property bool hasSource: Config.wallpaper.trim().length > 0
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

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "style"
          title: "Style"

          SettingsRow {
            id: paletteSourceRow
            winW: root.winW
            winH: root.winH
            icon: "colors"
            title: "Palette Source"
            subtitle: "Choose where colors come from"

            SegmentedControl {
              winW: root.winW
              winH: root.winH
              segmentColor: Theme.overlay
              hoverColor: Theme.subtle
              options: root.sourceOptions
              value: Config.paletteSource
              onSelected: nextValue => SettingsService.setPaletteSource(nextValue)
            }
          }

          Item {
            id: paletteDetailRow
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
              scale: paletteDetailMouse.pressed ? 0.99 : 1.0

              Behavior on scale {
                NumberAnimation {
                  duration: Motion.durationMicro
                  easing.type: Easing.OutCubic
                }
              }

              HoverPlate {
                surfaceColor: Theme.overlay
                hovered: paletteDetailMouse.containsMouse
                pressed: paletteDetailMouse.pressed
                pressedScale: 1.0
              }

              SettingsRow {
                id: paletteDetailContent
                anchors {
                  top: parent.top
                  bottom: parent.bottom
                  left: parent.left
                  right: parent.right
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: root.paletteRowIcon
                title: root.paletteRowTitle
                subtitle: root.activePaletteSummary

                transform: Translate {
                  id: paletteDetailShift
                  x: 0
                }

                Text {
                  text: "chevron_right"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.rowIconSize
                  color: Theme.text
                }
              }

              Connections {
                target: Config
                function onPaletteSourceChanged() {
                  paletteDetailSwapAnim.restart();
                }
              }

              ParallelAnimation {
                id: paletteDetailSwapAnim

                NumberAnimation {
                  target: paletteDetailContent
                  property: "opacity"
                  from: 0.0
                  to: 1.0
                  duration: Motion.durationShort
                  easing.type: Easing.OutCubic
                }

                NumberAnimation {
                  target: paletteDetailShift
                  property: "x"
                  from: Math.max(4, Math.round(root.sectionSpace * 0.6))
                  to: 0
                  duration: Motion.durationShort
                  easing.type: Easing.OutCubic
                }
              }

              Ripple {
                id: paletteDetailRipple
                cornerRadius: parent.radius
                rippleColor: Theme.primary
              }

              MouseArea {
                id: paletteDetailMouse
                anchors.fill: parent
                enabled: !viewStack.showingSubView
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onPressed: mouse => paletteDetailRipple.trigger(mouse.x, mouse.y)
                onClicked: viewStack.push(Qt.resolvedUrl("PaletteView.qml"))
              }
            }
          }

          SettingsRow {
            id: darkModeRow
            winW: root.winW
            winH: root.winH
            icon: "brightness_medium"
            title: "Palette Mode"
            subtitle: "Switch between dark and light palette"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Light"
              rightText: "Dark"
              checked: Config.paletteMode === "dark"
              onToggled: SettingsService.togglePaletteMode()
            }
          }

          SettingsRow {
            id: cornerRadiusRow
            winW: root.winW
            winH: root.winH
            icon: "rounded_corner"
            title: "Corner Radius"
            subtitle: "Choose a roundness for the shell"

            NumberStepper {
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
