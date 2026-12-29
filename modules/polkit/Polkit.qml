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

    function focusInput(): void {
      passwordInput.focusInput();
    }

    function submitInput(): void {
      if (!PolkitService.isResponseRequired || PolkitService.isSubmitting)
        return;
      const value = passwordInput.text;
      passwordInput.clear();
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
        passwordInput.clear();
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
          passwordInput.clear();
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

      PasswordInput {
        id: passwordInput
        visible: PolkitService.displayResponseRequired
        Layout.fillWidth: true
        winW: root.winW
        winH: root.winH
        placeholderText: root.hasError ? "Incorrect password" : PolkitService.inputPrompt
        placeholderSize: UserInterface.size(root.winW, root.winH, "labelLarge")
        showPassword: root.showPassword
        forceVisible: PolkitService.responseVisible
        inputEnabled: PolkitService.isResponseRequired && !PolkitService.isSubmitting
        submitEnabled: PolkitService.isResponseRequired && !PolkitService.isSubmitting
        loading: PolkitService.isSubmitting
        hasError: root.hasError
        onTextEdited: value => {
          if (value.length > 0 && !root.errorDismissed && !dismissErrorTimer.running)
            dismissErrorTimer.start();
        }
        onSubmitted: root.submitInput()
      }
    }
  }
}
