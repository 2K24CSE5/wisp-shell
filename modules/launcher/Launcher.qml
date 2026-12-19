pragma ComponentBehavior: Bound
import Quickshell
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.configs

Modal {
  id: launcherModal

  namespace: "wisp-launcher"
  open: LauncherService.isOpen
  cardWidthFor: (w, h) => UserInterface.launcherWidth(w, h)
  cardHeightFor: (w, h) => UserInterface.launcherHeight(w, h)

  onDismissed: LauncherService.close()
  onOpenedOnPrimary: item => item.focusSearch()

  Item {
    id: root

    property real winW: 0
    property real winH: 0

    readonly property int pad: UserInterface.layoutSpacing(winW, winH)
    readonly property int gap: UserInterface.sectionGap(winW, winH)
    readonly property real actionSize: UserInterface.controlSize(winW, winH, "action")
    readonly property real rowHeight: UserInterface.controlSize(winW, winH, "row")
    readonly property real wellSize: UserInterface.iconWellSize(rowHeight)
    readonly property real glyphSize: UserInterface.glyphSizeFor(wellSize)

    Binding {
      target: LauncherService
      property: "launchDelay"
      value: Motion.durationShort
    }

    function focusSearch() {
      searchInput.forceActiveFocus();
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

    ColumnLayout {
      id: cardLayout
      anchors {
        fill: parent
        margins: root.pad
      }
      spacing: root.pad

      Rectangle {
        id: searchBar
        Layout.fillWidth: true
        Layout.preferredHeight: UserInterface.controlSize(root.winW, root.winH, "bar")
        radius: UserInterface.baseRadius
        color: Theme.surface

        RowLayout {
          id: searchBarLayout
          anchors {
            fill: parent
            leftMargin: root.pad
            rightMargin: root.pad
          }
          spacing: root.pad

          Text {
            id: searchIcon
            text: "search"
            font.family: UserInterface.iconFont
            font.pixelSize: UserInterface.iconSize(root.winW, root.winH, "featured")
            color: searchInput.activeFocus ? Theme.primary : Theme.muted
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
              font.pixelSize: UserInterface.fontSize(root.winW, root.winH, "subhead")
              font.weight: Font.Medium
              color: Theme.text
              selectionColor: Theme.primary
              selectedTextColor: Theme.background
              clip: true

              onTextEdited: LauncherService.updateSearch(text)
              Keys.onPressed: LauncherService.handleKeyEvent(event)

              Text {
                id: searchPlaceholder
                anchors.fill: parent
                verticalAlignment: TextInput.AlignVCenter
                text: "Search apps..."
                font: searchInput.font
                color: Theme.muted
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
            Layout.preferredWidth: root.actionSize
            Layout.preferredHeight: root.actionSize
            radius: UserInterface.baseRadius
            color: clearMouse.containsMouse ? Theme.overlay : "transparent"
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
              font.pixelSize: UserInterface.iconSize(root.winW, root.winH, "action")
              color: clearMouse.containsMouse ? Theme.text : Theme.muted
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
            Layout.preferredWidth: root.actionSize
            Layout.preferredHeight: root.actionSize
            radius: UserInterface.baseRadius
            color: Theme.overlay

            Text {
              id: countBadgeText
              anchors.centerIn: parent
              text: String(LauncherService.resultCount)
              font.family: UserInterface.textFont
              font.pixelSize: UserInterface.fontSize(root.winW, root.winH, "badge")
              font.weight: Font.Bold
              color: Theme.text
            }
          }
        }
      }

      Item {
        id: resultsContainer
        Layout.fillWidth: true
        Layout.fillHeight: true

        SmoothListView {
          id: appList
          anchors.fill: parent
          spacing: root.gap
          cacheBuffer: Math.round(root.rowHeight * 4)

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
            readonly property string titleText: modelData ? modelData.title : "Unknown"

            width: appList.width
            height: root.rowHeight
            radius: UserInterface.baseRadius
            color: isSelected || isHovered ? Theme.surface : "transparent"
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
                leftMargin: root.pad
                rightMargin: root.pad
              }
              spacing: root.pad

              Rectangle {
                id: appIconWell
                Layout.preferredWidth: root.wellSize
                Layout.preferredHeight: root.wellSize
                Layout.alignment: Qt.AlignVCenter
                radius: UserInterface.baseRadius
                color: appDelegate.isSelected || appDelegate.isHovered ? Theme.overlay : Theme.surface

                Image {
                  id: appIconImg
                  anchors.centerIn: parent
                  width: root.glyphSize
                  height: root.glyphSize
                  source: appDelegate.iconSource
                  sourceSize: Qt.size(width, height)
                  fillMode: Image.PreserveAspectFit
                  smooth: true
                  visible: appDelegate.iconSource.length > 0 && status === Image.Ready
                }

                Text {
                  id: appFallbackIcon
                  anchors.centerIn: parent
                  visible: !appIconImg.visible
                  text: "apps"
                  font.family: UserInterface.iconFont
                  font.pixelSize: UserInterface.glyphSizeFor(root.glyphSize)
                  color: appDelegate.isSelected ? Theme.primary : Theme.muted
                }
              }

              Text {
                id: appTitleLabel
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                text: appDelegate.titleText
                elide: Text.ElideRight
                font.family: UserInterface.textFont
                font.pixelSize: UserInterface.fontSize(root.winW, root.winH, "subtitle")
                font.weight: appDelegate.isSelected ? Font.DemiBold : Font.Medium
                color: appDelegate.isSelected ? Theme.primary : Theme.text
              }

              Text {
                id: appSelectArrow
                visible: appDelegate.isSelected
                Layout.alignment: Qt.AlignVCenter
                text: "arrow_forward"
                font.family: UserInterface.iconFont
                font.pixelSize: UserInterface.iconSize(root.winW, root.winH, "action")
                color: Theme.primary
              }
            }

            MouseArea {
              id: itemMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onPressed: mouse => rowRipple.trigger(mouse.x, mouse.y)
              onEntered: {
                const pos = mapToItem(root, mouseX, mouseY);
                LauncherService.handlePointerMove(appDelegate.index, pos.x, pos.y);
              }
              onPositionChanged: mouse => {
                const pos = mapToItem(root, mouse.x, mouseY);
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
          spacing: root.gap
          visible: opacity > 0.01
          opacity: shown ? 1.0 : 0.0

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
            font.pixelSize: UserInterface.iconSize(root.winW, root.winH, "hero")
            color: Theme.muted
          }

          Text {
            id: emptyStateTitle
            Layout.alignment: Qt.AlignHCenter
            text: "No matching applications"
            font.family: UserInterface.textFont
            font.pixelSize: UserInterface.fontSize(root.winW, root.winH, "title")
            font.weight: Font.DemiBold
            color: Theme.text
          }

          Text {
            id: emptyStateHint
            Layout.alignment: Qt.AlignHCenter
            text: "Try a different search term"
            font.family: UserInterface.textFont
            font.pixelSize: UserInterface.fontSize(root.winW, root.winH, "label")
            color: Theme.muted
          }
        }
      }
    }
  }
}
