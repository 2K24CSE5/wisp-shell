pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.services
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  signal backClicked

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")

  readonly property int headerActionSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int headerIconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int headerFontSize: UserInterface.size(winW, winH, "bodyMedium")

  readonly property int keyHeight: UserInterface.size(winW, winH, "titleMedium")
  readonly property int keyFontSize: UserInterface.size(winW, winH, "labelLarge")
  readonly property int resetIconSize: UserInterface.size(winW, winH, "bodySmall")

  property string recordingId: ""

  function startRecording(actionId) {
    if (recordingId === actionId) {
      recordingId = "";
      return;
    }
    recordingId = actionId;
    keyCaptureItem.forceActiveFocus();
  }

  function stopRecording() {
    recordingId = "";
  }

  Item {
    id: keyCaptureItem
    focus: root.recordingId.length > 0

    Keys.onPressed: event => {
      if (root.recordingId.length === 0)
        return;
      event.accepted = true;
      if (event.key === Qt.Key_Escape) {
        root.stopRecording();
        return;
      }
      const combo = Keybinds.eventToCombo(event);
      if (combo.length > 0) {
        SettingsService.setKeybind(root.recordingId, combo);
        root.stopRecording();
      }
    }
  }

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    RowLayout {
      Layout.fillWidth: true
      spacing: root.sectionSpace

      IconButton {
        Layout.preferredWidth: root.headerActionSize
        Layout.preferredHeight: root.headerActionSize
        winW: root.winW
        winH: root.winH
        icon: "arrow_back"
        buttonSize: root.headerActionSize
        iconSize: root.headerIconSize
        onClicked: {
          root.stopRecording();
          root.backClicked();
        }
      }

      Text {
        Layout.fillWidth: true
        text: "Keybinds"
        font.family: UserInterface.textFont
        font.pixelSize: root.headerFontSize
        font.weight: Font.Bold
        color: Theme.text
        verticalAlignment: Text.AlignVCenter
      }

      IconButton {
        visible: Keybinds.hasAnyOverride()
        Layout.preferredWidth: root.headerActionSize
        Layout.preferredHeight: root.headerActionSize
        winW: root.winW
        winH: root.winH
        icon: "restart_alt"
        buttonSize: root.headerActionSize
        iconSize: root.headerIconSize
        onClicked: {
          root.stopRecording();
          SettingsService.resetAllKeybinds();
        }
      }
    }

    Flickable {
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: pageColumn.implicitHeight
      clip: true

      SmoothScroll {}

      ColumnLayout {
        id: pageColumn
        width: parent.width
        spacing: root.layoutSpace

        Repeater {
          model: Keybinds.groups

          SettingsSection {
            id: groupSection
            required property var modelData

            winW: root.winW
            winH: root.winH
            icon: modelData.icon
            title: modelData.title

            Repeater {
              model: groupSection.modelData.items

              SettingsRow {
                id: keybindRow
                required property var modelData

                readonly property string actionId: modelData.id
                readonly property bool isRecording: root.recordingId === actionId
                readonly property bool isModified: Keybinds.isModified(actionId)
                readonly property string activeCombo: Keybinds.keysFor(actionId)

                winW: root.winW
                winH: root.winH
                icon: modelData.icon
                title: modelData.title
                subtitle: modelData.subtitle

                IconButton {
                  visible: keybindRow.isModified && !keybindRow.isRecording
                  Layout.preferredWidth: root.keyHeight
                  Layout.preferredHeight: root.keyHeight
                  winW: root.winW
                  winH: root.winH
                  icon: "restart_alt"
                  buttonSize: root.keyHeight
                  iconSize: root.resetIconSize
                  backgroundColor: Theme.overlay
                  hoverColor: Theme.subtle
                  iconColor: Theme.muted
                  hoverIconColor: Theme.text
                  onClicked: SettingsService.resetKeybind(keybindRow.actionId)
                }

                Rectangle {
                  implicitWidth: keyLabel.implicitWidth + root.sectionSpace * 2
                  Layout.preferredHeight: root.keyHeight
                  radius: UserInterface.baseRadius
                  color: keybindRow.isRecording ? Theme.primary : Theme.overlay
                  clip: true
                  scale: keyMouse.pressed ? 0.96 : 1.0

                  Behavior on scale {
                    NumberAnimation {
                      duration: Motion.durationMicro
                      easing.type: Easing.OutCubic
                    }
                  }

                  HoverPlate {
                    radius: parent.radius
                    surfaceColor: keybindRow.isRecording ? Qt.lighter(Theme.primary, 1.12) : Theme.subtle
                    hovered: keyMouse.containsMouse
                    pressed: keyMouse.pressed
                    pressedScale: 1.0
                  }

                  Text {
                    id: keyLabel
                    anchors.centerIn: parent
                    text: keybindRow.isRecording ? "Press keys..." : Keybinds.displayKeys(keybindRow.activeCombo)
                    font.family: UserInterface.textFont
                    font.pixelSize: root.keyFontSize
                    font.weight: Font.DemiBold
                    color: keybindRow.isRecording ? Theme.background : Theme.text
                  }

                  Ripple {
                    id: keyRipple
                    cornerRadius: parent.radius
                    rippleColor: keybindRow.isRecording ? Theme.background : Theme.primary
                  }

                  MouseArea {
                    id: keyMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPressed: mouse => keyRipple.trigger(mouse.x, mouse.y)
                    onClicked: root.startRecording(keybindRow.actionId)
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
