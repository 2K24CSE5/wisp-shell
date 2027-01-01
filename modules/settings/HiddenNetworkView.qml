pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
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
  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int inputHeight: UserInterface.size(winW, winH, "titleLarge")
  readonly property int inputFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property int inputWidth: Math.round(UserInterface.size(winW, winH, "displayMega") * 2.6)

  property string securityMode: "wpa"
  property bool connecting: false
  property string errorText: ""

  readonly property var securityOptions: [
    { value: "wpa", label: "Password" },
    { value: "open", label: "Open" }
  ]

  function connectHidden(password: string): void {
    const ssid = ssidInput.text.trim();
    if (!ssid || connecting) {
      if (!ssid)
        errorText = "Enter a network name (SSID)";
      return;
    }
    if (securityMode === "wpa" && password.length < 8) {
      errorText = "Password must be at least 8 characters";
      return;
    }
    errorText = "";
    connecting = true;
    const cmd = ["nmcli", "device", "wifi", "connect", ssid, "hidden", "yes"];
    if (securityMode === "wpa" && password.length > 0) {
      cmd.push("password");
      cmd.push(password);
    }
    connectProc.command = cmd;
    connectProc.running = true;
  }

  Process {
    id: connectProc
    property string errBuf: ""
    stderr: StdioCollector {
      onStreamFinished: connectProc.errBuf = String(text || "").trim()
    }
    onExited: exitCode => {
      root.connecting = false;
      if (exitCode === 0) {
        ssidInput.text = "";
        pwdInput.clear();
        root.errorText = "";
        NetworkService.rebuildNetworks();
        root.backClicked();
      } else {
        root.errorText = connectProc.errBuf || "Failed to connect to hidden network";
      }
      connectProc.errBuf = "";
    }
  }

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: "Hidden Network"
      onBackClicked: root.backClicked()
    }

    Flickable {
      id: hiddenFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: pageColumn.implicitHeight
      clip: true

      SmoothScroll {
        view: hiddenFlick
      }

      ColumnLayout {
        id: pageColumn
        width: hiddenFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          winW: root.winW
          winH: root.winH
          icon: "wifi_find"
          title: "Connect to Hidden Network"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "wifi"
            title: "Network Name"
            subtitle: "Exact SSID of the hidden network"

            Rectangle {
              Layout.preferredWidth: root.inputWidth
              Layout.preferredHeight: root.inputHeight
              radius: UserInterface.baseRadius
              color: Theme.overlayBackdrop

              TextInput {
                id: ssidInput
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                verticalAlignment: TextInput.AlignVCenter
                color: Theme.text
                selectionColor: Theme.primary
                selectedTextColor: Theme.background
                font.family: UserInterface.textFont
                font.pixelSize: root.inputFontSize
                clip: true
                selectByMouse: true
                enabled: !root.connecting
                onTextEdited: {
                  if (root.errorText.length > 0)
                    root.errorText = "";
                }
                onAccepted: {
                  if (root.securityMode === "open")
                    root.connectHidden("");
                  else
                    pwdInput.focusInput();
                }

                Text {
                  anchors.fill: parent
                  verticalAlignment: Text.AlignVCenter
                  visible: ssidInput.text.length === 0
                  text: "Network SSID"
                  font.family: UserInterface.textFont
                  font.pixelSize: root.inputFontSize
                  color: Theme.muted
                }
              }
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "lock"
            title: "Security"
            subtitle: "Choose whether a password is required"

            SegmentedControl {
              winW: root.winW
              winH: root.winH
              segmentColor: Theme.overlayBackdrop
              hoverColor: Theme.subtleTint
              options: root.securityOptions
              value: root.securityMode
              onSelected: nextVal => {
                root.errorText = "";
                root.securityMode = nextVal;
              }
            }
          }

          Item {
            id: pwdWrap
            readonly property bool shown: root.securityMode === "wpa"
            Layout.fillWidth: true
            Layout.preferredHeight: shown ? pwdInput.inputHeight : 0
            clip: true
            opacity: shown ? 1.0 : 0.0
            visible: opacity > 0.01

            Behavior on Layout.preferredHeight {
              SpatialAnimation {}
            }
            Behavior on opacity {
              EffectAnimation {}
            }

            PasswordInput {
              id: pwdInput
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.top: parent.top
              height: pwdInput.inputHeight
              winW: root.winW
              winH: root.winH
              enabled: pwdWrap.shown && !root.connecting
              surfaceColor: Theme.overlayBackdrop
              eyeHoverColor: Theme.subtleTint
              fontSize: root.inputFontSize
              placeholderText: root.errorText.length > 0 ? root.errorText : "Password"
              hasError: root.errorText.length > 0
              requireNonEmpty: true
              loading: root.connecting
              onTextEdited: {
                if (root.errorText.length > 0)
                  root.errorText = "";
              }
              onSubmitted: value => root.connectHidden(value)
            }
          }

          Item {
            visible: root.securityMode === "open"
            Layout.fillWidth: true
            Layout.preferredHeight: root.inputHeight

            RowLayout {
              anchors.fill: parent

              Text {
                Layout.fillWidth: true
                visible: root.errorText.length > 0
                text: root.errorText
                elide: Text.ElideRight
                font.family: UserInterface.textFont
                font.pixelSize: root.inputFontSize
                color: Theme.error
              }

              Item {
                Layout.fillWidth: root.errorText.length === 0
              }

              InteractiveSurface {
                Layout.preferredHeight: root.inputHeight
                implicitWidth: openConnectLabel.implicitWidth + root.sectionSpace * 4
                radius: UserInterface.baseRadius
                color: Theme.primary
                hoverColor: Qt.lighter(Theme.primary, 1.1)
                rippleColor: Theme.background
                pressedScale: 0.96
                interactive: !root.connecting && ssidInput.text.trim().length > 0
                opacity: (!root.connecting && ssidInput.text.trim().length > 0) ? 1.0 : 0.45
                onClicked: root.connectHidden("")

                Behavior on opacity {
                  EffectAnimation {}
                }

                Text {
                  id: openConnectLabel
                  anchors.centerIn: parent
                  text: root.connecting ? "Connecting..." : "Connect"
                  font.family: UserInterface.textFont
                  font.pixelSize: root.inputFontSize
                  font.weight: Font.DemiBold
                  color: Theme.background
                }
              }
            }
          }
        }
      }
    }
  }
}
