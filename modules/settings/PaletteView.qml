pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.services
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  signal backClicked

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")

  readonly property int headerActionSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int headerIconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int headerFontSize: UserInterface.size(winW, winH, "bodyMedium")

  readonly property int controlHeight: UserInterface.size(winW, winH, "titleMedium")
  readonly property int hexFontSize: UserInterface.size(winW, winH, "labelLarge")

  readonly property string pageTitle: {
    if (Config.paletteSource === "matugen")
      return "Tonal Scheme";
    if (Config.paletteSource === "custom")
      return "Custom Colors";
    return "Presets & Accents";
  }

  readonly property var accentColors: Palettes.accentsForPreset(Config.palettePreset)

  readonly property var tokenItems: [
    {
      key: "background",
      title: "Background",
      subtitle: "For the main backgrounds",
      icon: "format_color_fill"
    },
    {
      key: "surface",
      title: "Surface",
      subtitle: "For cards and secondary backgrounds",
      icon: "layers"
    },
    {
      key: "overlay",
      title: "Overlay",
      subtitle: "For hover states and elevated surfaces",
      icon: "texture"
    },
    {
      key: "muted",
      title: "Muted",
      subtitle: "For secondary text and hints",
      icon: "opacity"
    },
    {
      key: "subtle",
      title: "Subtle",
      subtitle: "For borders and dividers",
      icon: "border_style"
    },
    {
      key: "text",
      title: "Text",
      subtitle: "For primary text and icons",
      icon: "format_color_text"
    },
    {
      key: "primary",
      title: "Primary",
      subtitle: "For accents and active states",
      icon: "palette"
    },
    {
      key: "warning",
      title: "Warning",
      subtitle: "For warning indicators",
      icon: "warning"
    },
    {
      key: "info",
      title: "Info",
      subtitle: "For informational accents",
      icon: "info"
    },
    {
      key: "error",
      title: "Error",
      subtitle: "For errors and critical states",
      icon: "error"
    }
  ]

  function colorHex(key): string {
    const scheme = Theme.activeScheme;
    if (!scheme || !(key in scheme))
      return "000000";
    return String(scheme[key]).replace("#", "").toLowerCase();
  }

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    RowLayout {
      Layout.fillWidth: true
      spacing: root.sectionSpace

      IconButton {
        Layout.preferredWidth: root.headerActionSize
        Layout.preferredHeight: root.headerActionSize
        winW: root.winW
        winH: root.winH
        icon: "arrow_back"
        buttonSize: root.headerActionSize
        iconSize: root.headerIconSize
        onClicked: root.backClicked()
      }

      Text {
        Layout.fillWidth: true
        text: root.pageTitle
        font.family: UserInterface.textFont
        font.pixelSize: root.headerFontSize
        font.weight: Font.Bold
        color: Theme.text
        verticalAlignment: Text.AlignVCenter
      }

      IconButton {
        visible: Config.paletteSource === "builtin" && Config.paletteAccent.length > 0
        Layout.preferredWidth: root.headerActionSize
        Layout.preferredHeight: root.headerActionSize
        winW: root.winW
        winH: root.winH
        icon: "restart_alt"
        buttonSize: root.headerActionSize
        iconSize: root.headerIconSize
        onClicked: SettingsService.setPaletteAccent("")
      }
    }

    Flickable {
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: pageColumn.implicitHeight
      clip: true

      SmoothScroll {}

      ColumnLayout {
        id: pageColumn
        width: parent.width
        spacing: root.layoutSpace

        SettingsSection {
          visible: Config.paletteSource === "matugen"
          winW: root.winW
          winH: root.winH
          icon: "tonality"
          title: "Matugen Scheme"

          SegmentedControl {
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            fillWidth: true
            segmentColor: Theme.overlay
            hoverColor: Theme.subtle
            options: Palettes.matugenSchemeOptions.slice(0, 5)
            value: Config.paletteScheme
            onSelected: nextValue => SettingsService.setPaletteScheme(nextValue)
          }

          SegmentedControl {
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            fillWidth: true
            segmentColor: Theme.overlay
            hoverColor: Theme.subtle
            options: Palettes.matugenSchemeOptions.slice(5, 10)
            value: Config.paletteScheme
            onSelected: nextValue => SettingsService.setPaletteScheme(nextValue)
          }
        }

        SettingsSection {
          visible: Config.paletteSource === "matugen" && (MatugenService.sourceColors ? MatugenService.sourceColors.length : 0) > 0
          winW: root.winW
          winH: root.winH
          icon: "colorize"
          title: "Source Colors"

          SwatchPicker {
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            colors: MatugenService.sourceColors
            selectedIndex: Config.paletteSourceColorIndex
            onSelected: (colorHex, index) => SettingsService.setPaletteSourceColorIndex(index)
          }
        }

        SettingsSection {
          visible: Config.paletteSource === "builtin"
          winW: root.winW
          winH: root.winH
          icon: "palette"
          title: "Presets"

          SegmentedControl {
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            fillWidth: true
            segmentColor: Theme.overlay
            hoverColor: Theme.subtle
            options: Palettes.presetOptions.slice(0, 4)
            value: Config.palettePreset
            onSelected: nextValue => SettingsService.setPalettePreset(nextValue)
          }

          SegmentedControl {
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            fillWidth: true
            segmentColor: Theme.overlay
            hoverColor: Theme.subtle
            options: Palettes.presetOptions.slice(4, 8)
            value: Config.palettePreset
            onSelected: nextValue => SettingsService.setPalettePreset(nextValue)
          }
        }

        SettingsSection {
          visible: Config.paletteSource === "builtin"
          winW: root.winW
          winH: root.winH
          icon: "colorize"
          title: "Accents"

          SwatchPicker {
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            colors: root.accentColors
            selectedColor: "#" + root.colorHex("primary")
            onSelected: colorHex => SettingsService.setPaletteAccent(colorHex)
          }
        }

        SettingsSection {
          visible: Config.paletteSource === "custom"
          winW: root.winW
          winH: root.winH
          icon: "tune"
          title: "Custom Scheme"

          Repeater {
            model: root.tokenItems

            SettingsRow {
              id: tokenRow
              required property var modelData

              readonly property string tokenHex: root.colorHex(modelData.key)

              winW: root.winW
              winH: root.winH
              icon: modelData.icon
              title: modelData.title
              subtitle: modelData.subtitle

              Rectangle {
                Layout.preferredWidth: Math.round(root.controlHeight * 1.15)
                Layout.preferredHeight: root.controlHeight
                radius: UserInterface.baseRadius
                color: Theme.activeScheme[tokenRow.modelData.key] || "#000000"
                border.width: 1
                border.color: Theme.subtle
              }

              Rectangle {
                Layout.preferredWidth: root.controlHeight * 3.1
                Layout.preferredHeight: root.controlHeight
                radius: UserInterface.baseRadius
                color: Theme.overlay
                border.width: hexInput.activeFocus ? 1 : 0
                border.color: Theme.primary

                RowLayout {
                  anchors {
                    fill: parent
                    leftMargin: root.sectionSpace
                    rightMargin: root.sectionSpace
                  }
                  spacing: root.gutterSpace

                  Text {
                    text: "#"
                    font.family: UserInterface.textFont
                    font.pixelSize: root.hexFontSize
                    font.weight: Font.Medium
                    color: Theme.muted
                    verticalAlignment: Text.AlignVCenter
                  }

                  TextInput {
                    id: hexInput
                    Layout.fillWidth: true
                    verticalAlignment: TextInput.AlignVCenter
                    font.family: UserInterface.textFont
                    font.pixelSize: root.hexFontSize
                    font.weight: Font.Medium
                    color: Theme.text
                    selectionColor: Theme.primary
                    selectedTextColor: Theme.background
                    selectByMouse: true
                    maximumLength: 6
                    clip: true
                    validator: RegularExpressionValidator {
                      regularExpression: /^[0-9a-fA-F]{0,6}$/
                    }

                    onTextEdited: {
                      if (text.length === 6)
                        SettingsService.setCustomColor(tokenRow.modelData.key, "#" + text.toLowerCase());
                    }

                    onEditingFinished: {
                      if (text.length === 6)
                        SettingsService.setCustomColor(tokenRow.modelData.key, "#" + text.toLowerCase());
                    }

                    Binding {
                      target: hexInput
                      property: "text"
                      value: tokenRow.tokenHex
                      when: !hexInput.activeFocus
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
}
