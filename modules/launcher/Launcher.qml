pragma ComponentBehavior: Bound
import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import qs.components
import qs.services
import qs.configs

Modal {
  id: launcherModal
  namespace: "wisp-launcher"
  open: LauncherService.isOpen
  needsKeyboard: true
  anchoredToRect: LauncherService.anchorRect.width > 0
  anchorRect: LauncherService.anchorRect
  anchorSide: "left"
  cardWidthFor: (w, h) => UserInterface.size(w, h, "launcherWidth")
  cardHeightFor: (w, h) => UserInterface.size(w, h, "launcherHeight")
  onDismissed: LauncherService.close()
  onOpenedOnPrimary: item => item.focusSearch()

  Item {
    id: root

    property real winW: 0
    property real winH: 0

    readonly property real layoutSpace: UserInterface.space(winW, winH, "layout")
    readonly property real sectionSpace: UserInterface.space(winW, winH, "section")

    readonly property real searchBarHeight: UserInterface.size(winW, winH, "headlineWide")
    readonly property real controlButtonSize: UserInterface.size(winW, winH, "titleMedium")
    readonly property real rowHeight: UserInterface.size(winW, winH, "displayMedium")
    readonly property bool isGrid: Config.launcherLayout === "grid"
    readonly property int gridColumns: root.isGrid ? Config.launcherColumns : 1
    readonly property real cellGap: Math.max(2, UserInterface.space(winW, winH, "gutter"))
    readonly property real gridCellHeight: root.isGrid ? Math.round(root.rowHeight * 1.65) : root.rowHeight
    readonly property real iconWellSize: UserInterface.size(winW, winH, "headlineSmall")
    readonly property real appIconSize: root.isGrid ? UserInterface.size(winW, winH, "titleLarge") : UserInterface.size(winW, winH, "titleSmall")

    readonly property real searchIconSize: UserInterface.size(winW, winH, "bodyLarge")
    readonly property real searchInputFontSize: UserInterface.size(winW, winH, "bodySmall")
    readonly property real clearIconSize: UserInterface.size(winW, winH, "bodySmall")
    readonly property real badgeFontSize: UserInterface.size(winW, winH, "labelMedium")
    readonly property real fallbackIconSize: UserInterface.size(winW, winH, "labelMedium")
    readonly property real appTitleFontSize: UserInterface.size(winW, winH, "bodyCompact")
    readonly property real arrowIconSize: UserInterface.size(winW, winH, "bodySmall")
    readonly property real emptyIconSize: UserInterface.size(winW, winH, "bodyWide")
    readonly property real emptyTitleFontSize: UserInterface.size(winW, winH, "bodyLarge")
    readonly property real emptyHintFontSize: UserInterface.size(winW, winH, "bodyCompact")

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
          appList.positionViewAtIndex(index, GridView.Contain);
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
        margins: root.layoutSpace
      }
      spacing: root.layoutSpace

      Rectangle {
        id: searchBar
        Layout.fillWidth: true
        Layout.preferredHeight: root.searchBarHeight
        radius: UserInterface.baseRadius
        color: Theme.surface

        RowLayout {
          id: searchBarLayout
          anchors {
            fill: parent
            leftMargin: root.layoutSpace
            rightMargin: root.layoutSpace
          }
          spacing: root.layoutSpace

          Text {
            id: searchIcon
            text: "search"
            font.family: UserInterface.iconFont
            font.pixelSize: root.searchIconSize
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
              font.pixelSize: root.searchInputFontSize
              font.weight: Font.Medium
              color: Theme.text
              selectionColor: Theme.primary
              selectedTextColor: Theme.background
              clip: true

              onTextEdited: LauncherService.updateSearch(text)
              Keys.onPressed: event => LauncherService.handleKeyEvent(event)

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

          IconButton {
            id: clearButton
            readonly property bool active: LauncherService.hasQuery
            visible: opacity > 0.01
            Layout.preferredWidth: root.controlButtonSize
            Layout.preferredHeight: root.controlButtonSize
            winW: root.winW
            winH: root.winH
            icon: "close"
            buttonSize: root.controlButtonSize
            iconSize: root.clearIconSize
            backgroundColor: "transparent"
            hoverColor: Theme.subtle
            iconColor: Theme.muted
            hoverIconColor: Theme.text
            interactive: active
            opacity: active ? 1.0 : 0.0
            onClicked: LauncherService.clearSearchAndFocus()

            Behavior on opacity {
              NumberAnimation {
                duration: Motion.durationShort
                easing.type: Easing.OutCubic
              }
            }
          }

          Rectangle {
            id: countBadge
            readonly property var firstItem: LauncherService.filteredApps.length > 0 ? LauncherService.filteredApps[0] : null
            readonly property string modeHint: {
              if (firstItem && firstItem.kind === "shell")
                return "Enter to run";
              if (firstItem && firstItem.kind === "calc")
                return "Enter to copy";
              return "";
            }
            readonly property bool showingHint: modeHint.length > 0

            Layout.preferredWidth: showingHint ? (countBadgeText.implicitWidth + root.sectionSpace * 2) : root.controlButtonSize
            Layout.preferredHeight: root.controlButtonSize
            radius: UserInterface.baseRadius
            color: showingHint ? Theme.primary : Theme.overlay

            Text {
              id: countBadgeText
              anchors.centerIn: parent
              text: countBadge.showingHint ? countBadge.modeHint : String(LauncherService.resultCount)
              font.family: UserInterface.textFont
              font.pixelSize: root.badgeFontSize
              font.weight: Font.Bold
              color: countBadge.showingHint ? Theme.background : Theme.text
            }
          }
        }
      }

      Item {
        id: resultsContainer
        Layout.fillWidth: true
        Layout.fillHeight: true

        GridView {
          id: appList
          anchors {
            fill: parent
            leftMargin: -root.cellGap
            rightMargin: -root.cellGap
          }
          clip: true
          cellWidth: Math.floor(width / root.gridColumns)
          cellHeight: root.gridCellHeight

          SmoothScroll {}

          model: ScriptModel {
            id: filteredAppsModel
            values: LauncherService.filteredApps
          }

          delegate: Item {
            id: appCell
            required property var modelData
            required property int index

            readonly property int col: index % root.gridColumns
            readonly property int row: Math.floor(index / root.gridColumns)
            readonly property int lastRow: Math.floor(Math.max(0, appList.count - 1) / root.gridColumns)
            readonly property bool isTopEdge: row === 0
            readonly property bool isBottomEdge: row === lastRow
            readonly property bool isLeftEdge: col === 0
            readonly property bool isRightEdge: col === root.gridColumns - 1 || index === appList.count - 1

            width: appList.cellWidth
            height: appList.cellHeight

            Rectangle {
              id: appDelegate
              anchors {
                fill: parent
                margins: root.cellGap
              }

              readonly property bool isSelected: appCell.index === LauncherService.selectedIndex
              readonly property bool isHovered: itemMouse.containsMouse
              readonly property string iconSource: appCell.modelData ? appCell.modelData.iconSource : ""
              readonly property string titleText: appCell.modelData ? appCell.modelData.title : "Unknown"

              topLeftRadius: (isSelected || (appCell.isTopEdge && appCell.isLeftEdge)) ? UserInterface.baseRadius : UserInterface.innerRadius
              topRightRadius: (isSelected || (appCell.isTopEdge && appCell.isRightEdge)) ? UserInterface.baseRadius : UserInterface.innerRadius
              bottomLeftRadius: (isSelected || (appCell.isBottomEdge && appCell.isLeftEdge)) ? UserInterface.baseRadius : UserInterface.innerRadius
              bottomRightRadius: (isSelected || (appCell.isBottomEdge && appCell.isRightEdge)) ? UserInterface.baseRadius : UserInterface.innerRadius

              color: isHovered && !isSelected ? Theme.overlay : Theme.surface
              scale: itemMouse.pressed ? 0.96 : 1.0

              Rectangle {
                anchors.fill: parent
                topLeftRadius: parent.topLeftRadius
                topRightRadius: parent.topRightRadius
                bottomLeftRadius: parent.bottomLeftRadius
                bottomRightRadius: parent.bottomRightRadius
                color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.14)
                visible: opacity > 0.01
                opacity: appDelegate.isSelected ? 1.0 : 0.0

                Behavior on opacity {
                  NumberAnimation {
                    duration: Motion.durationMicro
                    easing.type: Easing.OutCubic
                  }
                }
              }

              Behavior on topLeftRadius {
                NumberAnimation {
                  duration: Motion.durationShort
                  easing.type: Easing.OutCubic
                }
              }

              Behavior on topRightRadius {
                NumberAnimation {
                  duration: Motion.durationShort
                  easing.type: Easing.OutCubic
                }
              }

              Behavior on bottomLeftRadius {
                NumberAnimation {
                  duration: Motion.durationShort
                  easing.type: Easing.OutCubic
                }
              }

              Behavior on bottomRightRadius {
                NumberAnimation {
                  duration: Motion.durationShort
                  easing.type: Easing.OutCubic
                }
              }

              Connections {
                target: LauncherService

                function onActivationSeqChanged() {
                  if (LauncherService.activationSeq > 0 && LauncherService.activatedIndex === appCell.index)
                    rowRipple.trigger(-1, -1);
                }
              }

              NumberAnimation on opacity {
                from: 0.0
                to: 1.0
                duration: Motion.durationShort
                easing.type: Easing.Bezier
                easing.bezierCurve: Motion.expressiveEffects
              }

              Behavior on scale {
                NumberAnimation {
                  duration: Motion.durationShort
                  easing.type: Easing.Bezier
                  easing.bezierCurve: Motion.expressiveSpatial
                }
              }

              Ripple {
                id: rowRipple
                z: 1
                topLeftRadius: parent.topLeftRadius
                topRightRadius: parent.topRightRadius
                bottomLeftRadius: parent.bottomLeftRadius
                bottomRightRadius: parent.bottomRightRadius
              }

              ColumnLayout {
                visible: root.isGrid
                anchors {
                  fill: parent
                  margins: root.sectionSpace
                }
                spacing: root.sectionSpace

                Item {
                  Layout.preferredWidth: root.appIconSize
                  Layout.preferredHeight: root.appIconSize
                  Layout.alignment: Qt.AlignHCenter

                  Image {
                    id: appIconImg
                    anchors.centerIn: parent
                    width: root.appIconSize
                    height: root.appIconSize
                    source: appDelegate.iconSource
                    sourceSize: Qt.size(width, height)
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    cache: true
                    smooth: true
                    visible: appDelegate.iconSource.length > 0 && status === Image.Ready
                  }

                  Text {
                    anchors.centerIn: parent
                    visible: !appIconImg.visible
                    text: (appCell.modelData && appCell.modelData.fallbackIcon) ? appCell.modelData.fallbackIcon : "apps"
                    font.family: UserInterface.iconFont
                    font.pixelSize: root.appIconSize * 0.75
                    color: appDelegate.isSelected ? Theme.primary : Theme.muted
                  }
                }

                Text {
                  id: appTitleText
                  Layout.fillWidth: true
                  horizontalAlignment: Text.AlignHCenter
                  text: appDelegate.titleText
                  elide: Text.ElideRight
                  maximumLineCount: 1
                  font.family: UserInterface.textFont
                  font.pixelSize: root.appTitleFontSize
                  font.weight: appDelegate.isSelected ? Font.DemiBold : Font.Medium
                  color: appDelegate.isSelected ? Theme.primary : Theme.text
                }
              }

              RowLayout {
                visible: !root.isGrid
                anchors {
                  fill: parent
                  leftMargin: root.layoutSpace
                  rightMargin: root.layoutSpace
                }
                spacing: root.layoutSpace

                Item {
                  Layout.preferredWidth: root.appIconSize
                  Layout.preferredHeight: root.appIconSize
                  Layout.alignment: Qt.AlignVCenter

                  Image {
                    id: listIconImg
                    anchors.centerIn: parent
                    width: root.appIconSize
                    height: root.appIconSize
                    source: appDelegate.iconSource
                    sourceSize: Qt.size(width, height)
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    cache: true
                    smooth: true
                    visible: appDelegate.iconSource.length > 0 && status === Image.Ready
                  }

                  Text {
                    anchors.centerIn: parent
                    visible: !listIconImg.visible
                    text: (appCell.modelData && appCell.modelData.fallbackIcon) ? appCell.modelData.fallbackIcon : "apps"
                    font.family: UserInterface.iconFont
                    font.pixelSize: root.appIconSize * 0.85
                    color: appDelegate.isSelected ? Theme.primary : Theme.muted
                  }
                }

                Text {
                  id: listTitleText
                  Layout.fillWidth: true
                  Layout.alignment: Qt.AlignVCenter
                  text: appDelegate.titleText
                  elide: Text.ElideRight
                  maximumLineCount: 1
                  font.family: UserInterface.textFont
                  font.pixelSize: root.appTitleFontSize
                  font.weight: appDelegate.isSelected ? Font.DemiBold : Font.Medium
                  color: appDelegate.isSelected ? Theme.primary : Theme.text
                }

                Text {
                  visible: appDelegate.isSelected
                  Layout.alignment: Qt.AlignVCenter
                  text: "arrow_forward"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.arrowIconSize
                  color: Theme.primary
                }
              }

              ToolTip {
                visible: Config.launcherShowTooltips && itemMouse.containsMouse && (root.isGrid ? appTitleText.truncated : listTitleText.truncated)
                delay: 400
                padding: root.sectionSpace
                text: appDelegate.titleText
                contentItem: Text {
                  text: appDelegate.titleText
                  font.family: UserInterface.textFont
                  font.pixelSize: root.badgeFontSize
                  font.weight: Font.Medium
                  color: Theme.text
                }
                background: Rectangle {
                  radius: UserInterface.innerRadius
                  color: Theme.overlay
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
                  LauncherService.handlePointerMove(appCell.index, pos.x, pos.y);
                }
                onPositionChanged: mouse => {
                  const pos = mapToItem(root, mouseX, mouseY);
                  LauncherService.handlePointerMove(appCell.index, pos.x, pos.y);
                }
                onClicked: {
                  if (appCell.modelData)
                    LauncherService.launchItem(appCell.modelData);
                }
              }
            }
          }
        }

        ColumnLayout {
          id: emptyState
          readonly property bool shown: !LauncherService.hasResults
          readonly property bool isShellPrefix: Config.launcherShellCommands && LauncherService.searchQuery.trim().startsWith(">")
          anchors.centerIn: parent
          spacing: root.sectionSpace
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
            text: emptyState.isShellPrefix ? "terminal" : "search_off"
            font.family: UserInterface.iconFont
            font.pixelSize: root.emptyIconSize
            color: Theme.muted
          }

          Text {
            id: emptyStateTitle
            Layout.alignment: Qt.AlignHCenter
            text: emptyState.isShellPrefix ? "Run a shell command" : "No matching applications"
            font.family: UserInterface.textFont
            font.pixelSize: root.emptyTitleFontSize
            font.weight: Font.DemiBold
            color: Theme.text
          }

          Text {
            id: emptyStateHint
            Layout.alignment: Qt.AlignHCenter
            text: emptyState.isShellPrefix ? "Type a command after > and press Enter" : "Try a different search term"
            font.family: UserInterface.textFont
            font.pixelSize: root.emptyHintFontSize
            color: Theme.muted
          }
        }
      }
    }
  }
}
