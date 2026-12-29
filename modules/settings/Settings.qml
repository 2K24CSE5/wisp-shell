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
  anchoredToRect: SettingsService.anchorRect.width > 0
  anchorRect: SettingsService.anchorRect
  anchorAbove: WidgetsService.widgetsAtTop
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

          Text {
            id: sidebarTitle
            Layout.fillWidth: true
            text: "Settings"
            font.family: UserInterface.textFont
            font.pixelSize: root.sidebarTitleFontSize
            font.weight: Font.DemiBold
            color: Theme.text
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
      }
    }
    }
  }
}
