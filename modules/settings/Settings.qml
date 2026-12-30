pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.configs

Modal {
  namespace: "wisp-settings"
  open: SettingsService.isOpen
  canGoBack: SettingsService.activeTabHasSubView
  needsKeyboard: true
  anchoredToRect: SettingsService.anchorRect.width > 0
  anchorRect: SettingsService.anchorRect
  anchorAbove: false
  cardWidthFor: (w, h) => UserInterface.size(w, h, "settingsWidth")
  cardHeightFor: (w, h) => UserInterface.size(w, h, "settingsHeight")

  onDismissed: SettingsService.close()
  onBackRequested: SettingsService.goBack()

  Item {
    id: root

    property real winW: 0
    property real winH: 0

    readonly property real layoutSpace: UserInterface.space(winW, winH, "layout")
    readonly property real sectionSpace: UserInterface.space(winW, winH, "section")

    readonly property real tabRowHeight: UserInterface.size(winW, winH, "headlineMedium")
    readonly property real sidebarTitleFontSize: UserInterface.size(winW, winH, "bodyLarge")
    readonly property real tabIconSize: UserInterface.size(winW, winH, "bodyWide")
    readonly property real tabLabelFontSize: UserInterface.size(winW, winH, "bodyCompact")

    readonly property int tabShiftPx: Math.max(8, Math.round(root.sectionSpace * 1.25))

    Connections {
      target: SettingsService

      function onTabSwapRequested() {
        if (!tabLoader.item) {
          SettingsService.commitPendingTab();
          SettingsService.finishTabSwap();
          tabContentWrapper.opacity = 1.0;
          tabContentWrapper.x = 0;
          return;
        }
        tabSwapAnim.restart();
      }

      function onTabCommitRequested() {
        tabContentWrapper.x = root.tabShiftPx;
      }
    }

    SequentialAnimation {
      id: tabSwapAnim

      ParallelAnimation {
        NumberAnimation {
          target: tabContentWrapper
          property: "opacity"
          to: 0.0
          duration: Math.round(Motion.durationMicro * 0.85)
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.standardAccel
        }
        NumberAnimation {
          target: tabContentWrapper
          property: "x"
          to: -root.tabShiftPx
          duration: Math.round(Motion.durationMicro * 0.85)
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.standardAccel
        }
      }

      ParallelAnimation {
        EffectAnimation {
          target: tabContentWrapper
          property: "opacity"
          to: 1.0
}
        SpatialAnimation {
          target: tabContentWrapper
          property: "x"
          to: 0
}
      }
    }

    ViewStack {
      id: settingsViewStack
      anchors.fill: parent
      winW: root.winW
      winH: root.winH

      Component.onCompleted: {
        if (SettingsService.overlayViewSource.length > 0)
          push(SettingsService.overlayViewSource);
      }

      Connections {
        target: SettingsService
        function onOverlayViewSourceChanged() {
          if (SettingsService.overlayViewSource.length > 0)
            settingsViewStack.push(SettingsService.overlayViewSource);
          else
            settingsViewStack.pop();
        }
      }

      RowLayout {
        id: settingsBody
        anchors {
          fill: parent
          margins: root.layoutSpace
        }
        spacing: root.layoutSpace

      Rectangle {
        id: sidebarRail
        Layout.fillWidth: true
        Layout.preferredWidth: 2.6
        Layout.fillHeight: true
        color: "transparent"

        ColumnLayout {
          id: sidebarLayout
          anchors {
            fill: parent
          }
          spacing: root.sectionSpace

          Item {
            id: sidebarHeaderSlot
            readonly property int headerBtnSize: UserInterface.size(root.winW, root.winH, "titleLarge")
            readonly property int headerIconSize: UserInterface.size(root.winW, root.winH, "bodyMedium")

            Layout.fillWidth: true
            Layout.preferredHeight: sidebarHeaderSlot.headerBtnSize
            clip: true

            Text {
              id: sidebarTitle
              anchors {
                left: parent.left
                right: morphSearchBtn.left
                rightMargin: root.sectionSpace
                verticalCenter: parent.verticalCenter
              }
              text: "Settings"
              font.family: UserInterface.textFont
              font.pixelSize: root.sidebarTitleFontSize
              font.weight: Font.DemiBold
              color: Theme.text
              elide: Text.ElideRight
              opacity: SettingsService.searchOpen ? 0.0 : 1.0
              transform: Translate {
                x: SettingsService.searchOpen ? -12 : 0

                Behavior on x {
                  SpatialAnimation {
                    duration: Motion.durationShort
                  }
                }
              }

              Behavior on opacity {
                EffectAnimation {
                  duration: Motion.durationShort
                }
              }
            }

            Rectangle {
              id: searchBox
              anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
              }
              height: sidebarHeaderSlot.headerBtnSize
              width: SettingsService.searchOpen ? parent.width : sidebarHeaderSlot.headerBtnSize
              radius: UserInterface.baseRadius
              color: Theme.surface
              opacity: SettingsService.searchOpen ? 1.0 : 0.0
              visible: opacity > 0.01
              clip: true

              Behavior on width {
                SpatialAnimation {
                  duration: Motion.durationShort
                }
              }

              Behavior on opacity {
                EffectAnimation {
                  duration: Motion.durationMicro
                }
              }

              MouseArea {
                anchors {
                  top: parent.top
                  bottom: parent.bottom
                  left: parent.left
                  right: parent.right
                  rightMargin: sidebarHeaderSlot.headerBtnSize
                }
                cursorShape: Qt.IBeamCursor
                onPressed: mouse => {
                  searchInput.forceActiveFocus();
                  mouse.accepted = false;
                }
              }

              Item {
                anchors {
                  top: parent.top
                  bottom: parent.bottom
                  left: parent.left
                  right: parent.right
                  leftMargin: root.sectionSpace
                  rightMargin: sidebarHeaderSlot.headerBtnSize + UserInterface.space(root.winW, root.winH, "gutter")
                }
                opacity: SettingsService.searchOpen ? 1.0 : 0.0

                Behavior on opacity {
                  EffectAnimation {
                    duration: Motion.durationShort
                  }
                }

                TextInput {
                  id: searchInput
                  anchors.fill: parent
                  verticalAlignment: TextInput.AlignVCenter
                  font.family: UserInterface.textFont
                  font.pixelSize: UserInterface.size(root.winW, root.winH, "labelLarge")
                  font.weight: Font.Medium
                  color: Theme.text
                  selectionColor: Theme.primary
                  selectedTextColor: Theme.background
                  clip: true
                  text: SettingsService.searchQuery
                  onTextEdited: SettingsService.setSearchQuery(text)
                  Keys.onEscapePressed: event => {
                    event.accepted = true;
                    if (text.length > 0)
                      SettingsService.clearSearch();
                    else
                      SettingsService.closeSearch();
                  }

                  Text {
                    anchors.fill: parent
                    verticalAlignment: TextInput.AlignVCenter
                    text: "Search settings..."
                    font: searchInput.font
                    color: Theme.muted
                    opacity: SettingsService.searching ? 0.0 : 1.0
                    visible: opacity > 0.01

                    Behavior on opacity {
                      EffectAnimation {}
                    }
                  }
                }
              }
            }

            InteractiveSurface {
              id: morphSearchBtn
              anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
              }
              width: sidebarHeaderSlot.headerBtnSize
              height: sidebarHeaderSlot.headerBtnSize
              radius: UserInterface.baseRadius
              color: SettingsService.searchOpen ? "transparent" : Theme.surface
              hoverColor: Theme.overlay
              rippleColor: Theme.primary
              pressedScale: 0.94
              onClicked: {
                if (SettingsService.searchOpen) {
                  SettingsService.closeSearch();
                } else {
                  SettingsService.openSearch();
                  Qt.callLater(() => searchInput.forceActiveFocus());
                }
              }

              Text {
                anchors.centerIn: parent
                text: "search"
                font.family: UserInterface.iconFont
                font.pixelSize: sidebarHeaderSlot.headerIconSize
                color: SettingsService.searchOpen ? Theme.muted : Theme.text
                opacity: SettingsService.searchOpen ? 0.0 : 1.0
                rotation: SettingsService.searchOpen ? 90 : 0
                scale: SettingsService.searchOpen ? 0.6 : 1.0

                Behavior on opacity {
                  EffectAnimation {
                    duration: Motion.durationMicro
                  }
                }

                Behavior on rotation {
                  SpatialAnimation {
                    duration: Motion.durationShort
                  }
                }

                Behavior on scale {
                  SpatialAnimation {
                    duration: Motion.durationShort
                  }
                }
              }

              Text {
                anchors.centerIn: parent
                text: "close"
                font.family: UserInterface.iconFont
                font.pixelSize: sidebarHeaderSlot.headerIconSize
                color: Theme.text
                opacity: SettingsService.searchOpen ? 1.0 : 0.0
                rotation: SettingsService.searchOpen ? 0 : -90
                scale: SettingsService.searchOpen ? 1.0 : 0.6

                Behavior on opacity {
                  EffectAnimation {
                    duration: Motion.durationMicro
                  }
                }

                Behavior on rotation {
                  SpatialAnimation {
                    duration: Motion.durationShort
                  }
                }

                Behavior on scale {
                  SpatialAnimation {
                    duration: Motion.durationShort
                  }
                }
              }
            }
          }

          Repeater {
            id: tabRepeater
            model: SettingsService.tabs

            delegate: InteractiveSurface {
              id: tabItem
              required property var modelData
              required property int index

              readonly property bool selected: index === SettingsService.pendingTab
              readonly property color targetFg: selected ? Theme.background : Theme.text

              Layout.fillWidth: true
              Layout.preferredHeight: root.tabRowHeight
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.surface
              showHover: !tabItem.selected
              rippleColor: tabItem.selected ? Theme.background : Theme.primary
              pressedScale: 0.985
              onClicked: SettingsService.selectTab(tabItem.index, false)

              Rectangle {
                id: activePill
                anchors.fill: parent
                radius: tabItem.radius
                color: Theme.primary
                opacity: tabItem.selected ? 1.0 : 0.0

                Behavior on opacity {
                  EffectAnimation {}
                }
              }

              RowLayout {
                anchors {
                  fill: parent
                  leftMargin: root.layoutSpace
                  rightMargin: root.layoutSpace
                }
                spacing: root.sectionSpace

                Text {
                  text: tabItem.modelData.icon
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.tabIconSize
                  color: tabItem.targetFg
                }

                Text {
                  Layout.fillWidth: true
                  text: tabItem.modelData.title
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.tabLabelFontSize
                  font.weight: Font.DemiBold
                  color: tabItem.targetFg
                }
              }
            }
          }

          Item {
            Layout.fillHeight: true
          }

          InteractiveSurface {
            Layout.fillWidth: true
            Layout.preferredHeight: root.tabRowHeight
            radius: UserInterface.baseRadius
            color: "transparent"
            hoverColor: Theme.surface
            rippleColor: Theme.primary
            pressedScale: 0.985
            onClicked: SettingsService.restartShell()

            RowLayout {
              anchors {
                fill: parent
                leftMargin: root.layoutSpace
                rightMargin: root.layoutSpace
              }
              spacing: root.sectionSpace

              Text {
                text: "restart_alt"
                font.family: UserInterface.iconFont
                font.pixelSize: root.tabIconSize
                color: Theme.text
              }

              Text {
                Layout.fillWidth: true
                text: "Restart Wisp"
                elide: Text.ElideRight
                font.family: UserInterface.textFont
                font.pixelSize: root.tabLabelFontSize
                font.weight: Font.DemiBold
                color: Theme.text
              }
            }
          }
        }
      }

      Rectangle {
        id: contentPane
        Layout.fillWidth: true
        Layout.preferredWidth: 7.4
        Layout.fillHeight: true
        clip: true
        color: "transparent"

        Item {
          id: tabContentWrapper
          width: parent.width
          height: parent.height
          x: 0
          visible: !SettingsService.searching
          opacity: 1.0

          Loader {
            id: tabLoader
            anchors.fill: parent
            active: true
            source: SettingsService.tabs[SettingsService.activeTab].source
          }

          Binding {
            target: tabLoader.item
            property: "winW"
            value: root.winW
            when: tabLoader.status === Loader.Ready && tabLoader.item !== null
            restoreMode: Binding.RestoreNone
          }

          Binding {
            target: tabLoader.item
            property: "winH"
            value: root.winH
            when: tabLoader.status === Loader.Ready && tabLoader.item !== null
            restoreMode: Binding.RestoreNone
          }
        }

        ColumnLayout {
          anchors.fill: parent
          visible: SettingsService.searching
          spacing: root.sectionSpace

          EmptyState {
            visible: SettingsService.searchResults.length === 0
            Layout.fillWidth: true
            Layout.fillHeight: true
            winW: root.winW
            winH: root.winH
            icon: "search_off"
            title: "No matching settings"
          }

          Flickable {
            visible: SettingsService.searchResults.length > 0
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: width
            contentHeight: searchResultsCol.implicitHeight
            clip: true

            SmoothScroll {}

            ColumnLayout {
              id: searchResultsCol
              width: parent.width
              spacing: UserInterface.space(root.winW, root.winH, "gutter")

              Repeater {
                model: SettingsService.searchResults

                InteractiveSurface {
                  id: resultRow
                  required property var modelData
                  Layout.fillWidth: true
                  Layout.preferredHeight: UserInterface.size(root.winW, root.winH, "headlineMedium")
                  radius: UserInterface.baseRadius
                  color: Theme.surface
                  hoverColor: Theme.overlay
                  rippleColor: Theme.primary
                  pressedScale: 0.985
                  onClicked: SettingsService.openSearchResult(modelData)

                  RowLayout {
                    anchors {
                      fill: parent
                      leftMargin: root.sectionSpace
                      rightMargin: root.sectionSpace
                    }
                    spacing: root.sectionSpace

                    Text {
                      text: resultRow.modelData.icon
                      font.family: UserInterface.iconFont
                      font.pixelSize: UserInterface.size(root.winW, root.winH, "bodyMedium")
                      color: Theme.text
                      Layout.alignment: Qt.AlignVCenter
                    }

                    ColumnLayout {
                      Layout.fillWidth: true
                      Layout.alignment: Qt.AlignVCenter
                      spacing: 0

                      Text {
                        Layout.fillWidth: true
                        text: resultRow.modelData.title
                        elide: Text.ElideRight
                        font.family: UserInterface.textFont
                        font.pixelSize: UserInterface.size(root.winW, root.winH, "bodyCompact")
                        font.weight: Font.DemiBold
                        color: Theme.text
                      }

                      Text {
                        Layout.fillWidth: true
                        text: resultRow.modelData.subtitle
                        elide: Text.ElideRight
                        font.family: UserInterface.textFont
                        font.pixelSize: UserInterface.size(root.winW, root.winH, "labelMedium")
                        color: Theme.muted
                      }
                    }

                    Text {
                      text: resultRow.modelData.tabTitle
                      font.family: UserInterface.textFont
                      font.pixelSize: UserInterface.size(root.winW, root.winH, "labelMedium")
                      font.weight: Font.Medium
                      color: Theme.muted
                      Layout.alignment: Qt.AlignVCenter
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
}
