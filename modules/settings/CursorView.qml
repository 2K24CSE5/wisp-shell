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
  readonly property int previewHeight: UserInterface.size(winW, winH, "displayLarge")
  readonly property int sectionIconSize: UserInterface.size(winW, winH, "bodyWide")
  readonly property int sectionTitleFontSize: UserInterface.size(winW, winH, "bodySmall")
  readonly property int iconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int titleFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property int subtitleFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property bool isWispActive: Config.cursorTheme === "wisp-cursor"
  readonly property string previewBaseUrl: root.isWispActive
    ? Directory.toFileUrl(Directory.homeDir + "/.icons/" + ThemeService.activeCursorXTheme + "/previews")
    : Directory.toFileUrl(Directory.cacheDir + "/cursor-preview")
  readonly property int activePreviewRev: root.isWispActive ? ThemeService.cursorRevision : ThemeService.cursorPreviewRevision

  readonly property var cursorStyleOptions: [
    { label: "Minimal", value: "minimal" },
    { label: "Accent", value: "accent" },
    { label: "Primary", value: "primary" }
  ]

  readonly property var cursorSizeOptions: [
    { label: "20", value: 20 },
    { label: "24", value: 24 },
    { label: "28", value: 28 },
    { label: "32", value: 32 },
    { label: "36", value: 36 },
    { label: "48", value: 48 }
  ]

  Component.onCompleted: ThemeService.scanInstalledCursors()

  component CursorGlyph: Item {
    property string name: ""

    Layout.preferredWidth: Config.cursorSize
    Layout.preferredHeight: Config.cursorSize

    Behavior on Layout.preferredWidth {
      EffectAnimation {
        duration: Motion.durationShort
      }
    }

    Behavior on Layout.preferredHeight {
      EffectAnimation {
        duration: Motion.durationShort
      }
    }

    Image {
      anchors.fill: parent
      source: root.previewBaseUrl + "/" + parent.name + ".png?rev=" + root.activePreviewRev
      smooth: true
      mipmap: true
      cache: false
      fillMode: Image.PreserveAspectFit
      opacity: status === Image.Ready ? 1.0 : 0.0

      Behavior on opacity {
        EffectAnimation {
          duration: Motion.durationShort
        }
      }
    }
  }

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: "Cursor"
      onBackClicked: root.backClicked()

      IconButton {
        readonly property bool isModified: Config.cursorTheme !== Config.defaultSettings.cursorTheme
          || Config.cursorSize !== Config.defaultSettings.cursorSize
          || Config.cursorStyle !== Config.defaultSettings.cursorStyle
        opacity: isModified ? 1.0 : 0.0
        visible: opacity > 0.01
        enabled: isModified
        winW: root.winW
        winH: root.winH
        icon: "restart_alt"
        backgroundColor: Theme.surfaceBackdrop

        Behavior on opacity {
          EffectAnimation {
            duration: Motion.durationMicro
          }
        }

        onClicked: {
          Config.saveSettings({
            cursorTheme: Config.defaultSettings.cursorTheme,
            cursorSize: Config.defaultSettings.cursorSize,
            cursorStyle: Config.defaultSettings.cursorStyle
          });
        }
      }
    }

    SettingsSection {
      winW: root.winW
      winH: root.winH
      icon: "arrow_selector_tool"
      title: "Preview"

      Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: root.previewHeight
        radius: UserInterface.baseRadius
        color: Theme.overlayBackdrop

        RowLayout {
          anchors.centerIn: parent
          spacing: root.layoutSpace * 2

          CursorGlyph {
            name: "default"
          }

          CursorGlyph {
            name: "pointer"
          }

          CursorGlyph {
            name: "text"
          }

          CursorGlyph {
            name: "wait"
          }
        }
      }

      SettingsRow {
        winW: root.winW
        winH: root.winH
        icon: "open_in_full"
        title: "Cursor Size"
        subtitle: "Adjust pointer size"

        Selector {
          winW: root.winW
          winH: root.winH
          value: Config.cursorSize
          options: root.cursorSizeOptions
          onChanged: nextValue => Config.set("cursorSize", Number(nextValue))
        }
      }

      SettingsRow {
        enabled: root.isWispActive
        opacity: root.isWispActive ? 1.0 : 0.45
        winW: root.winW
        winH: root.winH
        icon: "palette"
        title: "Cursor Style"
        subtitle: "Color style for Wisp Cursor"

        Behavior on opacity {
          EffectAnimation {
            duration: Motion.durationShort
          }
        }

        SegmentedControl {
          winW: root.winW
          winH: root.winH
          segmentColor: Theme.overlayBackdrop
          hoverColor: Theme.subtleTint
          options: root.cursorStyleOptions
          value: Config.cursorStyle
          onSelected: nextValue => Config.set("cursorStyle", String(nextValue))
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
          text: "palette"
          font.family: UserInterface.iconFont
          font.pixelSize: root.sectionIconSize
          color: Theme.text
        }

        Text {
          Layout.fillWidth: true
          text: "Installed Cursors · " + ThemeService.installedCursors.length
          elide: Text.ElideRight
          font.family: UserInterface.textFont
          font.pixelSize: root.sectionTitleFontSize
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

          AnimatedListView {
            id: cursorList
            animationsEnabled: SettingsService.isOpen
            Layout.fillWidth: true
            Layout.fillHeight: true
            interactive: true
            clip: true
            cacheBuffer: root.rowHeight * 4
            spacing: root.gutterSpace
            model: ScriptModel {
              values: ThemeService.installedCursors
              objectProp: "id"
            }

            SmoothScroll {
              view: cursorList
            }

            delegate: Item {
              id: cursorDelegate
              required property var modelData
              readonly property bool isActive: Config.cursorTheme === cursorDelegate.modelData.id

              width: cursorList.width
              height: root.rowHeight

              InteractiveSurface {
                anchors.fill: parent
                radius: UserInterface.baseRadius
                color: "transparent"
                hoverColor: Theme.subtleTint
                rippleColor: Theme.primary
                pressedScale: 0.99
                interactive: !cursorDelegate.isActive
                onClicked: Config.set("cursorTheme", String(cursorDelegate.modelData.id))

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
                      text: cursorDelegate.modelData.label
                      elide: Text.ElideRight
                      font.family: UserInterface.textFont
                      font.pixelSize: root.titleFontSize
                      font.weight: cursorDelegate.isActive ? Font.DemiBold : Font.Normal
                      color: cursorDelegate.isActive ? Theme.primary : Theme.text

                      Behavior on color {
                        ColorAnimation {
                          duration: Motion.durationMicro
                        }
                      }
                    }

                    Text {
                      visible: cursorDelegate.isActive
                      text: "Active"
                      font.family: UserInterface.textFont
                      font.pixelSize: root.subtitleFontSize
                      color: Theme.primary
                    }
                  }

                  Text {
                    text: cursorDelegate.isActive ? "check_circle" : "radio_button_unchecked"
                    font.family: UserInterface.iconFont
                    font.pixelSize: root.iconSize
                    color: cursorDelegate.isActive ? Theme.primary : Theme.muted
                    scale: cursorDelegate.isActive ? 1.0 : 0.9

                    Behavior on color {
                      ColorAnimation {
                        duration: Motion.durationMicro
                      }
                    }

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
