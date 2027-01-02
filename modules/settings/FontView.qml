pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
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

  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int searchHeight: UserInterface.size(winW, winH, "headlineMedium")
  readonly property int iconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int titleFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property int subtitleFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property int previewFontSize: UserInterface.size(winW, winH, "bodyLarge")

  property string query: ""

  readonly property var availableFonts: {
    const raw = Qt.fontFamilies();
    const cleaned = {};
    const out = [];
    const variantSuffixRe = /\s+(?:(?:extra|ultra|semi|demi)\s*)?(?:thin|hairline|light|book|regular|normal|medium|bold|black|heavy|italic|oblique|condensed|narrow)(?:\s+(?:italic|oblique))?$/i;

    for (let i = 0; i < raw.length; i++) {
      const name = String(raw[i] || "").trim();
      if (!name || name.includes(","))
        continue;
      const lower = name.toLowerCase();
      if (lower.includes("material symbols") || lower.includes("material icons") || lower.includes("font awesome"))
        continue;
      cleaned[lower] = name;
    }

    const keys = Object.keys(cleaned);
    for (let i = 0; i < keys.length; i++) {
      const name = cleaned[keys[i]];
      if (name !== Config.textFont) {
        const base = name.replace(variantSuffixRe, "").trim().toLowerCase();
        if (base && base !== keys[i] && cleaned[base])
          continue;
      }
      out.push({
        name: name
      });
    }

    out.sort((a, b) => a.name.localeCompare(b.name));
    return out;
  }

  readonly property var filteredFonts: {
    const needle = root.query.trim().toLowerCase();
    if (!needle)
      return root.availableFonts;
    return root.availableFonts.filter(item => item.name.toLowerCase().includes(needle));
  }

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: "Text Font"
      onBackClicked: root.backClicked()

      IconButton {
        visible: Config.textFont !== Config.defaultSettings.textFont || Math.abs(Config.textScale - Config.defaultSettings.textScale) > 0.001
        winW: root.winW
        winH: root.winH
        icon: "restart_alt"
        backgroundColor: Theme.surfaceBackdrop
        onClicked: {
          SettingsService.setTextFont(Config.defaultSettings.textFont);
          Config.set("textScale", Config.defaultSettings.textScale);
        }
      }
    }

    SettingsSection {
      winW: root.winW
      winH: root.winH
      icon: "text_fields"
      title: "Preview"

      Rectangle {
        Layout.fillWidth: true
        radius: UserInterface.baseRadius
        color: Theme.overlayBackdrop
        implicitHeight: previewTextCol.implicitHeight + root.layoutSpace * 2

        ColumnLayout {
          id: previewTextCol
          anchors {
            fill: parent
            margins: root.layoutSpace
          }
          spacing: root.gutterSpace

          Text {
            Layout.fillWidth: true
            text: Config.textFont
            elide: Text.ElideRight
            font.family: UserInterface.textFont
            font.pixelSize: root.previewFontSize
            font.weight: Font.DemiBold
            color: Theme.text
          }

          Text {
            Layout.fillWidth: true
            text: "The quick brown fox jumps over the lazy dog · 0123456789"
            wrapMode: Text.WordWrap
            font.family: UserInterface.textFont
            font.pixelSize: root.titleFontSize
            color: Theme.muted
          }
        }
      }

      SettingsRow {
        winW: root.winW
        winH: root.winH
        icon: "format_size"
        title: "Text Size"
        subtitle: "Adjust interface text size"

        SegmentedControl {
          winW: root.winW
          winH: root.winH
          segmentColor: Theme.overlayBackdrop
          hoverColor: Theme.subtleTint
          options: UserInterface.textScaleOptions
          value: Config.textScale
          onSelected: nextValue => Config.set("textScale", Number(nextValue))
        }
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      Layout.fillHeight: true
      spacing: root.sectionSpace

      RowLayout {
        Layout.fillWidth: true
        spacing: root.sectionSpace

        Text {
          text: "font_download"
          font.family: UserInterface.iconFont
          font.pixelSize: UserInterface.size(root.winW, root.winH, "bodyWide")
          color: Theme.text
        }

        Text {
          Layout.fillWidth: true
          text: "Installed Fonts · " + root.filteredFonts.length
          elide: Text.ElideRight
          font.family: UserInterface.textFont
          font.pixelSize: UserInterface.size(root.winW, root.winH, "bodySmall")
          font.weight: Font.DemiBold
          color: Theme.text
        }
      }

      Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        radius: UserInterface.baseRadius
        color: Theme.surfaceBackdrop

        ColumnLayout {
          anchors {
            fill: parent
            topMargin: root.layoutSpace
            bottomMargin: root.layoutSpace
            leftMargin: root.sectionSpace
            rightMargin: root.sectionSpace
          }
          spacing: root.sectionSpace

          Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: root.sectionSpace
            Layout.rightMargin: root.sectionSpace
            Layout.preferredHeight: root.searchHeight
            radius: UserInterface.baseRadius
            color: Theme.overlayBackdrop

            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.IBeamCursor
              onClicked: fontSearchInput.forceActiveFocus()
            }

            RowLayout {
              anchors {
                fill: parent
                leftMargin: root.sectionSpace
                rightMargin: root.sectionSpace
              }
              spacing: root.sectionSpace

              Text {
                text: "search"
                font.family: UserInterface.iconFont
                font.pixelSize: root.iconSize
                color: Theme.muted
              }

              TextInput {
                id: fontSearchInput
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: Theme.text
                selectionColor: Theme.primary
                selectedTextColor: Theme.background
                font.family: UserInterface.textFont
                font.pixelSize: root.titleFontSize
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                text: root.query
                onTextChanged: root.query = text

                HoverHandler {
                  cursorShape: Qt.IBeamCursor
                }

                Text {
                  anchors.verticalCenter: parent.verticalCenter
                  visible: fontSearchInput.text.length === 0
                  text: "Search fonts…"
                  font.family: UserInterface.textFont
                  font.pixelSize: root.titleFontSize
                  color: Theme.muted
                }
              }

              IconButton {
                visible: root.query.length > 0
                winW: root.winW
                winH: root.winH
                icon: "close"
                backgroundColor: "transparent"
                onClicked: {
                  root.query = "";
                  fontSearchInput.forceActiveFocus();
                }
              }
            }
          }

          EmptyState {
            visible: root.filteredFonts.length === 0
            Layout.fillWidth: true
            Layout.fillHeight: true
            winW: root.winW
            winH: root.winH
            icon: "search_off"
            title: "No fonts match your search"
            titleSize: root.subtitleFontSize
            titleColor: Theme.muted
          }

          AnimatedListView {
            id: fontList
            visible: root.filteredFonts.length > 0
            animationsEnabled: SettingsService.isOpen
            Layout.fillWidth: true
            Layout.fillHeight: true
            interactive: true
            clip: true
            cacheBuffer: root.rowHeight * 4
            spacing: root.gutterSpace
            model: ScriptModel {
              values: root.filteredFonts
              objectProp: "name"
            }

            SmoothScroll {
              view: fontList
            }

            delegate: Item {
              id: fontDelegate
              required property var modelData
              readonly property bool isActive: Config.textFont === fontDelegate.modelData.name

              width: fontList.width
              height: root.rowHeight

              InteractiveSurface {
                anchors.fill: parent
                radius: UserInterface.baseRadius
                color: "transparent"
                hoverColor: Theme.subtleTint
                rippleColor: Theme.primary
                pressedScale: 0.99
                interactive: !fontDelegate.isActive
                onClicked: SettingsService.setTextFont(fontDelegate.modelData.name)

                RowLayout {
                  anchors {
                    fill: parent
                    leftMargin: root.sectionSpace
                    rightMargin: root.sectionSpace
                  }
                  spacing: root.sectionSpace

                  ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                      Layout.fillWidth: true
                      text: fontDelegate.modelData.name
                      elide: Text.ElideRight
                      font.family: fontDelegate.modelData.name
                      font.pixelSize: root.titleFontSize
                      font.weight: fontDelegate.isActive ? Font.DemiBold : Font.Normal
                      color: fontDelegate.isActive ? Theme.primary : Theme.text
                    }

                    Text {
                      visible: fontDelegate.isActive
                      text: "Active"
                      font.family: UserInterface.textFont
                      font.pixelSize: root.subtitleFontSize
                      color: Theme.primary
                    }
                  }

                  Text {
                    text: fontDelegate.isActive ? "check_circle" : "radio_button_unchecked"
                    font.family: UserInterface.iconFont
                    font.pixelSize: root.iconSize
                    color: fontDelegate.isActive ? Theme.primary : Theme.muted
                    scale: fontDelegate.isActive ? 1.0 : 0.9

                    Behavior on scale {
                      SpatialAnimation {}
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
