pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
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
  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int actionButtonSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int actionIconSize: UserInterface.size(winW, winH, "bodyMedium")
  readonly property int labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")

  property string editingId: ""

  Component.onCompleted: StartupAppsService.refreshXdg()
  Component.onDestruction: StartupAppsService.appSearchQuery = ""

  function startEdit(entry: var): void {
    if (!entry || entry.source !== "niri")
      return;
    editingId = String(entry.rawId || "");
    nameInput.text = String(entry.rawName || "");
    commandInput.text = String(entry.rawCommand || "");
    StartupAppsService.errorText = "";
    commandInput.forceActiveFocus();
  }

  function cancelEdit(): void {
    editingId = "";
    nameInput.text = "";
    commandInput.text = "";
    StartupAppsService.errorText = "";
  }

  function submitCommand(): void {
    const ok = editingId.length > 0
      ? StartupAppsService.updateApp(editingId, commandInput.text, nameInput.text)
      : StartupAppsService.addApp(commandInput.text, nameInput.text);
    if (ok) {
      editingId = "";
      nameInput.text = "";
      commandInput.text = "";
    }
  }

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: "Startup Apps"
      onBackClicked: root.backClicked()

      IconButton {
        Layout.preferredWidth: root.actionButtonSize
        Layout.preferredHeight: root.actionButtonSize
        winW: root.winW
        winH: root.winH
        icon: "refresh"
        buttonSize: root.actionButtonSize
        iconSize: root.actionIconSize
        backgroundColor: Theme.surfaceBackdrop
        loading: StartupAppsService.loadingXdg
        onClicked: StartupAppsService.refreshXdg()
      }
    }

    Flickable {
      id: startupFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: pageCol.implicitHeight
      clip: true

      SmoothScroll {
        view: startupFlick
      }

      ColumnLayout {
        id: pageCol
        width: startupFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: root.editingId.length > 0 ? "edit" : "add_circle"
          title: root.editingId.length > 0 ? "Edit Command" : "Add Command"

          RowLayout {
            Layout.fillWidth: true
            spacing: Math.max(2, root.gutterSpace)

            Rectangle {
              Layout.preferredWidth: Math.round(pageCol.width * 0.34)
              Layout.preferredHeight: root.actionButtonSize
              topLeftRadius: UserInterface.baseRadius
              bottomLeftRadius: UserInterface.baseRadius
              topRightRadius: UserInterface.innerRadius
              bottomRightRadius: UserInterface.innerRadius
              color: Theme.overlayBackdrop

              MouseArea {
                anchors.fill: parent
                cursorShape: Qt.IBeamCursor
                onPressed: mouse => {
                  nameInput.forceActiveFocus();
                  mouse.accepted = false;
                }
              }

              TextInput {
                id: nameInput
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                verticalAlignment: TextInput.AlignVCenter
                font.family: UserInterface.textFont
                font.pixelSize: root.labelFontSize
                color: Theme.text
                selectionColor: Theme.primary
                selectedTextColor: Theme.background
                clip: true
                onAccepted: commandInput.forceActiveFocus()
                Keys.onEscapePressed: event => {
                  if (root.editingId.length > 0) {
                    event.accepted = true;
                    root.cancelEdit();
                  }
                }

                Text {
                  anchors.fill: parent
                  verticalAlignment: TextInput.AlignVCenter
                  text: "Name (optional)"
                  font: nameInput.font
                  color: Theme.muted
                  visible: nameInput.text.length === 0
                }
              }
            }

            Rectangle {
              Layout.fillWidth: true
              Layout.preferredHeight: root.actionButtonSize
              radius: UserInterface.innerRadius
              color: Theme.overlayBackdrop

              MouseArea {
                anchors.fill: parent
                cursorShape: Qt.IBeamCursor
                onPressed: mouse => {
                  commandInput.forceActiveFocus();
                  mouse.accepted = false;
                }
              }

              TextInput {
                id: commandInput
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                verticalAlignment: TextInput.AlignVCenter
                font.family: UserInterface.textFont
                font.pixelSize: root.labelFontSize
                color: Theme.text
                selectionColor: Theme.primary
                selectedTextColor: Theme.background
                clip: true
                onTextEdited: {
                  if (StartupAppsService.errorText.length > 0)
                    StartupAppsService.errorText = "";
                }
                onAccepted: root.submitCommand()
                Keys.onEscapePressed: event => {
                  if (root.editingId.length > 0) {
                    event.accepted = true;
                    root.cancelEdit();
                  }
                }

                Text {
                  anchors.fill: parent
                  verticalAlignment: TextInput.AlignVCenter
                  text: "Command (e.g. vesktop)"
                  font: commandInput.font
                  color: Theme.muted
                  visible: commandInput.text.length === 0
                }
              }
            }

            IconButton {
              id: cancelEditBtn
              readonly property bool shown: root.editingId.length > 0
              Layout.preferredWidth: shown ? root.actionButtonSize : 0
              Layout.preferredHeight: root.actionButtonSize
              visible: Layout.preferredWidth > 1
              opacity: shown ? 1.0 : 0.0
              winW: root.winW
              winH: root.winH
              icon: "close"
              buttonSize: root.actionButtonSize
              iconSize: root.actionIconSize
              topLeftRadius: UserInterface.innerRadius
              bottomLeftRadius: UserInterface.innerRadius
              topRightRadius: UserInterface.innerRadius
              bottomRightRadius: UserInterface.innerRadius
              backgroundColor: Theme.overlayBackdrop
              inactiveHoverColor: Theme.subtleTint
              onClicked: root.cancelEdit()

              Behavior on Layout.preferredWidth {
                SpatialAnimation {
                  duration: Motion.durationShort
                }
              }

              Behavior on opacity {
                EffectAnimation {
                  duration: Motion.durationMicro
                }
              }
            }

            IconButton {
              Layout.preferredWidth: root.actionButtonSize
              Layout.preferredHeight: root.actionButtonSize
              winW: root.winW
              winH: root.winH
              icon: root.editingId.length > 0 ? "check" : "add"
              buttonSize: root.actionButtonSize
              iconSize: root.actionIconSize
              topLeftRadius: UserInterface.innerRadius
              bottomLeftRadius: UserInterface.innerRadius
              topRightRadius: UserInterface.baseRadius
              bottomRightRadius: UserInterface.baseRadius
              backgroundColor: root.editingId.length > 0 ? Theme.primaryBackdrop : Theme.overlayBackdrop
              iconColor: root.editingId.length > 0 ? Theme.background : Theme.text
              inactiveHoverColor: Theme.subtleTint
              interactive: commandInput.text.trim().length > 0
              opacity: commandInput.text.trim().length > 0 ? 1.0 : 0.45
              onClicked: root.submitCommand()

              Behavior on backgroundColor {
                ColorAnimation {
                  duration: Motion.durationShort
                }
              }

              Behavior on iconColor {
                ColorAnimation {
                  duration: Motion.durationShort
                }
              }

              Behavior on opacity {
                EffectAnimation {
                  duration: Motion.durationMicro
                }
              }
            }
          }

          Text {
            visible: StartupAppsService.errorText.length > 0
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            text: StartupAppsService.errorText
            font.family: UserInterface.textFont
            font.pixelSize: root.subLabelFontSize
            color: Theme.error
          }
        }

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "rocket_launch"
          title: "Startup Apps"

          EmptyState {
            visible: StartupAppsService.allEntries.length === 0
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            icon: "rocket_launch"
            title: "No startup apps added"
            titleSize: root.labelFontSize
            titleColor: Theme.muted
          }

          AnimatedListView {
            id: startupList
            visible: StartupAppsService.allEntries.length > 0
            animationsEnabled: SettingsService.isOpen
            Layout.fillWidth: true
            Layout.preferredHeight: contentHeight
            interactive: false
            clip: false
            spacing: root.gutterSpace
            model: ScriptModel {
              values: StartupAppsService.allEntries
              objectProp: "id"
            }

            delegate: SettingsRow {
              id: entryRow
              required property var modelData
              readonly property bool entryEnabled: Boolean(entryRow.modelData.enabled)

              width: startupList.width
              height: root.rowHeight
              winW: root.winW
              winH: root.winH
              icon: entryRow.modelData.source === "xdg" ? "apps" : "terminal"
              iconSource: entryRow.modelData.source === "xdg" ? StartupAppsService.resolveIcon(String(entryRow.modelData.icon || "")) : ""
              title: String(entryRow.modelData.title || "")
              subtitle: entryRow.entryEnabled ? String(entryRow.modelData.subtitle || "") : "Disabled"
              subtitleColor: entryRow.entryEnabled ? Theme.muted : Theme.error

              RowLayout {
                spacing: root.sectionSpace

                RowLayout {
                  spacing: Math.max(2, root.gutterSpace)

                  ConfirmActions {
                    winW: root.winW
                    winH: root.winH
                    btnSize: root.actionButtonSize
                    iconPx: root.actionIconSize
                    confirmIconPx: root.actionIconSize
                    idleTopRightRadius: entryRow.modelData.source === "niri" ? UserInterface.innerRadius : UserInterface.baseRadius
                    idleBottomRightRadius: entryRow.modelData.source === "niri" ? UserInterface.innerRadius : UserInterface.baseRadius
                    idleHoverColor: Theme.subtleTint
                    onConfirmed: StartupAppsService.removeEntry(entryRow.modelData)
                  }

                  IconButton {
                    visible: entryRow.modelData.source === "niri"
                    Layout.preferredWidth: root.actionButtonSize
                    Layout.preferredHeight: root.actionButtonSize
                    winW: root.winW
                    winH: root.winH
                    icon: "edit"
                    buttonSize: root.actionButtonSize
                    iconSize: root.actionIconSize
                    topLeftRadius: UserInterface.innerRadius
                    bottomLeftRadius: UserInterface.innerRadius
                    topRightRadius: UserInterface.baseRadius
                    bottomRightRadius: UserInterface.baseRadius
                    backgroundColor: Theme.overlayBackdrop
                    inactiveHoverColor: Theme.subtleTint
                    onClicked: root.startEdit(entryRow.modelData)
                  }
                }

                Toggle {
                  winW: root.winW
                  winH: root.winH
                  checked: entryRow.entryEnabled
                  onToggled: nextVal => StartupAppsService.setEntryEnabled(entryRow.modelData, nextVal)
                }
              }
            }
          }
        }
        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "apps"
          title: "Add Installed App"

          Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: root.actionButtonSize
            radius: UserInterface.baseRadius
            color: Theme.overlayBackdrop

            MouseArea {
              anchors.fill: parent
              cursorShape: Qt.IBeamCursor
              onPressed: mouse => {
                appSearchInput.forceActiveFocus();
                mouse.accepted = false;
              }
            }

            TextInput {
              id: appSearchInput
              anchors {
                fill: parent
                leftMargin: root.sectionSpace
                rightMargin: root.actionButtonSize
              }
              verticalAlignment: TextInput.AlignVCenter
              font.family: UserInterface.textFont
              font.pixelSize: root.labelFontSize
              color: Theme.text
              selectionColor: Theme.primary
              selectedTextColor: Theme.background
              clip: true
              text: StartupAppsService.appSearchQuery
              onTextEdited: StartupAppsService.appSearchQuery = text
              Keys.onEscapePressed: event => {
                if (StartupAppsService.appSearchQuery.length > 0) {
                  event.accepted = true;
                  StartupAppsService.appSearchQuery = "";
                }
              }

              Text {
                anchors.fill: parent
                verticalAlignment: TextInput.AlignVCenter
                text: "Search installed apps..."
                font: appSearchInput.font
                color: Theme.muted
                visible: appSearchInput.text.length === 0
              }
            }

            IconButton {
              anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
              }
              width: root.actionButtonSize
              height: root.actionButtonSize
              visible: opacity > 0.01
              opacity: StartupAppsService.appSearchQuery.length > 0 ? 1.0 : 0.0
              winW: root.winW
              winH: root.winH
              icon: "close"
              buttonSize: root.actionButtonSize
              iconSize: root.actionIconSize
              backgroundColor: "transparent"
              inactiveHoverColor: Theme.subtleTint
              onClicked: StartupAppsService.appSearchQuery = ""

              Behavior on opacity {
                EffectAnimation {
                  duration: Motion.durationMicro
                }
              }
            }
          }

          EmptyState {
            visible: StartupAppsService.appSearchQuery.trim().length > 0 && StartupAppsService.filteredAvailableApps.length === 0
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            icon: "search_off"
            title: "No matching apps"
            titleSize: root.labelFontSize
            titleColor: Theme.muted
          }

          AnimatedListView {
            id: availableList
            visible: StartupAppsService.appSearchQuery.trim().length > 0 && StartupAppsService.filteredAvailableApps.length > 0
            animationsEnabled: SettingsService.isOpen
            Layout.fillWidth: true
            Layout.preferredHeight: contentHeight
            interactive: false
            clip: false
            spacing: root.gutterSpace
            model: ScriptModel {
              values: StartupAppsService.filteredAvailableApps
              objectProp: "id"
            }

            delegate: SettingsRow {
              id: availRow
              required property var modelData
              readonly property string appName: String(availRow.modelData.name || "")
              readonly property string appExec: String(availRow.modelData.exec || "")
              readonly property string appPath: String(availRow.modelData.path || "")

              width: availableList.width
              height: root.rowHeight
              winW: root.winW
              winH: root.winH
              icon: "apps"
              iconSource: StartupAppsService.resolveIcon(String(availRow.modelData.icon || ""))
              title: availRow.appName
              subtitle: availRow.appExec

              IconButton {
                Layout.preferredWidth: root.actionButtonSize
                Layout.preferredHeight: root.actionButtonSize
                winW: root.winW
                winH: root.winH
                icon: "add"
                buttonSize: root.actionButtonSize
                iconSize: root.actionIconSize
                backgroundColor: Theme.overlayBackdrop
                inactiveHoverColor: Theme.subtleTint
                onClicked: StartupAppsService.addXdgApp(availRow.appPath)
              }
            }
          }
        }
      }
    }
  }
}
