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
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")

  readonly property int headerActionSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int headerIconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int headerFontSize: UserInterface.size(winW, winH, "bodyMedium")

  readonly property int keyHeight: UserInterface.size(winW, winH, "titleMedium")
  readonly property int keyFontSize: UserInterface.size(winW, winH, "labelLarge")
  readonly property int resetIconSize: UserInterface.size(winW, winH, "bodySmall")

  readonly property var modifierNames: ["Mod", "Ctrl", "Alt", "Shift"]

  property string editingId: ""
  property var draftMods: []
  property string draftKey: ""
  property string feedbackText: ""

  function openEditor(actionId) {
    if (editingId === actionId) {
      closeEditor();
      return;
    }
    const combo = Keybinds.keysFor(actionId);
    const parts = combo.split("+").filter(p => p.length > 0);
    const mods = [];
    let key = "";
    for (let i = 0; i < parts.length; i++) {
      if (modifierNames.indexOf(parts[i]) !== -1)
        mods.push(parts[i]);
      else
        key = parts[i];
    }
    editingId = actionId;
    draftMods = mods;
    draftKey = key;
    feedbackText = "";
  }

  function closeEditor() {
    editingId = "";
    draftMods = [];
    draftKey = "";
    feedbackText = "";
  }

  function toggleModifier(modName) {
    const next = draftMods.slice();
    const idx = next.indexOf(modName);
    if (idx === -1)
      next.push(modName);
    else
      next.splice(idx, 1);
    draftMods = next;
    feedbackText = "";
  }

  function buildDraftCombo() {
    const key = draftKey.trim();
    if (key.length === 0)
      return "";
    const ordered = [];
    for (let i = 0; i < modifierNames.length; i++) {
      if (draftMods.indexOf(modifierNames[i]) !== -1)
        ordered.push(modifierNames[i]);
    }
    ordered.push(key);
    return ordered.join("+");
  }

  function saveDraft() {
    if (editingId.length === 0)
      return;
    const combo = buildDraftCombo();
    if (!Keybinds.isValidCombo(combo)) {
      feedbackText = "Select Mod, Ctrl, or Alt with a key (or Print / F1-F12)";
      return;
    }
    const conflict = Keybinds.findConflict(combo, editingId);
    if (conflict) {
      feedbackText = Keybinds.displayKeys(combo) + " is already used by " + conflict.title;
      return;
    }
    SettingsService.setKeybind(editingId, combo);
    closeEditor();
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
          root.closeEditor();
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
          root.closeEditor();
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

              ColumnLayout {
                id: keybindEntry
                required property var modelData

                readonly property string actionId: modelData.id
                readonly property bool isEditing: root.editingId === actionId
                readonly property bool isModified: Keybinds.isModified(actionId)
                readonly property string activeCombo: Keybinds.keysFor(actionId)

                Layout.fillWidth: true
                spacing: root.sectionSpace

                SettingsRow {
                  winW: root.winW
                  winH: root.winH
                  icon: keybindEntry.modelData.icon
                  title: keybindEntry.modelData.title
                  subtitle: keybindEntry.modelData.subtitle

                  IconButton {
                    visible: keybindEntry.isModified && !keybindEntry.isEditing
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
                    onClicked: SettingsService.resetKeybind(keybindEntry.actionId)
                  }

                  Rectangle {
                    implicitWidth: keyLabel.implicitWidth + root.sectionSpace * 2
                    Layout.preferredHeight: root.keyHeight
                    radius: UserInterface.baseRadius
                    color: keybindEntry.isEditing ? Theme.primary : Theme.overlay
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
                      surfaceColor: keybindEntry.isEditing ? Qt.lighter(Theme.primary, 1.12) : Theme.subtle
                      hovered: keyMouse.containsMouse
                      pressed: keyMouse.pressed
                      pressedScale: 1.0
                    }

                    Text {
                      id: keyLabel
                      anchors.centerIn: parent
                      text: Keybinds.displayKeys(keybindEntry.activeCombo)
                      font.family: UserInterface.textFont
                      font.pixelSize: root.keyFontSize
                      font.weight: Font.DemiBold
                      color: keybindEntry.isEditing ? Theme.background : Theme.text
                    }

                    Ripple {
                      id: keyRipple
                      cornerRadius: parent.radius
                      rippleColor: keybindEntry.isEditing ? Theme.background : Theme.primary
                    }

                    MouseArea {
                      id: keyMouse
                      anchors.fill: parent
                      hoverEnabled: true
                      cursorShape: Qt.PointingHandCursor
                      onPressed: mouse => keyRipple.trigger(mouse.x, mouse.y)
                      onClicked: root.openEditor(keybindEntry.actionId)
                    }
                  }
                }

                Rectangle {
                  visible: keybindEntry.isEditing
                  Layout.fillWidth: true
                  implicitHeight: editorColumn.implicitHeight + root.sectionSpace * 2
                  radius: UserInterface.baseRadius
                  color: Theme.overlay

                  ColumnLayout {
                    id: editorColumn
                    anchors {
                      fill: parent
                      margins: root.sectionSpace
                    }
                    spacing: root.sectionSpace

                    RowLayout {
                      Layout.fillWidth: true
                      spacing: Math.max(2, root.gutterSpace)

                      Repeater {
                        model: root.modifierNames

                        Rectangle {
                          id: modPill
                          required property string modelData
                          required property int index

                          readonly property bool active: root.draftMods.indexOf(modelData) !== -1
                          readonly property bool isFirst: index === 0
                          readonly property bool isLast: index === root.modifierNames.length - 1

                          Layout.fillWidth: true
                          Layout.preferredHeight: root.keyHeight
                          topLeftRadius: active || isFirst ? UserInterface.baseRadius : UserInterface.innerRadius
                          bottomLeftRadius: active || isFirst ? UserInterface.baseRadius : UserInterface.innerRadius
                          topRightRadius: active || isLast ? UserInterface.baseRadius : UserInterface.innerRadius
                          bottomRightRadius: active || isLast ? UserInterface.baseRadius : UserInterface.innerRadius
                          color: active ? Theme.primary : Theme.subtle
                          clip: true
                          scale: modMouse.pressed ? 0.96 : 1.0

                          Behavior on topLeftRadius {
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

                          Behavior on topRightRadius {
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

                          Behavior on scale {
                            NumberAnimation {
                              duration: Motion.durationMicro
                              easing.type: Easing.OutCubic
                            }
                          }

                          HoverPlate {
                            plateTopLeftRadius: modPill.topLeftRadius
                            plateBottomLeftRadius: modPill.bottomLeftRadius
                            plateTopRightRadius: modPill.topRightRadius
                            plateBottomRightRadius: modPill.bottomRightRadius
                            surfaceColor: modPill.active ? Qt.lighter(Theme.primary, 1.12) : Qt.rgba(Theme.muted.r, Theme.muted.g, Theme.muted.b, 0.35)
                            hovered: modMouse.containsMouse
                            pressed: modMouse.pressed
                            pressedScale: 1.0
                          }

                          Text {
                            anchors.centerIn: parent
                            text: modPill.modelData
                            font.family: UserInterface.textFont
                            font.pixelSize: root.keyFontSize
                            font.weight: modPill.active ? Font.Bold : Font.Medium
                            color: modPill.active ? Theme.background : Theme.text
                          }

                          MouseArea {
                            id: modMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.toggleModifier(modPill.modelData)
                          }
                        }
                      }
                    }

                    RowLayout {
                      Layout.fillWidth: true
                      spacing: root.sectionSpace

                      Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: root.keyHeight
                        radius: UserInterface.baseRadius
                        color: keyInput.activeFocus ? Qt.rgba(Theme.muted.r, Theme.muted.g, Theme.muted.b, 0.35) : Theme.subtle

                        TextInput {
                          id: keyInput
                          anchors {
                            fill: parent
                            leftMargin: root.sectionSpace
                            rightMargin: root.sectionSpace
                          }
                          verticalAlignment: TextInput.AlignVCenter
                          font.family: UserInterface.textFont
                          font.pixelSize: root.keyFontSize
                          font.weight: Font.DemiBold
                          color: Theme.text
                          selectionColor: Theme.primary
                          selectedTextColor: Theme.background
                          selectByMouse: true
                          clip: true
                          text: root.draftKey

                          Text {
                            anchors.fill: parent
                            verticalAlignment: TextInput.AlignVCenter
                            text: "Press a key (e.g. L, F5, Print)..."
                            font: keyInput.font
                            color: Theme.text
                            opacity: 0.65
                            visible: keyInput.text.length === 0
                          }

                          Keys.onPressed: event => {
                            if (event.key === Qt.Key_Escape) {
                              root.closeEditor();
                              event.accepted = true;
                              return;
                            }
                            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                              root.saveDraft();
                              event.accepted = true;
                              return;
                            }
                            const mapped = Keybinds.keyName(event.key);
                            if (mapped.length > 0 && !(event.modifiers & (Qt.MetaModifier | Qt.ControlModifier | Qt.AltModifier))) {
                              root.draftKey = mapped;
                              root.feedbackText = "";
                              event.accepted = true;
                            }
                          }
                        }
                      }

                      Rectangle {
                        implicitWidth: cancelLabel.implicitWidth + root.sectionSpace * 2.5
                        Layout.preferredHeight: root.keyHeight
                        radius: UserInterface.baseRadius
                        color: Theme.subtle
                        scale: cancelMouse.pressed ? 0.96 : 1.0

                        Behavior on scale {
                          NumberAnimation {
                            duration: Motion.durationMicro
                            easing.type: Easing.OutCubic
                          }
                        }

                        HoverPlate {
                          radius: parent.radius
                          surfaceColor: Qt.rgba(Theme.muted.r, Theme.muted.g, Theme.muted.b, 0.35)
                          hovered: cancelMouse.containsMouse
                          pressed: cancelMouse.pressed
                          pressedScale: 1.0
                        }

                        Text {
                          id: cancelLabel
                          anchors.centerIn: parent
                          text: "Cancel"
                          font.family: UserInterface.textFont
                          font.pixelSize: root.keyFontSize
                          font.weight: Font.Medium
                          color: Theme.text
                        }

                        MouseArea {
                          id: cancelMouse
                          anchors.fill: parent
                          hoverEnabled: true
                          cursorShape: Qt.PointingHandCursor
                          onClicked: root.closeEditor()
                        }
                      }

                      Rectangle {
                        implicitWidth: saveLabel.implicitWidth + root.sectionSpace * 2.5
                        Layout.preferredHeight: root.keyHeight
                        radius: UserInterface.baseRadius
                        color: Theme.primary
                        scale: saveMouse.pressed ? 0.96 : 1.0

                        Behavior on scale {
                          NumberAnimation {
                            duration: Motion.durationMicro
                            easing.type: Easing.OutCubic
                          }
                        }

                        HoverPlate {
                          radius: parent.radius
                          surfaceColor: Qt.lighter(Theme.primary, 1.12)
                          hovered: saveMouse.containsMouse
                          pressed: saveMouse.pressed
                          pressedScale: 1.0
                        }

                        Text {
                          id: saveLabel
                          anchors.centerIn: parent
                          text: "Save"
                          font.family: UserInterface.textFont
                          font.pixelSize: root.keyFontSize
                          font.weight: Font.Bold
                          color: Theme.background
                        }

                        MouseArea {
                          id: saveMouse
                          anchors.fill: parent
                          hoverEnabled: true
                          cursorShape: Qt.PointingHandCursor
                          onClicked: root.saveDraft()
                        }
                      }
                    }

                    RowLayout {
                      Layout.fillWidth: true
                      visible: opacity > 0.01
                      opacity: root.feedbackText.length > 0 ? 1.0 : 0.0
                      spacing: root.gutterSpace * 2

                      Behavior on opacity {
                        NumberAnimation {
                          duration: Motion.durationShort
                          easing.type: Easing.OutCubic
                        }
                      }

                      Text {
                        text: "warning"
                        font.family: UserInterface.iconFont
                        font.pixelSize: root.keyFontSize + 2
                        color: Theme.error
                        verticalAlignment: Text.AlignVCenter
                      }

                      Text {
                        Layout.fillWidth: true
                        text: root.feedbackText
                        font.family: UserInterface.textFont
                        font.pixelSize: root.keyFontSize
                        font.weight: Font.Medium
                        color: Theme.error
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
      }
    }
  }
}
