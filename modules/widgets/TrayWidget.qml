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

  readonly property int iconPx: UserInterface.size(root.winW, root.winH, "bodyLarge")
  readonly property int slotSize: root.iconPx + Math.max(4, root.gutterSpace)
  readonly property int rowSpacing: Math.max(root.gutterSpace, root.surfaceInset * 2)

  readonly property int itemCount: TrayService.count
  readonly property bool hasItems: TrayService.available

  readonly property int widgetWidth: hasItems ? ((root.slotSize * itemCount) + (root.rowSpacing * Math.max(0, itemCount - 1)) + root.sectionSpace) : 0
  readonly property int widgetHeight: root.iconPx + root.sectionSpace
  readonly property int size: widgetWidth

  interactive: false
  available: hasItems && Config.showTrayWidget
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
    anchorRect: TrayService.menuAnchorRect
    anchorAbove: !WidgetsService.barAtTop
    anchorMargin: UserInterface.overviewInset(root.winW, root.winH, "target") + root.gutterSpace
    cardWidthFor: (w, h) => Math.min(240, Math.max(160, Math.round(w * 0.14)))
    cardHeightFor: (w, h) => 0
    onDismissed: TrayService.closeMenu()
    onPresentedChanged: {
      if (!presented && !TrayService.menuOpen)
        root.displayMenu = null;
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

            Item {
              visible: !menuEntry.isSep
              anchors.fill: parent
              opacity: menuEntry.isEnabled ? 1.0 : 0.45

              HoverPlate {
                radius: Math.max(4, UserInterface.baseRadius - menuContent.gutterPad)
                surfaceColor: Theme.surface
                hovered: menuEntry.isEnabled && entryMouse.containsMouse
                pressed: menuEntry.isEnabled && entryMouse.pressed
              }

              RowLayout {
                anchors.fill: parent
                anchors.leftMargin: menuContent.sectionPad
                anchors.rightMargin: menuContent.sectionPad
                spacing: menuContent.sectionPad

                Image {
                  visible: menuEntry.hasIcon
                  Layout.preferredWidth: menuContent.menuFontPx + 2
                  Layout.preferredHeight: menuContent.menuFontPx + 2
                  source: menuEntry.hasIcon ? menuEntry.modelData.icon : ""
                  sourceSize: Qt.size((menuContent.menuFontPx + 2) * 2, (menuContent.menuFontPx + 2) * 2)
                  fillMode: Image.PreserveAspectFit
                  smooth: true
                  mipmap: true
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

              Ripple {
                id: entryRipple
                cornerRadius: Math.max(4, UserInterface.baseRadius - menuContent.gutterPad)
                rippleColor: Theme.primary
              }

              MouseArea {
                id: entryMouse
                anchors.fill: parent
                enabled: menuEntry.isEnabled
                hoverEnabled: true
                cursorShape: menuEntry.isEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onPressed: mouse => entryRipple.trigger(mouse.x, mouse.y)
                onClicked: TrayService.triggerMenuEntry(menuEntry.modelData)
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

        HoverPlate {
          surfaceColor: Theme.surface
          inset: root.surfaceInset
          hovered: trayMouse.containsMouse || (TrayService.menuOpen && TrayService.activeMenuItem === traySlot.modelData)
          pressed: trayMouse.pressed
          inactiveScale: root.hoverScaleEnabled ? 0.94 : 1.0
        }

        Item {
          id: iconContent
          anchors.fill: parent
          scale: trayMouse.pressed ? 0.92 : (root.hoverScaleEnabled && trayMouse.containsMouse ? 1.08 : 1.0)
          transformOrigin: Item.Center

          Behavior on scale {
            NumberAnimation {
              duration: Motion.durationMedium
              easing.type: Easing.Bezier
              easing.bezierCurve: Motion.expressiveSpatial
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
            smooth: true
            mipmap: true
            fillMode: Image.PreserveAspectFit
            visible: !traySlot.symbolic && status === Image.Ready
          }

          MultiEffect {
            anchors.fill: trayIcon
            source: trayIcon
            visible: traySlot.symbolic && trayIcon.status === Image.Ready
            brightness: 1.0
            colorization: 1.0
            colorizationColor: Theme.text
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
          onPressed: mouse => trayRipple.trigger(mouse.x, mouse.y)
          onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
              TrayService.openMenu(traySlot.modelData, traySlot);
            } else if (mouse.button === Qt.MiddleButton) {
              TrayService.secondaryActivateItem(traySlot.modelData);
            } else {
              TrayService.activateItem(traySlot.modelData, traySlot);
            }
          }
        }
      }
    }
  }
}
