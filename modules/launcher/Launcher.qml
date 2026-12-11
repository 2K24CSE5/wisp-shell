pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.configs

Scope {
  id: root

  // qmllint disable uncreatable-type
  PanelWindow {
    id: launcherWindow
    visible: LauncherService.isOpen || cardOpacityAnim.running || cardScaleAnim.running || backdropFadeAnim.running

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "wisp-launcher"
    WlrLayershell.keyboardFocus: LauncherService.isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }

    color: "transparent"

    readonly property real winW: width
    readonly property real winH: height
    readonly property int pad: UserInterface.layoutSpacing(winW, winH)
    readonly property int gap: UserInterface.sectionGap(winW, winH)
    readonly property int gutter: UserInterface.gutterSize(winW, winH)

    Component.onCompleted: {
      Motion.applyCurve(backdropFadeAnim, Motion.expressiveEffects);
      Motion.applyCurve(cardOpacityAnim, Motion.expressiveEffects);
      Motion.applyCurve(cardScaleAnim, Motion.expressiveSpatial);
      Motion.applyCurve(placeholderFadeAnim, Motion.expressiveEffects);
      Motion.applyCurve(clearScaleAnim, Motion.expressiveSpatial);
      Motion.applyCurve(rowScaleAnim, Motion.expressiveSpatial);
      Motion.applyCurve(rowColorAnim, Motion.expressiveEffects);
      Motion.applyCurve(wellColorAnim, Motion.expressiveEffects);
    }

    Timer {
      id: focusTimer
      interval: 16
      repeat: false
      onTriggered: {
        if (LauncherService.isOpen)
          searchInput.forceActiveFocus();
      }
    }

    Connections {
      target: LauncherService

      function onIsOpenChanged() {
        if (LauncherService.isOpen)
          focusTimer.restart();
      }

      function onScrollToSelected(index) {
        if (index >= 0 && index < appList.count)
          appList.positionViewAtIndex(index, ListView.Contain);
      }

      function onFocusRequested() {
        focusTimer.restart();
      }
    }

    Rectangle {
      anchors.fill: parent
      color: Color.background
      opacity: LauncherService.isOpen ? 0.45 : 0.0

      Behavior on opacity {
        NumberAnimation {
          id: backdropFadeAnim
          duration: Motion.durationShort
        }
      }

      MouseArea {
        anchors.fill: parent
        onClicked: LauncherService.close()
      }
    }

    Rectangle {
      id: launcherCard
      anchors.centerIn: parent
      width: UserInterface.launcherWidth(launcherWindow.winW, launcherWindow.winH)
      height: UserInterface.launcherHeight(launcherWindow.winW, launcherWindow.winH)
      radius: UserInterface.baseRadius
      color: Color.background
      transformOrigin: Item.Center
      opacity: LauncherService.isOpen ? 1.0 : 0.0
      scale: LauncherService.isOpen ? 1.0 : 0.95

      Behavior on opacity {
        NumberAnimation {
          id: cardOpacityAnim
          duration: Motion.durationShort
        }
      }

      Behavior on scale {
        NumberAnimation {
          id: cardScaleAnim
          duration: Motion.durationMedium
        }
      }

      MouseArea {
        anchors.fill: parent
      }

      ColumnLayout {
        anchors {
          fill: parent
          margins: launcherWindow.pad
        }
        spacing: launcherWindow.gap

        Rectangle {
          id: topBar
          Layout.fillWidth: true
          Layout.preferredHeight: UserInterface.controlSize(launcherWindow.winW, launcherWindow.winH, "bar")
          radius: UserInterface.baseRadius
          color: Color.surface

          RowLayout {
            anchors {
              fill: parent
              leftMargin: launcherWindow.pad
              rightMargin: launcherWindow.pad
            }
            spacing: launcherWindow.pad

            Text {
              text: "search"
              font.family: UserInterface.iconFont
              font.pixelSize: UserInterface.iconSize(launcherWindow.winW, launcherWindow.winH, "featured")
              color: searchInput.activeFocus ? Color.primary : Color.muted
            }

            Item {
              Layout.fillWidth: true
              Layout.fillHeight: true

              TextInput {
                id: searchInput
                anchors.fill: parent
                verticalAlignment: TextInput.AlignVCenter
                text: LauncherService.searchQuery
                font.family: UserInterface.textFont
                font.pixelSize: UserInterface.fontSize(launcherWindow.winW, launcherWindow.winH, "body")
                font.weight: Font.Medium
                color: Color.text
                selectionColor: Color.primary
                selectedTextColor: Color.background
                clip: true

                onTextEdited: LauncherService.updateSearch(text)
                Keys.onPressed: event => LauncherService.handleKeyEvent(event)

                Text {
                  anchors.fill: parent
                  verticalAlignment: TextInput.AlignVCenter
                  text: "Search apps..."
                  font: searchInput.font
                  color: Color.muted
                  opacity: (!LauncherService.hasQuery) ? 1.0 : 0.0
                  visible: opacity > 0.01

                  Behavior on opacity {
                    NumberAnimation {
                      id: placeholderFadeAnim
                      duration: Motion.durationShort
                    }
                  }
                }
              }
            }

            Rectangle {
              visible: LauncherService.hasQuery
              Layout.preferredWidth: UserInterface.controlSize(launcherWindow.winW, launcherWindow.winH, "action")
              Layout.preferredHeight: UserInterface.controlSize(launcherWindow.winW, launcherWindow.winH, "action")
              radius: UserInterface.baseRadius
              color: clearMouse.containsMouse ? Color.overlay : "transparent"
              scale: clearMouse.pressed ? 0.9 : (clearMouse.containsMouse ? 1.05 : 1.0)

              Behavior on scale {
                NumberAnimation {
                  id: clearScaleAnim
                  duration: Motion.durationShort
                }
              }

              Text {
                anchors.centerIn: parent
                text: "close"
                font.family: UserInterface.iconFont
                font.pixelSize: UserInterface.iconSize(launcherWindow.winW, launcherWindow.winH, "action")
                color: clearMouse.containsMouse ? Color.text : Color.muted
              }

              MouseArea {
                id: clearMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: LauncherService.clearSearchAndFocus()
              }
            }

            Rectangle {
              Layout.preferredHeight: UserInterface.controlSize(launcherWindow.winW, launcherWindow.winH, "action")
              Layout.preferredWidth: UserInterface.controlSize(launcherWindow.winW, launcherWindow.winH, "action")
              radius: UserInterface.baseRadius
              color: Color.overlay

              Text {
                id: countLabel
                anchors.centerIn: parent
                text: String(LauncherService.resultCount)
                font.family: UserInterface.textFont
                font.pixelSize: UserInterface.fontSize(launcherWindow.winW, launcherWindow.winH, "badge")
                font.weight: Font.Bold
                color: Color.primary
              }
            }
          }
        }

        ClippingRectangle {
          Layout.fillWidth: true
          Layout.fillHeight: true
          radius: UserInterface.baseRadius
          color: "transparent"

          ListView {
            id: appList
            anchors.fill: parent
            clip: true
            spacing: launcherWindow.gutter
            model: LauncherService.filteredApps
            currentIndex: LauncherService.selectedIndex
            boundsBehavior: Flickable.StopAtBounds

            delegate: Rectangle {
              id: appDelegate
              required property var modelData
              required property int index

              readonly property var app: (modelData && typeof modelData === "object") ? modelData : null
              readonly property string appName: LauncherService.appTitle(app)
              readonly property string subtitleText: LauncherService.appSubtitle(app)
              readonly property string iconSource: LauncherService.appIconSource(app)
              readonly property bool isSelected: index === LauncherService.selectedIndex
              readonly property bool isHovered: itemMouse.containsMouse

              width: appList.width
              height: UserInterface.controlSize(launcherWindow.winW, launcherWindow.winH, "row")
              radius: UserInterface.baseRadius
              color: isSelected ? Color.surface : (isHovered ? Color.surface : "transparent")
              scale: itemMouse.pressed ? 0.988 : 1.0

              Behavior on color {
                ColorAnimation {
                  id: rowColorAnim
                  duration: Motion.durationShort
                }
              }

              Behavior on scale {
                NumberAnimation {
                  id: rowScaleAnim
                  duration: Motion.durationShort
                }
              }

              RowLayout {
                anchors {
                  fill: parent
                  leftMargin: launcherWindow.pad
                  rightMargin: launcherWindow.pad
                }
                spacing: launcherWindow.pad

                Rectangle {
                  id: iconWell
                  Layout.preferredWidth: UserInterface.iconWellSize(UserInterface.controlSize(launcherWindow.winW, launcherWindow.winH, "row"))
                  Layout.preferredHeight: UserInterface.iconWellSize(UserInterface.controlSize(launcherWindow.winW, launcherWindow.winH, "row"))
                  Layout.alignment: Qt.AlignVCenter
                  radius: UserInterface.baseRadius
                  color: appDelegate.isSelected ? Color.subtle : Color.overlay

                  Behavior on color {
                    ColorAnimation {
                      id: wellColorAnim
                      duration: Motion.durationShort
                    }
                  }

                  Image {
                    id: appIconImg
                    anchors.centerIn: parent
                    width: UserInterface.glyphSizeFor(UserInterface.iconWellSize(UserInterface.controlSize(launcherWindow.winW, launcherWindow.winH, "row")))
                    height: UserInterface.glyphSizeFor(UserInterface.iconWellSize(UserInterface.controlSize(launcherWindow.winW, launcherWindow.winH, "row")))
                    source: appDelegate.iconSource
                    sourceSize: Qt.size(width, height)
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    visible: appDelegate.iconSource.length > 0 && status === Image.Ready
                  }

                  Text {
                    anchors.centerIn: parent
                    visible: !appIconImg.visible
                    text: "apps"
                    font.family: UserInterface.iconFont
                    font.pixelSize: UserInterface.glyphSizeFor(UserInterface.glyphSizeFor(UserInterface.iconWellSize(UserInterface.controlSize(launcherWindow.winW, launcherWindow.winH, "row"))))
                    color: appDelegate.isSelected ? Color.primary : Color.muted
                  }
                }

                ColumnLayout {
                  Layout.fillWidth: true
                  spacing: launcherWindow.gutter

                  Text {
                    Layout.fillWidth: true
                    text: appDelegate.appName
                    elide: Text.ElideRight
                    font.family: UserInterface.textFont
                    font.pixelSize: UserInterface.fontSize(launcherWindow.winW, launcherWindow.winH, "subhead")
                    font.weight: appDelegate.isSelected ? Font.DemiBold : Font.Medium
                    color: appDelegate.isSelected ? Color.primary : Color.text
                  }

                  Text {
                    Layout.fillWidth: true
                    visible: appDelegate.subtitleText.length > 0
                    text: appDelegate.subtitleText
                    elide: Text.ElideRight
                    font.family: UserInterface.textFont
                    font.pixelSize: UserInterface.fontSize(launcherWindow.winW, launcherWindow.winH, "label")
                    color: Color.muted
                  }
                }

                Text {
                  visible: appDelegate.isSelected
                  Layout.alignment: Qt.AlignVCenter
                  text: "arrow_forward"
                  font.family: UserInterface.iconFont
                  font.pixelSize: UserInterface.iconSize(launcherWindow.winW, launcherWindow.winH, "inline")
                  color: Color.primary
                }
              }

              MouseArea {
                id: itemMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: mouse => {
                  const pos = mapToItem(launcherWindow.contentItem, mouse.x, mouse.y);
                  LauncherService.handlePointerMove(appDelegate.index, pos.x, pos.y);
                }
                onPositionChanged: mouse => {
                  const pos = mapToItem(launcherWindow.contentItem, mouse.x, mouse.y);
                  LauncherService.handlePointerMove(appDelegate.index, pos.x, pos.y);
                }
                onClicked: {
                  if (appDelegate.app)
                    LauncherService.launchApp(appDelegate.app);
                }
              }
            }

            ColumnLayout {
              anchors.centerIn: parent
              spacing: launcherWindow.gap
              visible: !LauncherService.hasResults

              Text {
                Layout.alignment: Qt.AlignHCenter
                text: "search_off"
                font.family: UserInterface.iconFont
                font.pixelSize: UserInterface.iconSize(launcherWindow.winW, launcherWindow.winH, "hero")
                color: Color.muted
              }

              Text {
                Layout.alignment: Qt.AlignHCenter
                text: "No matching applications"
                font.family: UserInterface.textFont
                font.pixelSize: UserInterface.fontSize(launcherWindow.winW, launcherWindow.winH, "title")
                font.weight: Font.DemiBold
                color: Color.text
              }

              Text {
                Layout.alignment: Qt.AlignHCenter
                text: "Try a different search term"
                font.family: UserInterface.textFont
                font.pixelSize: UserInterface.fontSize(launcherWindow.winW, launcherWindow.winH, "label")
                color: Color.muted
              }
            }
          }
        }
      }
    }
  }
}
