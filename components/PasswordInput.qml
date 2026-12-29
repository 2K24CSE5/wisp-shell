pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.components

Rectangle {
  id: root

  property real winW: 0
  property real winH: 0
  property alias text: input.text
  property alias inputItem: input

  property string placeholderText: "Password"
  property real placeholderSize: 0
  property string leadingIcon: "lock"
  property bool showPassword: false
  property bool forceVisible: false
  property bool allowToggleVisibility: true
  property bool inputEnabled: true
  property bool hasError: false
  property bool requireNonEmpty: false
  property bool submitEnabled: true
  property bool loading: false
  property bool externalToggle: false

  property color surfaceColor: Theme.surface
  property color eyeHoverColor: Theme.overlay

  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  property real inputHeight: UserInterface.size(winW, winH, "headlineMedium")
  property real buttonSize: Math.max(1, inputHeight - sectionSpace)
  property real iconSize: UserInterface.size(winW, winH, "bodyMedium")
  property real fontSize: UserInterface.size(winW, winH, "bodySmall")

  readonly property bool canSubmit: submitEnabled && !loading && (!requireNonEmpty || input.text.length > 0)

  signal submitted(string value)
  signal toggleVisibilityRequested
  signal textEdited(string value)

  function focusInput(): void {
    if (input.visible && input.enabled)
      input.forceActiveFocus();
  }

  function clear(): void {
    input.text = "";
  }

  implicitHeight: inputHeight
  Layout.preferredHeight: inputHeight
  radius: UserInterface.baseRadius
  color: surfaceColor

  MouseArea {
    anchors.fill: parent
    enabled: root.inputEnabled
    cursorShape: Qt.IBeamCursor
    onPressed: mouse => {
      root.focusInput();
      mouse.accepted = false;
    }
  }

  RowLayout {
    anchors {
      fill: parent
      leftMargin: root.sectionSpace
      rightMargin: Math.round((root.inputHeight - root.buttonSize) * 0.5)
    }
    spacing: root.sectionSpace

    Text {
      visible: root.leadingIcon.length > 0
      text: root.hasError ? "lock_open" : root.leadingIcon
      font.family: UserInterface.iconFont
      font.pixelSize: root.iconSize
      color: root.hasError ? Theme.error : (input.activeFocus ? Theme.primary : Theme.muted)
      Layout.alignment: Qt.AlignVCenter

      Behavior on color {
        ColorAnimation {
          duration: Motion.durationShort
        }
      }
    }

    TextInput {
      id: input
      Layout.fillWidth: true
      Layout.fillHeight: true
      verticalAlignment: TextInput.AlignVCenter
      enabled: root.inputEnabled
      color: Theme.text
      selectionColor: Theme.primary
      selectedTextColor: Theme.background
      font.family: UserInterface.textFont
      font.pixelSize: root.fontSize
      echoMode: (root.forceVisible || root.showPassword) ? TextInput.Normal : TextInput.Password
      clip: true
      selectByMouse: true
      onTextChanged: root.textEdited(text)
      onAccepted: {
        if (root.canSubmit)
          root.submitted(text);
      }

      Text {
        anchors.fill: parent
        verticalAlignment: Text.AlignVCenter
        visible: input.text.length === 0
        text: root.placeholderText
        font.family: UserInterface.textFont
        font.pixelSize: root.placeholderSize > 0 ? root.placeholderSize : root.fontSize
        color: root.hasError ? Theme.error : Theme.muted
        elide: Text.ElideRight

        Behavior on color {
          ColorAnimation {
            duration: Motion.durationShort
          }
        }
      }
    }

    IconButton {
      visible: root.allowToggleVisibility && !root.forceVisible
      Layout.alignment: Qt.AlignVCenter
      winW: root.winW
      winH: root.winH
      icon: root.showPassword ? "visibility_off" : "visibility"
      buttonSize: root.buttonSize
      iconSize: root.iconSize
      iconColor: Theme.muted
      hoverIconColor: Theme.text
      radius: UserInterface.baseRadius
      backgroundColor: "transparent"
      inactiveHoverColor: root.eyeHoverColor
      onClicked: {
        if (root.externalToggle)
          root.toggleVisibilityRequested();
        else
          root.showPassword = !root.showPassword;
        root.focusInput();
      }
    }

    IconButton {
      Layout.alignment: Qt.AlignVCenter
      winW: root.winW
      winH: root.winH
      icon: root.loading ? "" : "arrow_forward"
      buttonSize: root.buttonSize
      iconSize: root.iconSize
      radius: UserInterface.baseRadius
      active: true
      activeColor: Theme.primary
      activeHoverColor: Qt.lighter(Theme.primary, 1.1)
      activeIconColor: Theme.background
      opacity: (root.canSubmit || root.loading) ? 1.0 : 0.55
      interactive: root.canSubmit
      onClicked: root.submitted(input.text)

      LoadingIndicator {
        anchors.centerIn: parent
        running: root.loading
        iconSize: root.iconSize
        color: Theme.background
      }
    }
  }
}
