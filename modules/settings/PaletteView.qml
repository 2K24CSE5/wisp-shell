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
  readonly property int resetIconSize: UserInterface.size(winW, winH, "bodySmall")
  readonly property int hexFontSize: UserInterface.size(winW, winH, "labelLarge")

  property string expandedToken: ""

  readonly property string activeMode: Config.paletteMode === "light" ? "light" : "dark"

  readonly property string pageTitle: {
    if (Config.paletteSource === "matugen")
      return "Tonal Scheme";
    if (Config.paletteSource === "custom")
      return "Custom Colors";
    return "Presets & Accents";
  }

  readonly property var accentColors: Palettes.accentsForPreset(Config.palettePreset)

  readonly property var tokenGroups: [
    {
      title: "Surfaces",
      icon: "layers",
      tokens: [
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
          key: "subtle",
          title: "Subtle",
          subtitle: "For borders and dividers",
          icon: "border_style"
        }
      ]
    },
    {
      title: "Text",
      icon: "format_color_text",
      tokens: [
        {
          key: "text",
          title: "Text",
          subtitle: "For primary text and icons",
          icon: "format_color_text"
        },
        {
          key: "muted",
          title: "Muted",
          subtitle: "For secondary text and hints",
          icon: "opacity"
        }
      ]
    },
    {
      title: "Accents",
      icon: "palette",
      tokens: [
        {
          key: "primary",
          title: "Primary",
          subtitle: "For accents and active states",
          icon: "palette"
        },
        {
          key: "info",
          title: "Info",
          subtitle: "For informational accents",
          icon: "info"
        },
        {
          key: "warning",
          title: "Warning",
          subtitle: "For warning indicators",
          icon: "warning"
        },
        {
          key: "error",
          title: "Error",
          subtitle: "For errors and critical states",
          icon: "error"
        }
      ]
    }
  ]

  function colorHex(key): string {
    const scheme = Theme.activeScheme;
    if (!scheme || !(key in scheme))
      return "000000";
    return String(scheme[key]).replace("#", "").toLowerCase();
  }

  function hasCustomOverride(key): bool {
    const overrides = (Config.paletteCustom && typeof Config.paletteCustom === "object") ? Config.paletteCustom[root.activeMode] : null;
    if (!overrides || !(key in overrides))
      return false;
    const baseHex = String(Palettes.defaultPalette[root.activeMode][key]).toLowerCase();
    return String(overrides[key]).toLowerCase() !== baseHex;
  }

  function hasAnyCustomOverride(): bool {
    const overrides = (Config.paletteCustom && typeof Config.paletteCustom === "object") ? Config.paletteCustom[root.activeMode] : null;
    if (!overrides)
      return false;
    return Object.keys(overrides).length > 0;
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

      IconButton {
        visible: Config.paletteSource === "custom" && root.hasAnyCustomOverride()
        Layout.preferredWidth: root.headerActionSize
        Layout.preferredHeight: root.headerActionSize
        winW: root.winW
        winH: root.winH
        icon: "restart_alt"
        buttonSize: root.headerActionSize
        iconSize: root.headerIconSize
        onClicked: {
          root.expandedToken = "";
          SettingsService.resetCustomPalette();
        }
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
          icon: "content_copy"
          title: "Quick Start"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "brightness_medium"
            title: "Editing Mode"
            subtitle: "Switch between dark and light custom colors"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Light"
              rightText: "Dark"
              checked: Config.paletteMode === "dark"
              onToggled: SettingsService.togglePaletteMode()
            }
          }

          SegmentedControl {
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            fillWidth: true
            segmentColor: Theme.overlay
            hoverColor: Theme.subtle
            options: Palettes.presetOptions.slice(0, 4)
            value: ""
            onSelected: nextValue => SettingsService.copyPresetToCustom(nextValue)
          }

          SegmentedControl {
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            fillWidth: true
            segmentColor: Theme.overlay
            hoverColor: Theme.subtle
            options: Palettes.presetOptions.slice(4, 8)
            value: ""
            onSelected: nextValue => SettingsService.copyPresetToCustom(nextValue)
          }
        }

        Repeater {
          model: Config.paletteSource === "custom" ? root.tokenGroups : []

          SettingsSection {
            id: tokenGroupSection
            required property var modelData

            winW: root.winW
            winH: root.winH
            icon: modelData.icon
            title: modelData.title

            Repeater {
              model: tokenGroupSection.modelData.tokens

              ColumnLayout {
                id: tokenEntry
                required property var modelData

                readonly property string tokenKey: modelData.key
                readonly property string tokenHex: root.colorHex(tokenKey)
                readonly property bool isModified: root.hasCustomOverride(tokenKey)
                readonly property bool isPickerOpen: root.expandedToken === tokenKey

                Layout.fillWidth: true
                spacing: root.sectionSpace

                SettingsRow {
                  winW: root.winW
                  winH: root.winH
                  icon: tokenEntry.modelData.icon
                  title: tokenEntry.modelData.title
                  subtitle: tokenEntry.modelData.subtitle

                  IconButton {
                    visible: tokenEntry.isModified
                    Layout.preferredWidth: root.controlHeight
                    Layout.preferredHeight: root.controlHeight
                    winW: root.winW
                    winH: root.winH
                    icon: "restart_alt"
                    buttonSize: root.controlHeight
                    iconSize: root.resetIconSize
                    backgroundColor: Theme.overlay
                    hoverColor: Theme.subtle
                    iconColor: Theme.muted
                    hoverIconColor: Theme.text
                    onClicked: SettingsService.resetCustomColor(tokenEntry.tokenKey)
                  }

                  RowLayout {
                    spacing: Math.max(2, root.gutterSpace)

                    Rectangle {
                      Layout.preferredWidth: Math.round(root.controlHeight * 1.15)
                      Layout.preferredHeight: root.controlHeight
                      topLeftRadius: UserInterface.baseRadius
                      bottomLeftRadius: UserInterface.baseRadius
                      topRightRadius: UserInterface.innerRadius
                      bottomRightRadius: UserInterface.innerRadius
                      color: Theme.activeScheme[tokenEntry.tokenKey] || "#000000"
                      opacity: tokenEntry.isPickerOpen || swatchBtnMouse.containsMouse ? 1.0 : 0.92
                      scale: swatchBtnMouse.pressed ? 0.94 : 1.0

                      Behavior on opacity {
                        NumberAnimation {
                          duration: Motion.durationMicro
                          easing.type: Easing.OutCubic
                        }
                      }

                      Behavior on scale {
                        NumberAnimation {
                          duration: Motion.durationMicro
                          easing.type: Easing.OutCubic
                        }
                      }

                      MouseArea {
                        id: swatchBtnMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                          root.expandedToken = tokenEntry.isPickerOpen ? "" : tokenEntry.tokenKey;
                        }
                      }
                    }

                    Rectangle {
                      id: hexBox
                      readonly property bool isInvalid: hexInput.activeFocus && hexInput.text.length > 0 && hexInput.text.length < 6

                      Layout.preferredWidth: root.controlHeight * 3.1
                      Layout.preferredHeight: root.controlHeight
                      topLeftRadius: UserInterface.innerRadius
                      bottomLeftRadius: UserInterface.innerRadius
                      topRightRadius: UserInterface.baseRadius
                      bottomRightRadius: UserInterface.baseRadius
                      color: hexInput.activeFocus ? Theme.subtle : Theme.overlay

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
                          color: hexBox.isInvalid ? Theme.error : (hexInput.activeFocus ? Theme.primary : Theme.muted)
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
                              SettingsService.setCustomColor(tokenEntry.tokenKey, "#" + text.toLowerCase());
                          }

                          onEditingFinished: {
                            if (text.length === 6)
                              SettingsService.setCustomColor(tokenEntry.tokenKey, "#" + text.toLowerCase());
                          }

                          Binding {
                            target: hexInput
                            property: "text"
                            value: tokenEntry.tokenHex
                            when: !hexInput.activeFocus
                          }
                        }
                      }
                    }
                  }
                }

                Rectangle {
                  visible: tokenEntry.isPickerOpen
                  Layout.fillWidth: true
                  implicitHeight: pickerControl.implicitHeight + root.sectionSpace * 2
                  radius: UserInterface.baseRadius
                  color: Theme.overlay

                  ColorPicker {
                    id: pickerControl
                    anchors {
                      fill: parent
                      margins: root.sectionSpace
                    }
                    winW: root.winW
                    winH: root.winH
                    value: Theme.activeScheme[tokenEntry.tokenKey] || "#000000"
                    onColorPicked: hexColor => SettingsService.setCustomColor(tokenEntry.tokenKey, hexColor)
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
