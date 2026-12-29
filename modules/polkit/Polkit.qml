pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.configs

Modal {
  id: polkitModal
  namespace: "wisp-polkit"
  open: PolkitService.isOpen
  needsKeyboard: true
  closeOnBackdropClick: false
  closeOnEscape: true
  cardWidthFor: (w, h) => UserInterface.size(w, h, "polkitWidth")
  cardHeightFor: (w, h) => 0
  onDismissed: PolkitService.cancel()
  onOpenedOnPrimary: item => {
    if (item && typeof item.focusInput === "function")
      Qt.callLater(() => item.focusInput());
  }

  Item {
    id: root

    property real winW: 0
    property real winH: 0
    property bool showPassword: false
    property bool errorDismissed: false

    readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
    readonly property int sectionSpace: UserInterface.space(winW, winH, "section")

    readonly property int headerFontSize: UserInterface.size(winW, winH, "bodyLarge")
    readonly property int bodyFontSize: UserInterface.size(winW, winH, "bodySmall")
    readonly property int subFontSize: UserInterface.size(winW, winH, "labelMedium")
    readonly property int inputHeight: UserInterface.size(winW, winH, "headlineMedium")
    readonly property int inputBtnSize: inputHeight - sectionSpace
    readonly property int inputIconSize: UserInterface.size(winW, winH, "bodyMedium")

    function focusInput(): void {
      if (passwordInput.visible && passwordInput.enabled)
        passwordInput.forceActiveFocus();
    }

    function submitInput(): void {
      if (!PolkitService.isResponseRequired || PolkitService.isSubmitting)
        return;
      const value = passwordInput.text;
      passwordInput.text = "";
      PolkitService.submit(value);
    }

    readonly property bool hasError: !errorDismissed && (PolkitService.failed || PolkitService.supplementaryIsError)

    Timer {
      id: dismissErrorTimer
      interval: Motion.durationLong
      onTriggered: root.errorDismissed = true
    }

    Connections {
      target: PolkitService
      function onRequestVersionChanged() {
        dismissErrorTimer.stop();
        passwordInput.text = "";
        root.showPassword = false;
        root.errorDismissed = false;
        Qt.callLater(() => root.focusInput());
      }
      function onSupplementaryIsErrorChanged() {
        if (PolkitService.supplementaryIsError) {
          dismissErrorTimer.stop();
          root.errorDismissed = false;
        }
      }
      function onFailedChanged() {
        if (PolkitService.failed) {
          dismissErrorTimer.stop();
          root.errorDismissed = false;
          passwordInput.text = "";
          Qt.callLater(() => root.focusInput());
        }
      }
      function onIsResponseRequiredChanged() {
        if (PolkitService.isResponseRequired)
          Qt.callLater(() => root.focusInput());
      }
    }

    implicitHeight: bodyLayout.implicitHeight + (layoutSpace * 2)

    ColumnLayout {
      id: bodyLayout
      anchors {
        left: parent.left
        right: parent.right
        top: parent.top
        margins: root.layoutSpace
      }
      spacing: root.sectionSpace

      Text {
        Layout.fillWidth: true
        text: "Authorize"
        font.family: UserInterface.textFont
        font.pixelSize: root.headerFontSize
        font.weight: Font.Bold
        color: Theme.text
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
      }

      Rectangle {
        Layout.fillWidth: true
        radius: UserInterface.baseRadius
        color: Theme.surface
        implicitHeight: messageCol.implicitHeight + (root.sectionSpace * 2)

        ColumnLayout {
          id: messageCol
          anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            leftMargin: root.layoutSpace
            rightMargin: root.layoutSpace
          }
          spacing: Math.max(2, Math.round(root.sectionSpace * 0.25))

          Text {
            Layout.fillWidth: true
            text: PolkitService.message
            font.family: UserInterface.textFont
            font.pixelSize: root.bodyFontSize
            font.weight: Font.Medium
            color: Theme.text
            wrapMode: Text.WordWrap
          }

          Text {
            visible: PolkitService.actionId.length > 0
            Layout.fillWidth: true
            text: PolkitService.actionId
            font.family: UserInterface.textFont
            font.pixelSize: root.subFontSize
            color: Theme.muted
            elide: Text.ElideRight
          }
        }
      }

      Rectangle {
        visible: PolkitService.displayResponseRequired
        Layout.fillWidth: true
        Layout.preferredHeight: root.inputHeight
        radius: UserInterface.baseRadius
        color: Theme.surface

        RowLayout {
          anchors {
            fill: parent
            leftMargin: root.sectionSpace
            rightMargin: Math.round((root.inputHeight - root.inputBtnSize) * 0.5)
          }
          spacing: root.sectionSpace

          Text {
            text: root.hasError ? "lock_open" : "lock"
            font.family: UserInterface.iconFont
            font.pixelSize: root.inputIconSize
            color: root.hasError ? Theme.error : (passwordInput.activeFocus ? Theme.primary : Theme.muted)
            Layout.alignment: Qt.AlignVCenter

            Behavior on color {
              ColorAnimation {
                duration: Motion.durationShort
              }
            }
          }

          TextInput {
            id: passwordInput
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            enabled: PolkitService.isResponseRequired && !PolkitService.isSubmitting
            color: Theme.text
            selectionColor: Theme.primary
            selectedTextColor: Theme.background
            font.family: UserInterface.textFont
            font.pixelSize: root.bodyFontSize
            echoMode: (PolkitService.responseVisible || root.showPassword) ? TextInput.Normal : TextInput.Password
            clip: true
            onTextChanged: {
              if (text.length > 0 && !root.errorDismissed && !dismissErrorTimer.running)
                dismissErrorTimer.start();
            }
            onAccepted: root.submitInput()

            Text {
              anchors.fill: parent
              verticalAlignment: Text.AlignVCenter
              visible: passwordInput.text.length === 0
              text: root.hasError ? "Incorrect password" : PolkitService.inputPrompt
              font.family: UserInterface.textFont
              font.pixelSize: root.subFontSize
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
            visible: !PolkitService.responseVisible
            Layout.alignment: Qt.AlignVCenter
            winW: root.winW
            winH: root.winH
            icon: root.showPassword ? "visibility_off" : "visibility"
            buttonSize: root.inputBtnSize
            iconSize: root.inputIconSize
            iconColor: Theme.muted
            radius: UserInterface.baseRadius
            backgroundColor: "transparent"
            inactiveHoverColor: Theme.overlay
            onClicked: root.showPassword = !root.showPassword
          }

          IconButton {
            Layout.alignment: Qt.AlignVCenter
            winW: root.winW
            winH: root.winH
            icon: "arrow_forward"
            buttonSize: root.inputBtnSize
            iconSize: root.inputIconSize
            radius: UserInterface.baseRadius
            active: true
            activeColor: Theme.primary
            activeHoverColor: Qt.lighter(Theme.primary, 1.1)
            activeIconColor: Theme.background
            opacity: (!PolkitService.isResponseRequired || PolkitService.isSubmitting) ? 0.6 : 1.0
            interactive: PolkitService.isResponseRequired && !PolkitService.isSubmitting
            onClicked: root.submitInput()
          }
        }
      }
    }
  }
}
