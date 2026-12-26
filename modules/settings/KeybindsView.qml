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
  readonly property int actionIconSize: UserInterface.size(winW, winH, "bodySmall")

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
      feedbackText = "Use Mod, Ctrl, or Alt with a key";
      return;
    }
    const conflict = Keybinds.findConflict(combo, editingId);
    if (conflict) {
      feedbackText = Keybinds.displayKeys(combo) + " used by " + conflict.title;
      return;
    }
    SettingsService.setKeybind(editingId, combo);
    closeEditor();
  }

  function keycapParts(combo): var {
    return Keybinds.displayKeys(combo).split(" + ").filter(p => p.length > 0);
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
                readonly property var parts: root.keycapParts(Keybinds.keysFor(actionId))

                Layout.fillWidth: true
                spacing: 0

                SettingsRow {
                  winW: root.winW
                  winH: root.winH
                  icon: keybindEntry.modelData.icon
                  title: keybindEntry.modelData.title
                  subtitle: keybindEntry.isEditing && root.feedbackText.length > 0 ? root.feedbackText : keybindEntry.modelData.subtitle
                  subtitleColor: keybindEntry.isEditing && root.feedbackText.length > 0 ? Theme.error : Theme.muted

                  IconButton {
                    visible: keybindEntry.isModified
                    Layout.preferredWidth: root.keyHeight
                    Layout.preferredHeight: root.keyHeight
                    winW: root.winW
                    winH: root.winH
                    icon: "restart_alt"
                    buttonSize: root.keyHeight
                    iconSize: root.actionIconSize
                    backgroundColor: Theme.overlay
                    hoverColor: Theme.subtle
                    iconColor: Theme.muted
                    hoverIconColor: Theme.text
                    onClicked: SettingsService.resetKeybind(keybindEntry.actionId)
                  }

                  Item {
                    implicitWidth: capsRow.implicitWidth
                    implicitHeight: root.keyHeight
                    scale: capsMouse.pressed ? 0.95 : 1.0

                    Behavior on scale {
                      NumberAnimation {
                        duration: Motion.durationMicro
                        easing.type: Easing.OutCubic
                      }
                    }

                    RowLayout {
                      id: capsRow
                      anchors.fill: parent
                      spacing: Math.max(2, root.gutterSpace)

                      Repeater {
                        model: keybindEntry.parts

                        Rectangle {
                          required property string modelData
                          required property int index

                          readonly property bool isFirst: index === 0
                          readonly property bool isLast: index === keybindEntry.parts.length - 1

                          implicitWidth: capLabel.implicitWidth + root.sectionSpace * 2
                          Layout.preferredHeight: root.keyHeight
                          topLeftRadius: isFirst ? UserInterface.baseRadius : UserInterface.innerRadius
                          bottomLeftRadius: isFirst ? UserInterface.baseRadius : UserInterface.innerRadius
                          topRightRadius: isLast ? UserInterface.baseRadius : UserInterface.innerRadius
                          bottomRightRadius: isLast ? UserInterface.baseRadius : UserInterface.innerRadius
                          color: keybindEntry.isEditing ? Theme.primary : (capsMouse.containsMouse ? Theme.subtle : Theme.overlay)

                          Text {
                            id: capLabel
                            anchors.centerIn: parent
                            text: modelData
                            font.family: UserInterface.textFont
                            font.pixelSize: root.keyFontSize
                            font.weight: Font.DemiBold
                            color: keybindEntry.isEditing ? Theme.background : Theme.text
                          }
                        }
                      }
                    }

                    Ripple {
                      id: capsRipple
                      cornerRadius: UserInterface.baseRadius
                      rippleColor: keybindEntry.isEditing ? Theme.background : Theme.primary
                    }

                    MouseArea {
                      id: capsMouse
                      anchors.fill: parent
                      hoverEnabled: true
                      cursorShape: Qt.PointingHandCursor
                      onPressed: mouse => capsRipple.trigger(mouse.x, mouse.y)
                      onClicked: root.openEditor(keybindEntry.actionId)
                    }
                  }
                }

                Item {
                  id: accordionSlot
                  property real reveal: keybindEntry.isEditing ? 1.0 : 0.0

                  visible: reveal > 0.001
                  Layout.fillWidth: true
                  Layout.preferredHeight: accordionInner.implicitHeight * reveal
                  Layout.topMargin: root.gutterSpace * reveal
                  opacity: reveal
                  clip: true

                  Behavior on reveal {
                    NumberAnimation {
                      duration: Motion.durationShort
                      easing.type: Easing.OutCubic
                    }
                  }

                  RowLayout {
                    id: accordionInner
                    anchors {
                      left: parent.left
                      right: parent.right
                      top: parent.top
                    }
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
                        color: active ? Theme.primary : Theme.overlay
                        clip: true
                        scale: modMouse.pressed ? 0.94 : 1.0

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
                          surfaceColor: modPill.active ? Qt.lighter(Theme.primary, 1.12) : Theme.subtle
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

                        Ripple {
                          id: modRipple
                          topLeftRadius: modPill.topLeftRadius
                          bottomLeftRadius: modPill.bottomLeftRadius
                          topRightRadius: modPill.topRightRadius
                          bottomRightRadius: modPill.bottomRightRadius
                          rippleColor: modPill.active ? Theme.background : Theme.primary
                        }

                        MouseArea {
                          id: modMouse
                          anchors.fill: parent
                          enabled: keybindEntry.isEditing
                          hoverEnabled: true
                          cursorShape: Qt.PointingHandCursor
                          onPressed: mouse => modRipple.trigger(mouse.x, mouse.y)
                          onClicked: root.toggleModifier(modPill.modelData)
                        }
                      }
                    }

                    Text {
                      text: "+"
                      font.family: UserInterface.textFont
                      font.pixelSize: root.keyFontSize
                      font.weight: Font.Bold
                      color: Theme.muted
                      verticalAlignment: Text.AlignVCenter
                      Layout.leftMargin: root.gutterSpace
                      Layout.rightMargin: root.gutterSpace
                    }

                    Rectangle {
                      Layout.preferredWidth: Math.max(root.keyHeight * 1.9, keyInputMetrics.advanceWidth + root.sectionSpace * 2)
                      Layout.preferredHeight: root.keyHeight
                      radius: UserInterface.baseRadius
                      color: keyInput.activeFocus ? Theme.subtle : Theme.overlay

                      TextMetrics {
                        id: keyInputMetrics
                        font.family: UserInterface.textFont
                        font.pixelSize: root.keyFontSize
                        font.weight: Font.DemiBold
                        text: root.draftKey
                      }

                      TextInput {
                        id: keyInput
                        anchors.fill: parent
                        enabled: keybindEntry.isEditing
                        horizontalAlignment: TextInput.AlignHCenter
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

                        onEnabledChanged: {
                          if (enabled)
                            Qt.callLater(() => keyInput.forceActiveFocus());
                        }

                        Text {
                          anchors.fill: parent
                          horizontalAlignment: Text.AlignHCenter
                          verticalAlignment: Text.AlignVCenter
                          text: "Key"
                          font: keyInput.font
                          color: Theme.muted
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

                    IconButton {
                      Layout.preferredWidth: root.keyHeight
                      Layout.preferredHeight: root.keyHeight
                      Layout.leftMargin: root.gutterSpace
                      winW: root.winW
                      winH: root.winH
                      icon: "check"
                      buttonSize: root.keyHeight
                      iconSize: root.actionIconSize
                      active: true
                      onClicked: root.saveDraft()
                    }

                    IconButton {
                      Layout.preferredWidth: root.keyHeight
                      Layout.preferredHeight: root.keyHeight
                      winW: root.winW
                      winH: root.winH
                      icon: "close"
                      buttonSize: root.keyHeight
                      iconSize: root.actionIconSize
                      backgroundColor: Theme.overlay
                      hoverColor: Theme.subtle
                      iconColor: Theme.muted
                      hoverIconColor: Theme.text
                      onClicked: root.closeEditor()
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
