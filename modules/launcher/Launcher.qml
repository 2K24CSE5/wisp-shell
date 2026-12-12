pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.configs

Scope {
  id: launcherScope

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
    readonly property real actionSize: UserInterface.controlSize(winW, winH, "action")
    readonly property real rowHeight: UserInterface.controlSize(winW, winH, "row")
    readonly property real wellSize: UserInterface.iconWellSize(rowHeight)
    readonly property real glyphSize: UserInterface.glyphSizeFor(wellSize)

    Binding {
      id: launchDelayBinding
      target: LauncherService
      property: "launchDelay"
      value: Motion.durationShort
    }

    Connections {
      id: serviceConnections
      target: LauncherService

      function onFocusRequested() {
        searchInput.forceActiveFocus();
      }

      function onResultCountChanged() {
        badgePulse.restart();
      }

      function onScrollToSelected(index) {
        if (index >= 0 && index < appList.count)
          appList.positionViewAtIndex(index, ListView.Contain);
      }

      function onActivated(index) {
        if (index < 0 || index >= appList.count)
          return;
        appList.positionViewAtIndex(index, ListView.Contain);
        const item = appList.itemAtIndex(index);
        if (item)
          item.rowRipple.trigger(-1, -1);
      }
    }

    SequentialAnimation {
      id: badgePulse

      NumberAnimation {
        id: badgePulseExpand
        target: countBadge
        property: "scale"
        from: 1.0
        to: 1.12
        duration: Motion.durationMicro
        easing.type: Easing.Bezier
        easing.bezierCurve: Motion.expressiveSpatial
      }

      NumberAnimation {
        id: badgePulseSettle
        target: countBadge
        property: "scale"
        from: 1.12
        to: 1.0
        duration: Motion.durationShort
        easing.type: Easing.Bezier
        easing.bezierCurve: Motion.expressiveSpatial
      }
    }

    Rectangle {
      id: backdrop
      anchors.fill: parent
      color: Color.background
      opacity: LauncherService.isOpen ? 0.45 : 0.0

      Behavior on opacity {
        NumberAnimation {
          id: backdropFadeAnim
          duration: Motion.durationShort
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveEffects
        }
      }

      MouseArea {
        id: backdropMouse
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
      opacity: LauncherService.isOpen ? 1.0 : 0.0
      scale: LauncherService.isOpen ? 1.0 : 0.95

      Behavior on opacity {
        NumberAnimation {
          id: cardOpacityAnim
          duration: Motion.durationShort
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveEffects
        }
      }

      Behavior on scale {
        NumberAnimation {
          id: cardScaleAnim
          duration: Motion.durationMedium
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveSpatial
        }
      }

      MouseArea {
        id: cardClickBlocker
        anchors.fill: parent
      }

      ColumnLayout {
        id: cardLayout
        anchors {
          fill: parent
          margins: launcherWindow.pad
        }
        spacing: launcherWindow.gap

        Rectangle {
          id: searchBar
          Layout.fillWidth: true
          Layout.preferredHeight: UserInterface.controlSize(launcherWindow.winW, launcherWindow.winH, "bar")
          radius: UserInterface.baseRadius
          color: Color.surface

          RowLayout {
            id: searchBarLayout
            anchors {
              fill: parent
              leftMargin: launcherWindow.pad
              rightMargin: launcherWindow.pad
            }
            spacing: launcherWindow.pad

            Text {
              id: searchIcon
              text: "search"
              font.family: UserInterface.iconFont
              font.pixelSize: UserInterface.iconSize(launcherWindow.winW, launcherWindow.winH, "featured")
              color: searchInput.activeFocus ? Color.primary : Color.muted
            }

            Item {
              id: searchInputWrapper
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
                Keys.onPressed: LauncherService.handleKeyEvent(event)

                Text {
                  id: searchPlaceholder
                  anchors.fill: parent
                  verticalAlignment: TextInput.AlignVCenter
                  text: "Search apps..."
                  font: searchInput.font
                  color: Color.muted
                  opacity: LauncherService.hasQuery ? 0.0 : 1.0
                  visible: opacity > 0.01

                  Behavior on opacity {
                    NumberAnimation {
                      id: placeholderFadeAnim
                      duration: Motion.durationShort
                      easing.type: Easing.Bezier
                      easing.bezierCurve: Motion.expressiveEffects
                    }
                  }
                }
              }
            }

            Rectangle {
              id: clearButton
              readonly property bool active: LauncherService.hasQuery
              visible: opacity > 0.01 || clearRipple.running
              Layout.preferredWidth: launcherWindow.actionSize
              Layout.preferredHeight: launcherWindow.actionSize
              radius: UserInterface.baseRadius
              color: clearMouse.containsMouse ? Color.overlay : "transparent"
              opacity: active ? 1.0 : 0.0
              scale: !active ? 0.8 : (clearMouse.pressed ? 0.9 : (clearMouse.containsMouse ? 1.05 : 1.0))

              Behavior on opacity {
                NumberAnimation {
                  id: clearOpacityAnim
                  duration: Motion.durationShort
                  easing.type: Easing.Bezier
                  easing.bezierCurve: Motion.expressiveEffects
                }
              }

              Behavior on scale {
                NumberAnimation {
                  id: clearScaleAnim
                  duration: Motion.durationShort
                  easing.type: Easing.Bezier
                  easing.bezierCurve: Motion.expressiveSpatial
                }
              }

              Ripple {
                id: clearRipple
                maxOpacity: 0.28
              }

              Text {
                id: clearIcon
                anchors.centerIn: parent
                text: "close"
                font.family: UserInterface.iconFont
                font.pixelSize: UserInterface.iconSize(launcherWindow.winW, launcherWindow.winH, "action")
                color: clearMouse.containsMouse ? Color.text : Color.muted
              }

              MouseArea {
                id: clearMouse
                anchors.fill: parent
                enabled: clearButton.active
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onPressed: mouse => clearRipple.trigger(mouse.x, mouse.y)
                onClicked: LauncherService.clearSearchAndFocus()
              }
            }

            Rectangle {
              id: countBadge
              Layout.preferredWidth: launcherWindow.actionSize
              Layout.preferredHeight: launcherWindow.actionSize
              radius: UserInterface.baseRadius
              color: Color.overlay

              Text {
                id: countBadgeText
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

        Item {
          id: resultsContainer
          Layout.fillWidth: true
          Layout.fillHeight: true

          ListView {
            id: appList
            anchors.fill: parent
            clip: true
            spacing: launcherWindow.gutter
            boundsBehavior: Flickable.StopAtBounds
            cacheBuffer: Math.round(launcherWindow.rowHeight * 4)

            model: ScriptModel {
              id: filteredAppsModel
              values: LauncherService.filteredApps
            }

            delegate: Rectangle {
              id: appDelegate
              required property var modelData
              required property int index

              property alias rowRipple: rowRipple

              readonly property bool isSelected: index === LauncherService.selectedIndex
              readonly property bool isHovered: itemMouse.containsMouse
              readonly property string iconSource: modelData ? modelData.iconSource : ""
              readonly property string subtitleText: modelData ? modelData.subtitle : ""
              readonly property string titleText: modelData ? modelData.title : "Unknown"

              width: appList.width
              height: launcherWindow.rowHeight
              radius: UserInterface.baseRadius
              color: isSelected || isHovered ? Color.surface : "transparent"
              scale: itemMouse.pressed ? 0.988 : 1.0

              NumberAnimation on opacity {
                id: rowAppearAnim
                from: 0.0
                to: 1.0
                duration: Motion.durationShort
                easing.type: Easing.Bezier
                easing.bezierCurve: Motion.expressiveEffects
              }

              Behavior on scale {
                NumberAnimation {
                  id: rowScaleAnim
                  duration: Motion.durationShort
                  easing.type: Easing.Bezier
                  easing.bezierCurve: Motion.expressiveSpatial
                }
              }

              Ripple {
                id: rowRipple
                z: 1
              }

              RowLayout {
                id: appRowLayout
                anchors {
                  fill: parent
                  leftMargin: launcherWindow.pad
                  rightMargin: launcherWindow.pad
                }
                spacing: launcherWindow.pad

                Rectangle {
                  id: appIconWell
                  Layout.preferredWidth: launcherWindow.wellSize
                  Layout.preferredHeight: launcherWindow.wellSize
                  Layout.alignment: Qt.AlignVCenter
                  radius: UserInterface.baseRadius
                  color: appDelegate.isSelected || appDelegate.isHovered ? Color.overlay : Color.surface

                  Behavior on color {
                    ColorAnimation {
                      id: wellColorAnim
                      duration: Motion.durationShort
                      easing.type: Easing.Bezier
                      easing.bezierCurve: Motion.expressiveEffects
                    }
                  }

                  Image {
                    id: appIconImg
                    anchors.centerIn: parent
                    width: launcherWindow.glyphSize
                    height: launcherWindow.glyphSize
                    source: appDelegate.iconSource
                    sourceSize: Qt.size(width, height)
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    asynchronous: true
                    visible: appDelegate.iconSource.length > 0 && status === Image.Ready
                  }

                  Text {
                    id: appFallbackIcon
                    anchors.centerIn: parent
                    visible: !appIconImg.visible
                    text: "apps"
                    font.family: UserInterface.iconFont
                    font.pixelSize: UserInterface.glyphSizeFor(launcherWindow.glyphSize)
                    color: appDelegate.isSelected ? Color.primary : Color.muted
                  }
                }

                ColumnLayout {
                  id: appMetaColumn
                  Layout.fillWidth: true
                  spacing: launcherWindow.gutter

                  Text {
                    id: appTitleLabel
                    Layout.fillWidth: true
                    text: appDelegate.titleText
                    elide: Text.ElideRight
                    font.family: UserInterface.textFont
                    font.pixelSize: UserInterface.fontSize(launcherWindow.winW, launcherWindow.winH, "subhead")
                    font.weight: appDelegate.isSelected ? Font.DemiBold : Font.Medium
                    color: appDelegate.isSelected ? Color.primary : Color.text
                  }

                  Text {
                    id: appSubtitleLabel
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
                  id: appSelectArrow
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
                onPressed: mouse => rowRipple.trigger(mouse.x, mouse.y)
                onEntered: {
                  const pos = mapToItem(launcherWindow.contentItem, mouseX, mouseY);
                  LauncherService.handlePointerMove(appDelegate.index, pos.x, pos.y);
                }
                onPositionChanged: mouse => {
                  const pos = mapToItem(launcherWindow.contentItem, mouse.x, mouse.y);
                  LauncherService.handlePointerMove(appDelegate.index, pos.x, pos.y);
                }
                onClicked: {
                  if (appDelegate.modelData && appDelegate.modelData.app)
                    LauncherService.launchApp(appDelegate.modelData.app);
                }
              }
            }
          }

          ColumnLayout {
            id: emptyState
            readonly property bool shown: !LauncherService.hasResults
            anchors.centerIn: parent
            spacing: launcherWindow.gap
            visible: opacity > 0.01
            opacity: shown ? 1.0 : 0.0
            transform: Translate {
              id: emptyStateTranslate
              y: emptyState.shown ? 0 : 8

              Behavior on y {
                NumberAnimation {
                  id: emptyOffsetAnim
                  duration: Motion.durationShort
                  easing.type: Easing.Bezier
                  easing.bezierCurve: Motion.expressiveSpatial
                }
              }
            }

            Behavior on opacity {
              NumberAnimation {
                id: emptyOpacityAnim
                duration: Motion.durationShort
                easing.type: Easing.Bezier
                easing.bezierCurve: Motion.expressiveEffects
              }
            }

            Text {
              id: emptyStateIcon
              Layout.alignment: Qt.AlignHCenter
              text: "search_off"
              font.family: UserInterface.iconFont
              font.pixelSize: UserInterface.iconSize(launcherWindow.winW, launcherWindow.winH, "hero")
              color: Color.muted
            }

            Text {
              id: emptyStateTitle
              Layout.alignment: Qt.AlignHCenter
              text: "No matching applications"
              font.family: UserInterface.textFont
              font.pixelSize: UserInterface.fontSize(launcherWindow.winW, launcherWindow.winH, "title")
              font.weight: Font.DemiBold
              color: Color.text
            }

            Text {
              id: emptyStateHint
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
