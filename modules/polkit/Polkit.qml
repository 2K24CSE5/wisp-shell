pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.configs

OverlayPanel {
  id: polkitOverlay

  open: PolkitService.isOpen
  namespace: "wisp-polkit"
  closeOnBackdropClick: false
  closeOnEscape: true
  closeOnOverview: false
  cardWidthFor: (w, h) => UserInterface.size(w, h, "polkitWidth")

  onDismissed: PolkitService.cancel()
  onOpenedOnPrimary: item => {
    if (item && typeof item.focusInput === "function")
      item.focusInput();
  }

  ColumnLayout {
    id: bodyLayout
    property real winW: 0
    property real winH: 0

    spacing: sectionSpace

    property bool showPassword: false
    property bool errorDismissed: false

    readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
    readonly property int headerFontSize: UserInterface.size(winW, winH, "bodyLarge")
    readonly property int bodyFontSize: UserInterface.size(winW, winH, "bodySmall")
    readonly property int subFontSize: UserInterface.size(winW, winH, "labelMedium")
    readonly property int placeholderSize: UserInterface.size(winW, winH, "labelLarge")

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
      onTriggered: bodyLayout.errorDismissed = true
    }

    Connections {
      target: PolkitService
      function onRequestVersionChanged() {
        dismissErrorTimer.stop();
        passwordInput.clear();
        bodyLayout.showPassword = false;
        bodyLayout.errorDismissed = false;
        Qt.callLater(() => bodyLayout.focusInput());
      }
      function onSupplementaryIsErrorChanged() {
        if (PolkitService.supplementaryIsError) {
          dismissErrorTimer.stop();
          bodyLayout.errorDismissed = false;
        }
      }
      function onFailedChanged() {
        if (PolkitService.failed) {
          dismissErrorTimer.stop();
          bodyLayout.errorDismissed = false;
          passwordInput.clear();
          Qt.callLater(() => bodyLayout.focusInput());
        }
      }
      function onIsResponseRequiredChanged() {
        if (PolkitService.isResponseRequired)
          Qt.callLater(() => bodyLayout.focusInput());
      }
    }

    Header {
      showBack: false
      winW: bodyLayout.winW
      winH: bodyLayout.winH
      title: "Authorize"
      fontSize: bodyLayout.headerFontSize
    }

    Surface {
      card: true
      winW: bodyLayout.winW
      winH: bodyLayout.winH
      contentSpacing: Math.max(2, Math.round(bodyLayout.sectionSpace * 0.25))

      Text {
        Layout.fillWidth: true
        text: PolkitService.message
        font.family: UserInterface.textFont
        font.pixelSize: bodyLayout.bodyFontSize
        font.weight: Font.Medium
        color: Theme.text
        wrapMode: Text.WordWrap
      }

      Text {
        visible: PolkitService.actionId.length > 0
        Layout.fillWidth: true
        text: PolkitService.actionId
        font.family: UserInterface.textFont
        font.pixelSize: bodyLayout.subFontSize
        color: Theme.muted
        elide: Text.ElideRight
      }
    }

    PasswordInput {
      id: passwordInput
      visible: PolkitService.displayResponseRequired
      Layout.fillWidth: true
      winW: bodyLayout.winW
      winH: bodyLayout.winH
      placeholderText: bodyLayout.hasError ? "Incorrect password" : PolkitService.inputPrompt
      placeholderSize: bodyLayout.placeholderSize
      showPassword: bodyLayout.showPassword
      forceVisible: PolkitService.responseVisible
      inputEnabled: PolkitService.isResponseRequired && !PolkitService.isSubmitting
      submitEnabled: PolkitService.isResponseRequired && !PolkitService.isSubmitting
      loading: PolkitService.isSubmitting
      hasError: bodyLayout.hasError
      onTextEdited: value => {
        if (value.length > 0 && !bodyLayout.errorDismissed && !dismissErrorTimer.running)
          dismissErrorTimer.start();
      }
      onSubmitted: bodyLayout.submitInput()
    }
  }
}
