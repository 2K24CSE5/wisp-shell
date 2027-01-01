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
  property bool editingName: false

  signal backClicked

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int actionButtonSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")

  readonly property var device: BluetoothService.findDevice(BluetoothService.detailsTargetAddress)
  readonly property bool connected: device ? Boolean(device.connected) : false
  readonly property bool paired: device ? Boolean(device.paired) : false
  readonly property bool trusted: device ? Boolean(device.trusted) : false
  readonly property bool isConnecting: device ? BluetoothService.isConnecting(device) : false
  readonly property bool hasError: device ? BluetoothService.hasError(device) : false
  readonly property string displayName: device ? (device.name || device.deviceName || device.address || "Unknown device") : "Device"
  readonly property string batteryText: {
    if (!device || !device.batteryAvailable || typeof device.battery !== "number" || isNaN(device.battery))
      return "";
    return Math.max(0, Math.min(100, Math.round(device.battery * 100))) + "%";
  }

  Component.onCompleted: {
    if (device && device.address) {
      BluetoothService.refreshDeviceInfo(device.address);
      if (connected)
        BluetoothService.refreshAudioProfiles(device.address);
    }
  }

  Component.onDestruction: {
    BluetoothService.clearDeviceInfo();
    BluetoothService.deviceAliasError = "";
  }

  onConnectedChanged: {
    if (connected && device && device.address) {
      BluetoothService.refreshAudioProfiles(device.address);
      BluetoothService.refreshDeviceInfo(device.address);
    } else if (!connected) {
      BluetoothService.clearAudioProfiles();
    }
  }

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: root.displayName
      titleRole: "bodyLarge"
      onBackClicked: root.backClicked()
    }

    EmptyState {
      visible: root.device === null
      Layout.fillWidth: true
      Layout.fillHeight: true
      winW: root.winW
      winH: root.winH
      icon: "bluetooth_disabled"
      title: "Device unavailable"
      titleSize: root.labelFontSize
      titleColor: Theme.muted
    }

    Flickable {
      id: detailsFlick
      visible: root.device !== null
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: detailsColumn.implicitHeight
      clip: true

      SmoothScroll {
        view: detailsFlick
      }

      ColumnLayout {
        id: detailsColumn
        width: detailsFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "tune"
          title: "Options"

          Item {
            id: renameRowWrap
            visible: root.paired
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight
            readonly property real editorInputWidth: Math.max(140, Math.min(220, Math.round(root.winW * 0.14)))

            SettingsRow {
              anchors.fill: parent
              winW: root.winW
              winH: root.winH
              icon: "badge"
              title: "Name"
              subtitle: BluetoothService.deviceAliasError.length > 0 ? BluetoothService.deviceAliasError : root.displayName
              subtitleColor: BluetoothService.deviceAliasError.length > 0 ? Theme.error : Theme.muted

              IconButton {
                Layout.preferredWidth: root.actionButtonSize
                Layout.preferredHeight: root.actionButtonSize
                winW: root.winW
                winH: root.winH
                icon: "edit"
                buttonSize: root.actionButtonSize
                iconSize: UserInterface.size(root.winW, root.winH, "bodyMedium")
                backgroundColor: Theme.overlayBackdrop
                inactiveHoverColor: Theme.subtleTint
                opacity: root.editingName ? 0.0 : 1.0
                interactive: !root.editingName
                onClicked: {
                  nameInput.text = "";
                  root.editingName = true;
                  Qt.callLater(() => {
                    if (root.editingName)
                      nameInput.forceActiveFocus();
                  });
                }

                Behavior on opacity {
                  EffectAnimation {
                    duration: Motion.durationMicro
                  }
                }
              }
            }

            Item {
              anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
              }
              width: renameRowWrap.editorInputWidth + (root.actionButtonSize * 2) + (Math.max(2, root.gutterSpace) * 2)
              height: root.actionButtonSize
              clip: true
              visible: nameEditorRow.opacity > 0.01

              RowLayout {
                id: nameEditorRow
                anchors.fill: parent
                spacing: Math.max(2, root.gutterSpace)
                opacity: root.editingName ? 1.0 : 0.0
                transform: Translate {
                  x: root.editingName ? 0 : 28

                  Behavior on x {
                    SpatialAnimation {
                      duration: Motion.durationShort
                    }
                  }
                }

                Behavior on opacity {
                  EffectAnimation {
                    duration: Motion.durationMicro
                  }
                }

                Rectangle {
                  Layout.fillWidth: true
                  Layout.preferredHeight: root.actionButtonSize
                  topLeftRadius: UserInterface.baseRadius
                  bottomLeftRadius: UserInterface.baseRadius
                  topRightRadius: UserInterface.innerRadius
                  bottomRightRadius: UserInterface.innerRadius
                  color: Theme.overlayBackdrop

                  TextInput {
                    id: nameInput
                    anchors {
                      fill: parent
                      leftMargin: root.sectionSpace
                      rightMargin: root.sectionSpace
                    }
                    verticalAlignment: TextInput.AlignVCenter
                    font.family: UserInterface.textFont
                    font.pixelSize: root.subLabelFontSize
                    font.weight: Font.Medium
                    color: Theme.text
                    selectionColor: Theme.primary
                    selectedTextColor: Theme.background
                    clip: true
                    enabled: root.editingName
                    text: ""
                    onAccepted: {
                      const trimmed = text.trim();
                      if (trimmed.length > 0)
                        BluetoothService.setDeviceAlias(root.device, trimmed);
                      text = "";
                      root.editingName = false;
                      focus = false;
                    }
                    Keys.onEscapePressed: event => {
                      text = "";
                      root.editingName = false;
                      focus = false;
                      event.accepted = true;
                    }

                    Text {
                      anchors.fill: parent
                      verticalAlignment: TextInput.AlignVCenter
                      text: "Device name"
                      font: nameInput.font
                      color: Theme.muted
                      visible: nameInput.text.length === 0
                    }
                  }
                }

                IconButton {
                  Layout.preferredWidth: root.actionButtonSize
                  Layout.preferredHeight: root.actionButtonSize
                  winW: root.winW
                  winH: root.winH
                  icon: "check"
                  active: true
                  buttonSize: root.actionButtonSize
                  iconSize: UserInterface.size(root.winW, root.winH, "bodyMedium")
                  topLeftRadius: UserInterface.innerRadius
                  bottomLeftRadius: UserInterface.innerRadius
                  topRightRadius: UserInterface.innerRadius
                  bottomRightRadius: UserInterface.innerRadius
                  interactive: root.editingName && nameInput.text.trim().length > 0
                  opacity: interactive ? 1.0 : 0.45
                  onClicked: {
                    BluetoothService.setDeviceAlias(root.device, nameInput.text);
                    nameInput.text = "";
                    root.editingName = false;
                    nameInput.focus = false;
                  }

                  Behavior on opacity {
                    EffectAnimation {}
                  }
                }

                IconButton {
                  Layout.preferredWidth: root.actionButtonSize
                  Layout.preferredHeight: root.actionButtonSize
                  winW: root.winW
                  winH: root.winH
                  icon: "close"
                  buttonSize: root.actionButtonSize
                  iconSize: UserInterface.size(root.winW, root.winH, "bodyMedium")
                  topLeftRadius: UserInterface.innerRadius
                  bottomLeftRadius: UserInterface.innerRadius
                  topRightRadius: UserInterface.baseRadius
                  bottomRightRadius: UserInterface.baseRadius
                  backgroundColor: Theme.overlayBackdrop
                  inactiveHoverColor: Theme.subtleTint
                  interactive: root.editingName
                  onClicked: {
                    nameInput.text = "";
                    root.editingName = false;
                    nameInput.focus = false;
                  }
                }
              }
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "verified_user"
            title: "Trusted"
            subtitle: "Auto-reconnect when in range"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: root.trusted
              onToggled: nextVal => BluetoothService.setDeviceTrusted(root.device, nextVal)
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: root.connected ? "bluetooth_connected" : "bluetooth"
            title: "Connection"
            subtitle: {
              if (root.isConnecting)
                return "Connecting...";
              if (root.hasError)
                return BluetoothService.connectError;
              return root.connected ? "Connected" : (root.paired ? "Paired" : "Disconnected");
            }
            subtitleColor: root.hasError ? Theme.error : ((root.connected && !root.isConnecting) ? Theme.primary : Theme.muted)

            RowLayout {
              spacing: Math.max(2, root.gutterSpace)

              InteractiveSurface {
                readonly property bool otherConnecting: BluetoothService.pendingConnectAction && !root.isConnecting
                interactive: !otherConnecting
                opacity: otherConnecting ? 0.45 : 1.0
                Layout.preferredHeight: root.actionButtonSize
                implicitWidth: connBtnLabel.implicitWidth + root.sectionSpace * 4
                topLeftRadius: UserInterface.baseRadius
                bottomLeftRadius: UserInterface.baseRadius
                topRightRadius: root.paired ? UserInterface.innerRadius : UserInterface.baseRadius
                bottomRightRadius: root.paired ? UserInterface.innerRadius : UserInterface.baseRadius
                color: Theme.overlayBackdrop
                hoverColor: Theme.subtleTint
                rippleColor: Theme.primary
                pressedScale: 0.96
                onClicked: BluetoothService.toggleDeviceConnection(root.device)

                Behavior on opacity {
                  EffectAnimation {}
                }

                Text {
                  id: connBtnLabel
                  anchors.centerIn: parent
                  text: root.isConnecting ? "Cancel" : (root.connected ? "Disconnect" : "Connect")
                  font.family: UserInterface.textFont
                  font.pixelSize: UserInterface.size(root.winW, root.winH, "labelMedium")
                  font.weight: Font.DemiBold
                  color: Theme.text
                }
              }

              ConfirmActions {
                visible: root.paired
                actionEnabled: !root.isConnecting && !BluetoothService.pendingConnectAction
                opacity: (root.isConnecting || BluetoothService.pendingConnectAction) ? 0.45 : 1.0
                winW: root.winW
                winH: root.winH
                btnSize: root.actionButtonSize
                iconPx: UserInterface.size(root.winW, root.winH, "bodyMedium")
                confirmIconPx: UserInterface.size(root.winW, root.winH, "bodyMedium")
                idleIcon: ""
                idleText: "Forget"
                idleHoverColor: Theme.subtleTint
                idleTopLeftRadius: UserInterface.innerRadius
                idleBottomLeftRadius: UserInterface.innerRadius
                onConfirmed: {
                  BluetoothService.removeDevice(root.device);
                  root.backClicked();
                }

                Behavior on opacity {
                  EffectAnimation {}
                }
              }
            }
          }

          SettingsRow {
            visible: root.connected && BluetoothService.audioProfiles.length > 1
            winW: root.winW
            winH: root.winH
            icon: "graphic_eq"
            title: "Audio Profile"
            subtitle: "Switch between audio quality and headset mode"

            RowLayout {
              spacing: Math.max(2, root.gutterSpace)

              Repeater {
                model: BluetoothService.audioProfiles

                delegate: InteractiveSurface {
                  id: profilePill
                  required property var modelData
                  required property int index
                  readonly property bool isFirst: index === 0
                  readonly property bool isLast: index === BluetoothService.audioProfiles.length - 1
                  readonly property bool selected: BluetoothService.activeAudioProfile === modelData.name

                  Layout.preferredHeight: root.actionButtonSize
                  implicitWidth: profileLabel.implicitWidth + root.sectionSpace * 3
                  topLeftRadius: isFirst ? UserInterface.baseRadius : UserInterface.innerRadius
                  bottomLeftRadius: isFirst ? UserInterface.baseRadius : UserInterface.innerRadius
                  topRightRadius: isLast ? UserInterface.baseRadius : UserInterface.innerRadius
                  bottomRightRadius: isLast ? UserInterface.baseRadius : UserInterface.innerRadius
                  color: selected ? Theme.primary : Theme.overlayBackdrop
                  hoverColor: selected ? Qt.lighter(Theme.primary, 1.1) : Theme.subtleTint
                  rippleColor: selected ? Theme.background : Theme.primary
                  pressedScale: 0.96
                  onClicked: BluetoothService.setAudioProfile(profilePill.modelData.name)

                  Text {
                    id: profileLabel
                    anchors.centerIn: parent
                    text: profilePill.modelData.label
                    font.family: UserInterface.textFont
                    font.pixelSize: UserInterface.size(root.winW, root.winH, "labelMedium")
                    font.weight: Font.DemiBold
                    color: profilePill.selected ? Theme.background : Theme.text
                  }
                }
              }
            }
          }
        }

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "info"
          title: "Details"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: BluetoothService.deviceIcon(root.device)
            title: "Type"
            subtitle: BluetoothService.deviceTypeLabel(root.device)
          }

          SettingsRow {
            visible: Boolean(root.device && root.device.address)
            winW: root.winW
            winH: root.winH
            icon: "tag"
            title: "MAC Address"
            subtitle: root.device ? (root.device.address || "") : ""
          }

          SettingsRow {
            visible: root.batteryText.length > 0
            winW: root.winW
            winH: root.winH
            icon: "battery_full"
            title: "Battery"
            subtitle: root.batteryText
          }

          SettingsRow {
            visible: BluetoothService.deviceRssi.length > 0
            winW: root.winW
            winH: root.winH
            icon: "signal_cellular_alt"
            title: "Signal (RSSI)"
            subtitle: BluetoothService.deviceRssi
          }
        }
      }
    }
  }
}
