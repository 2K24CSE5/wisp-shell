pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import qs.configs
import qs.services
import qs.components

Widget {
  id: root

  readonly property int sectionSpace: UserInterface.space(root.winW, root.winH, "section")
  readonly property int gutterSpace: UserInterface.space(root.winW, root.winH, "gutter")

  readonly property int iconPx: UserInterface.size(root.winW, root.winH, "bodyMedium")
  readonly property int slotSize: root.iconPx + Math.max(4, root.gutterSpace)
  readonly property int rowSpacing: Math.max(root.gutterSpace, root.surfaceInset * 2)

  readonly property int itemCount: TrayService.count
  readonly property bool hasItems: TrayService.available

  readonly property int widgetWidth: hasItems ? ((root.slotSize * itemCount) + (root.rowSpacing * Math.max(0, itemCount - 1)) + root.sectionSpace) : 0
  readonly property int widgetHeight: root.iconPx + root.sectionSpace
  readonly property int size: widgetWidth

  interactive: false
  available: hasItems
  visible: available && (root.revealed || root.opacity > 0.01)
  width: widgetWidth
  height: widgetHeight
  implicitWidth: widgetWidth
  implicitHeight: widgetHeight

  onVisibleChanged: {
    if (!visible)
      TrayService.closeMenu();
  }

  property var displayMenu: null

  Connections {
    target: TrayService
    function onActiveMenuItemChanged() {
      if (TrayService.activeMenuItem && TrayService.activeMenuItem.menu)
        root.displayMenu = TrayService.activeMenuItem.menu;
    }
  }

  QsMenuOpener {
    id: menuOpener
    menu: trayMenuModal.presented ? root.displayMenu : null
  }

  Modal {
    id: trayMenuModal
    open: TrayService.menuOpen
    namespace: "wisp-tray-menu"
    needsKeyboard: false
    closeOnBackdropClick: true
    closeOnEscape: true
    anchoredToRect: true
    forceAnchor: true
    anchorRect: TrayService.menuAnchorRect
    anchorAbove: !WidgetsService.widgetsAtTop
    cardWidthFor: (w, h) => Math.min(240, Math.max(160, Math.round(w * 0.14)))
    cardHeightFor: (w, h) => 0
    onDismissed: TrayService.closeMenu()
    onPresentedChanged: {
      if (!presented) {
        Qt.callLater(() => {
          if (!trayMenuModal.presented && !TrayService.commitPendingMenu() && !TrayService.menuOpen)
            root.displayMenu = null;
        });
      }
    }

    contentComponent: ColumnLayout {
      id: menuContent
      property real winW: root.winW
      property real winH: root.winH

      readonly property int sectionPad: UserInterface.space(winW, winH, "section")
      readonly property int gutterPad: UserInterface.space(winW, winH, "gutter")
      readonly property int menuFontPx: UserInterface.size(winW, winH, "labelLarge")
      readonly property int rowHeight: UserInterface.size(winW, winH, "titleMedium")

      spacing: Math.max(2, Math.round(gutterPad * 0.5))
      implicitHeight: entriesCol.implicitHeight + (sectionPad * 2)

      ColumnLayout {
        id: entriesCol
        Layout.fillWidth: true
        Layout.topMargin: menuContent.sectionPad
        Layout.leftMargin: menuContent.sectionPad
        Layout.rightMargin: menuContent.sectionPad
        Layout.bottomMargin: menuContent.sectionPad
        spacing: Math.max(2, Math.round(menuContent.gutterPad * 0.5))

        Repeater {
          model: menuOpener.children

          delegate: Item {
            id: menuEntry
            required property var modelData

            readonly property bool isSep: Boolean(modelData && modelData.isSeparator)
            readonly property bool isEnabled: Boolean(modelData && modelData.enabled)
            readonly property bool hasIcon: Boolean(modelData && modelData.icon && modelData.icon.length > 0)

            Layout.fillWidth: true
            Layout.preferredHeight: isSep ? 9 : menuContent.rowHeight

            Rectangle {
              visible: menuEntry.isSep
              anchors.centerIn: parent
              width: parent.width - menuContent.gutterPad * 2
              height: 1
              color: Theme.overlay
              opacity: 0.8
            }

            InteractiveSurface {
              visible: !menuEntry.isSep
              anchors.fill: parent
              opacity: menuEntry.isEnabled ? 1.0 : 0.45
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.surface
              rippleColor: Theme.primary
              interactive: menuEntry.isEnabled
              pressedScale: 0.98
              onClicked: TrayService.triggerMenuEntry(menuEntry.modelData)

              RowLayout {
                anchors.fill: parent
                anchors.leftMargin: menuContent.sectionPad
                anchors.rightMargin: menuContent.sectionPad
                spacing: menuContent.sectionPad

                Image {
                  visible: menuEntry.hasIcon && status !== Image.Error
                  Layout.preferredWidth: menuContent.menuFontPx + 2
                  Layout.preferredHeight: menuContent.menuFontPx + 2
                  source: menuEntry.hasIcon ? menuEntry.modelData.icon : ""
                  sourceSize: Qt.size((menuContent.menuFontPx + 2) * 2, (menuContent.menuFontPx + 2) * 2)
                  fillMode: Image.PreserveAspectFit
                  asynchronous: true
                  smooth: true
                }

                Text {
                  Layout.fillWidth: true
                  text: menuEntry.modelData ? menuEntry.modelData.text : ""
                  font.family: UserInterface.textFont
                  font.pixelSize: menuContent.menuFontPx
                  font.weight: Font.Medium
                  color: Theme.text
                  elide: Text.ElideRight
                  verticalAlignment: Text.AlignVCenter
                }
              }
            }
          }
        }
      }
    }
  }

  Row {
    id: trayRow
    anchors.centerIn: parent
    spacing: root.rowSpacing

    Repeater {
      model: TrayService.items

      delegate: Item {
        id: traySlot
        required property var modelData
        readonly property bool symbolic: TrayService.isSymbolic(modelData)

        width: root.slotSize
        height: root.slotSize

        Rectangle {
          anchors {
            fill: parent
            margins: -root.surfaceInset
          }
          radius: UserInterface.baseRadius
          color: Theme.background
          opacity: WidgetsService.overviewSettled ? 1.0 : 0.0

          Behavior on opacity {
            EffectAnimation {
              duration: Motion.durationShort
            }
          }
        }

        HoverPlate {
          surfaceColor: Theme.surface
          inset: root.surfaceInset
          hovered: trayMouse.containsMouse || (TrayService.menuOpen && TrayService.activeMenuItem === traySlot.modelData)
          pressed: trayMouse.pressed
          inactiveScale: root.overviewOpen ? 0.94 : 1.0
        }

        Item {
          id: iconContent
          anchors.fill: parent
          scale: trayMouse.pressed ? 0.92 : (root.overviewOpen && trayMouse.containsMouse ? 1.08 : 1.0)
          transformOrigin: Item.Center

          Behavior on scale {
            SpatialAnimation {
              duration: Motion.durationMedium
}
          }

          Image {
            id: trayIcon
            anchors.centerIn: parent
            width: root.iconPx
            height: root.iconPx
            source: TrayService.iconSource(traySlot.modelData)
            sourceSize.width: root.iconPx * 2
            sourceSize.height: root.iconPx * 2
            asynchronous: true
            smooth: true
            fillMode: Image.PreserveAspectFit
            visible: status === Image.Ready
            layer.enabled: traySlot.symbolic && status === Image.Ready
            layer.effect: MultiEffect {
              brightness: 1.0
              colorization: 1.0
              colorizationColor: Theme.text
            }
          }

          Text {
            anchors.centerIn: parent
            visible: trayIcon.status !== Image.Ready
            text: "apps"
            font.family: UserInterface.iconFont
            font.pixelSize: root.iconPx
            color: Theme.text
          }
        }

        Ripple {
          id: trayRipple
          anchors {
            fill: parent
            margins: -root.surfaceInset
          }
          cornerRadius: UserInterface.baseRadius
          rippleColor: Theme.primary
        }

        MouseArea {
          id: trayMouse
          anchors {
            fill: parent
            margins: -root.surfaceInset
          }
          acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onEntered: WidgetsService.setPointerOverWidget(true)
          onExited: WidgetsService.setPointerOverWidget(false)
          onEnabledChanged: {
            if (!enabled && containsMouse)
              WidgetsService.setPointerOverWidget(false);
          }
          Component.onDestruction: {
            if (containsMouse)
              WidgetsService.setPointerOverWidget(false);
          }
          onPressed: mouse => {
            trayRipple.trigger(mouse.x, mouse.y);
            if (mouse.button === Qt.RightButton)
              TrayService.openMenu(traySlot.modelData, traySlot);
          }
          onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton)
              TrayService.secondaryActivateItem(traySlot.modelData);
            else if (mouse.button === Qt.LeftButton)
              TrayService.activateItem(traySlot.modelData, traySlot);
          }
        }
      }
    }
  }
}
