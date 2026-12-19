pragma ComponentBehavior: Bound
import Quickshell
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.configs

Modal {
  namespace: "wisp-settings"
  open: SettingsService.isOpen
  cardWidthFor: (w, h) => UserInterface.settingsWidth(w, h)
  cardHeightFor: (w, h) => UserInterface.settingsHeight(w, h)

  onDismissed: SettingsService.close()

  Item {
    id: root

    property real winW: 0
    property real winH: 0

    readonly property int layoutSpace: UserInterface.layoutSpacing(winW, winH)
    readonly property int sectionGap: UserInterface.sectionGap(winW, winH)
    readonly property int gutter: UserInterface.gutterSize(winW, winH)

    property int activeTab: 0
    property int pendingTab: 0
    readonly property int tabShiftPx: Math.max(8, Math.round(root.sectionGap * 1.25))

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

      if (!tabLoader.item) {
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
          to: -root.tabShiftPx
          duration: Math.round(Motion.durationMicro * 0.85)
          easing.type: Easing.Bezier
          easing.bezierCurve: Motion.standardAccel
        }
      }

      ScriptAction {
        script: {
          root.activeTab = root.pendingTab;
          tabContentWrapper.x = root.tabShiftPx;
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
          spacing: root.sectionGap

          Text {
            id: sidebarTitle
            Layout.fillWidth: true
            text: "Settings"
            font.family: UserInterface.textFont
            font.pixelSize: UserInterface.fontSize(root.winW, root.winH, "title")
            font.weight: Font.DemiBold
            color: Theme.text
          }

          Repeater {
            id: tabRepeater
            model: root.tabs

            delegate: Rectangle {
              id: tabItem
              required property var modelData
              required property int index

              readonly property bool selected: index === root.pendingTab
              readonly property bool hovered: tabMouse.containsMouse
              readonly property color targetFg: selected ? Theme.background : Theme.text

              Layout.fillWidth: true
              Layout.preferredHeight: UserInterface.controlSize(root.winW, root.winH, "nav")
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
                  leftMargin: root.layoutSpace
                  rightMargin: root.layoutSpace
                }
                spacing: root.sectionGap

                Text {
                  text: tabItem.modelData.icon
                  font.family: UserInterface.iconFont
                  font.pixelSize: UserInterface.iconSize(root.winW, root.winH, "featured")
                  color: tabItem.targetFg
                }

                Text {
                  Layout.fillWidth: true
                  text: tabItem.modelData.title
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: UserInterface.fontSize(root.winW, root.winH, "subtitle")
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
                onClicked: root.selectTab(tabItem.index)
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
            active: true
            source: root.tabs[root.activeTab].source
            onLoaded: {
              if (item) {
                item.winW = Qt.binding(() => root.winW);
                item.winH = Qt.binding(() => root.winH);
              }
            }
          }
        }
      }
    }
  }
}
