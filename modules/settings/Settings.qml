pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.configs
import qs.components

Scope {
  id: settingsScope

  // qmllint disable uncreatable-type
  PanelWindow {
    id: settingsWindow
    visible: SettingsService.isOpen || cardOpacityAnim.running || cardScaleAnim.running || backdropFadeAnim.running

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "wisp-settings"
    WlrLayershell.keyboardFocus: SettingsService.isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }

    color: "transparent"

    readonly property int settingsWidth: UserInterface.settingsWidth(settingsWindow.width, settingsWindow.height)
    readonly property int settingsHeight: UserInterface.settingsHeight(settingsWindow.width, settingsWindow.height)
    readonly property int layoutSpace: UserInterface.layoutSpacing(settingsWindow.width, settingsWindow.height)
    readonly property int sectionGap: UserInterface.sectionGap(settingsWindow.width, settingsWindow.height)
    readonly property int gutter: UserInterface.gutterSize(settingsWindow.width, settingsWindow.height)

    property int activeTab: 0
    property int pendingTab: 0
    readonly property int tabShiftPx: Math.max(8, Math.round(settingsWindow.sectionGap * 1.25))

    readonly property var tabs: [
      {
        id: "appearance",
        title: "Appearance",
        icon: "palette",
        source: Qt.resolvedUrl("AppearanceTab.qml")
      },
      {
        id: "niri",
        title: "Niri",
        icon: "view_quilt",
        source: Qt.resolvedUrl("NiriTab.qml")
      }
    ]

    function selectTab(nextIndex) {
      if (nextIndex < 0 || nextIndex >= tabs.length)
        return;

      if (!SettingsService.isOpen || !tabLoader.item) {
        activeTab = nextIndex;
        pendingTab = nextIndex;
        tabContentWrapper.opacity = 1.0;
        tabContentWrapper.x = 0;
        return;
      }

      if (nextIndex === activeTab && !tabSwapAnim.running)
        return;

      pendingTab = nextIndex;
      tabSwapAnim.restart();
    }

    onActiveTabChanged: {
      if (pendingTab !== activeTab) {
        pendingTab = activeTab;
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
          to: -settingsWindow.tabShiftPx
          duration: Math.round(Motion.durationMicro * 0.85)
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.standardAccel
        }
      }

      ScriptAction {
        script: {
          settingsWindow.activeTab = settingsWindow.pendingTab;
          tabContentWrapper.x = settingsWindow.tabShiftPx;
        }
      }

      ParallelAnimation {
        NumberAnimation {
          target: tabContentWrapper
          property: "opacity"
          to: 1.0
          duration: Motion.durationShort
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveEffects
        }
        NumberAnimation {
          target: tabContentWrapper
          property: "x"
          to: 0
          duration: Motion.durationShort
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.expressiveSpatial
        }
      }
    }

    Rectangle {
      id: settingsBackdrop
      anchors.fill: parent
      color: Theme.background
      opacity: SettingsService.isOpen ? 0.45 : 0.0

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
        onClicked: SettingsService.close()
      }
    }

    Rectangle {
      id: settingsCard
      anchors.centerIn: parent
      width: settingsWindow.settingsWidth
      height: settingsWindow.settingsHeight
      radius: UserInterface.baseRadius
      color: Theme.background
      clip: true
      opacity: SettingsService.isOpen ? 1.0 : 0.0
      scale: SettingsService.isOpen ? 1.0 : 0.95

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

      RowLayout {
        id: settingsBody
        anchors {
          fill: parent
          margins: settingsWindow.layoutSpace
        }
        spacing: settingsWindow.layoutSpace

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
            spacing: settingsWindow.sectionGap

            Text {
              id: sidebarTitle
              Layout.fillWidth: true
              text: "Settings"
              font.family: UserInterface.textFont
              font.pixelSize: UserInterface.fontSize(settingsWindow.width, settingsWindow.height, "title")
              font.weight: Font.DemiBold
              color: Theme.text
            }

            Repeater {
              id: tabRepeater
              model: settingsWindow.tabs

              delegate: Rectangle {
                id: tabItem
                required property var modelData
                required property int index

                readonly property bool selected: index === settingsWindow.pendingTab
                readonly property bool hovered: tabMouse.containsMouse
                readonly property color targetFg: selected ? Theme.background : Theme.text

                Layout.fillWidth: true
                Layout.preferredHeight: UserInterface.controlSize(settingsWindow.width, settingsWindow.height, "nav")
                radius: UserInterface.baseRadius
                color: "transparent"
                scale: tabMouse.pressed ? 0.985 : 1.0

                Behavior on scale {
                  NumberAnimation {
                    id: tabScaleAnim
                    duration: Motion.durationMicro
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Motion.expressiveSpatial
                  }
                }

                HoverPlate {
                  id: tabHoverPlate
                  surfaceColor: Theme.surface
                  hovered: tabItem.hovered && !tabItem.selected
                  pressed: tabMouse.pressed && !tabItem.selected
                  pressedScale: 1.0
                }

                Rectangle {
                  id: activePill
                  anchors.fill: parent
                  radius: parent.radius
                  color: Theme.primary
                  opacity: tabItem.selected ? 1.0 : 0.0

                  Behavior on opacity {
                    NumberAnimation {
                      duration: Motion.durationShort
                      easing.type: Easing.Bezier
                      easing.bezierCurve: Motion.expressiveEffects
                    }
                  }
                }

                RowLayout {
                  anchors {
                    fill: parent
                    leftMargin: settingsWindow.layoutSpace
                    rightMargin: settingsWindow.layoutSpace
                  }
                  spacing: settingsWindow.sectionGap

                  Text {
                    text: tabItem.modelData.icon
                    font.family: UserInterface.iconFont
                    font.pixelSize: UserInterface.iconSize(settingsWindow.width, settingsWindow.height, "featured")
                    color: tabItem.targetFg
                  }

                  Text {
                    Layout.fillWidth: true
                    text: tabItem.modelData.title
                    elide: Text.ElideRight
                    font.family: UserInterface.textFont
                    font.pixelSize: UserInterface.fontSize(settingsWindow.width, settingsWindow.height, "subtitle")
                    font.weight: Font.DemiBold
                    color: tabItem.targetFg
                  }
                }

                Ripple {
                  id: tabRipple
                  cornerRadius: parent.radius
                  rippleColor: tabItem.selected ? Theme.background : Theme.primary
                }

                MouseArea {
                  id: tabMouse
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onPressed: mouse => tabRipple.trigger(mouse.x, mouse.y)
                  onClicked: settingsWindow.selectTab(tabItem.index)
                }
              }
            }

            Item {
              Layout.fillHeight: true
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
              active: SettingsService.isOpen
              source: settingsWindow.tabs[settingsWindow.activeTab].source
              onLoaded: {
                if (item) {
                  item.winW = Qt.binding(() => settingsWindow.width);
                  item.winH = Qt.binding(() => settingsWindow.height);
                }
              }
            }
          }
        }
      }
    }
  }
}
