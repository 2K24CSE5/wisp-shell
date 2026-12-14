import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.configs
import qs.services

Item {
  id: root

  property real winW: 0
  property real winH: 0

  readonly property int layoutSpace: UserInterface.layoutSpacing(root.winW, root.winH)
  readonly property int sectionGap: UserInterface.sectionGap(root.winW, root.winH)
  readonly property int gutter: UserInterface.gutterSize(root.winW, root.winH)
  readonly property int previewHeight: UserInterface.wallpaperPreviewHeight(root.winW, root.winH)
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
              color: Color.text
            }

            Text {
              Layout.fillWidth: true
              text: "Wallpaper"
              font.family: UserInterface.textFont
              font.pixelSize: root.subhead
              font.weight: Font.DemiBold
              color: Color.text
            }
          }

          Rectangle {
            id: wallpaperCard
            Layout.fillWidth: true
            radius: UserInterface.baseRadius
            color: Color.surface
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
                color: Color.overlay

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
                  color: Color.text
                }
              }

              Rectangle {
                id: wallpaperActionRow
                Layout.fillWidth: true
                Layout.preferredHeight: root.rowH
                radius: UserInterface.baseRadius
                color: actionRowMouse.containsMouse ? Color.overlay : "transparent"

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
                    color: Color.text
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
                      color: Color.text
                    }

                    Text {
                      Layout.fillWidth: true
                      text: "Choose a wallpaper"
                      elide: Text.ElideRight
                      font.family: UserInterface.textFont
                      font.pixelSize: root.badge
                      color: Color.muted
                    }
                  }

                  Text {
                    text: "chevron_right"
                    font.family: UserInterface.iconFont
                    font.pixelSize: root.mediumIcon
                    color: Color.text
                  }
                }

                MouseArea {
                  id: actionRowMouse
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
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
              color: Color.text
            }

            Text {
              Layout.fillWidth: true
              text: "Style"
              font.family: UserInterface.textFont
              font.pixelSize: root.subhead
              font.weight: Font.DemiBold
              color: Color.text
            }
          }

          Rectangle {
            id: styleCard
            Layout.fillWidth: true
            radius: UserInterface.baseRadius
            color: Color.surface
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
                  color: Color.text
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
                    color: Color.text
                  }

                  Text {
                    Layout.fillWidth: true
                    text: "Switch between default and dynamic palette"
                    elide: Text.ElideRight
                    font.family: UserInterface.textFont
                    font.pixelSize: root.badge
                    color: Color.muted
                  }
                }

                Rectangle {
                  id: paletteSourceSwitch
                  readonly property bool checked: Config.paletteSource === "dynamic"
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
                    id: paletteSourceThumb
                    width: paletteSourceSwitch.thumbSize
                    height: paletteSourceSwitch.thumbSize
                    radius: width / 2
                    anchors.verticalCenter: parent.verticalCenter
                    x: paletteSourceSwitch.checked ? (parent.width - width - 3) : 3
                    color: paletteSourceSwitch.checked ? Color.background : Color.text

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
                    id: paletteSourceMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: SettingsService.togglePaletteSource()
                  }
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
                  color: Color.text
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
                    color: Color.text
                  }

                  Text {
                    Layout.fillWidth: true
                    text: "Switch between dark and light palette"
                    elide: Text.ElideRight
                    font.family: UserInterface.textFont
                    font.pixelSize: root.badge
                    color: Color.muted
                  }
                }

                Rectangle {
                  id: darkModeSwitch
                  readonly property bool checked: Config.paletteMode === "dark"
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
                    id: darkModeThumb
                    width: darkModeSwitch.thumbSize
                    height: darkModeSwitch.thumbSize
                    radius: width / 2
                    anchors.verticalCenter: parent.verticalCenter
                    x: darkModeSwitch.checked ? (parent.width - width - 3) : 3
                    color: darkModeSwitch.checked ? Color.background : Color.text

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
                    id: darkModeMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: SettingsService.togglePaletteMode()
                  }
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
                    text: "Choose a roundness for the shell"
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
                    onClicked: SettingsService.setBaseRadius(Config.baseRadius - 1)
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
                    text: String(Config.baseRadius)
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
                    onClicked: SettingsService.setBaseRadius(Config.baseRadius + 1)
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
