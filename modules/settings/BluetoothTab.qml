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
  property bool editingAlias: false

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int iconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int actionButtonSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")

  Component.onCompleted: {
    if (BluetoothService.available) {
      BluetoothService.refreshAdapterAlias();
      if (BluetoothService.powered)
        BluetoothService.startScan();
    }
  }

  Component.onDestruction: BluetoothService.stopScan()

  Connections {
    target: SettingsService
    function onTabSubViewsChanged() {
      if (!SettingsService.tabSubView("bluetooth") && viewStack.showingSubView)
        viewStack.pop();
    }
    function onIsOpenChanged() {
      if (!SettingsService.isOpen) {
        root.editingAlias = false;
        aliasInput.text = "";
        BluetoothService.aliasError = "";
        BluetoothService.clearConnectError();
        BluetoothService.stopScan();
      } else if (BluetoothService.available) {
        BluetoothService.refreshAdapterAlias();
        if (BluetoothService.powered)
          BluetoothService.startScan();
      }
    }
  }

  Connections {
    target: BluetoothService
    function onPoweredChanged() {
      if (!BluetoothService.powered) {
        root.editingAlias = false;
        aliasInput.text = "";
      }
    }
  }

  Component {
    id: deviceRowDelegate

    Item {
      id: btRowWrap
      required property var modelData
      readonly property string addr: (modelData.address || "").toLowerCase()
      readonly property bool connected: Boolean(modelData.connected)
      readonly property bool paired: Boolean(modelData.paired)
      readonly property bool isConnecting: BluetoothService.isConnecting(modelData)
      readonly property bool isConfirmPrompt: BluetoothService.pairingPromptType === "confirm" && BluetoothService.pairingAddress.toLowerCase() === btRowWrap.addr
      readonly property bool isPinPrompt: BluetoothService.pairingPromptType === "pin" && BluetoothService.pairingAddress.toLowerCase() === btRowWrap.addr
      readonly property bool otherConnecting: BluetoothService.pendingConnectAction && !isConnecting
      readonly property bool hasError: BluetoothService.hasError(modelData)
      readonly property string displayName: modelData.name || modelData.deviceName || modelData.address || "Unknown device"
      readonly property string statusText: BluetoothService.deviceStatusText(modelData)
      readonly property real targetHeight: btRowWrap.isPinPrompt ? (root.rowHeight + root.gutterSpace + root.actionButtonSize) : root.rowHeight

      width: ListView.view ? ListView.view.width : 0
      height: targetHeight
      implicitHeight: targetHeight

      Behavior on height {
        SpatialAnimation {
          duration: Motion.durationShort
        }
      }

      SettingsRow {
        id: btRow
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: root.rowHeight
        winW: root.winW
        winH: root.winH
        icon: btRowWrap.isConfirmPrompt || btRowWrap.isPinPrompt ? "pin" : BluetoothService.deviceIcon(btRowWrap.modelData)
        title: btRowWrap.displayName
        subtitle: {
          if (btRowWrap.isConfirmPrompt)
            return "Passkey: " + BluetoothService.pairingPasskey;
          if (btRowWrap.isPinPrompt)
            return "Enter pairing PIN";
          return btRowWrap.statusText.length > 0 ? btRowWrap.statusText : "Available";
        }
        subtitleColor: {
          if (btRowWrap.isConfirmPrompt || btRowWrap.isPinPrompt)
            return Theme.primary;
          if (btRowWrap.hasError)
            return Theme.error;
          return (btRowWrap.connected && !btRowWrap.isConnecting) ? Theme.primary : Theme.muted;
        }

        RowLayout {
          spacing: Math.max(2, root.gutterSpace)

          InteractiveSurface {
            visible: btRowWrap.isConfirmPrompt
            Layout.preferredHeight: root.actionButtonSize
            implicitWidth: confirmPairLabel.implicitWidth + root.sectionSpace * 4
            topLeftRadius: UserInterface.baseRadius
            bottomLeftRadius: UserInterface.baseRadius
            topRightRadius: UserInterface.innerRadius
            bottomRightRadius: UserInterface.innerRadius
            color: Theme.primary
            hoverColor: Qt.lighter(Theme.primary, 1.1)
            rippleColor: Theme.background
            pressedScale: 0.96
            onClicked: BluetoothService.respondPairingConfirm(true)

            Text {
              id: confirmPairLabel
              anchors.centerIn: parent
              text: "Confirm"
              font.family: UserInterface.textFont
              font.pixelSize: UserInterface.size(root.winW, root.winH, "labelMedium")
              font.weight: Font.DemiBold
              color: Theme.background
            }
          }

          IconButton {
            visible: btRowWrap.paired && !btRowWrap.isConfirmPrompt && !btRowWrap.isPinPrompt
            Layout.preferredWidth: root.actionButtonSize
            Layout.preferredHeight: root.actionButtonSize
            winW: root.winW
            winH: root.winH
            icon: "tune"
            buttonSize: root.actionButtonSize
            iconSize: UserInterface.size(root.winW, root.winH, "bodyMedium")
            topLeftRadius: UserInterface.baseRadius
            bottomLeftRadius: UserInterface.baseRadius
            topRightRadius: UserInterface.innerRadius
            bottomRightRadius: UserInterface.innerRadius
            backgroundColor: Theme.overlayBackdrop
            inactiveHoverColor: Theme.subtleTint
            interactive: !BluetoothService.pendingConnectAction
            opacity: BluetoothService.pendingConnectAction ? 0.45 : 1.0
            onClicked: {
              BluetoothService.detailsTargetAddress = btRowWrap.modelData.address || "";
              viewStack.push(Qt.resolvedUrl("BluetoothDetailsView.qml"));
            }

            Behavior on opacity {
              EffectAnimation {}
            }
          }

          InteractiveSurface {
            interactive: !btRowWrap.otherConnecting
            opacity: btRowWrap.otherConnecting ? 0.45 : 1.0
            Layout.preferredHeight: root.actionButtonSize
            implicitWidth: actionRow.implicitWidth + root.sectionSpace * 4
            topLeftRadius: (btRowWrap.paired || btRowWrap.isConfirmPrompt) ? UserInterface.innerRadius : UserInterface.baseRadius
            bottomLeftRadius: (btRowWrap.paired || btRowWrap.isConfirmPrompt) ? UserInterface.innerRadius : UserInterface.baseRadius
            topRightRadius: btRowWrap.paired ? UserInterface.innerRadius : UserInterface.baseRadius
            bottomRightRadius: btRowWrap.paired ? UserInterface.innerRadius : UserInterface.baseRadius
            color: Theme.overlayBackdrop
            hoverColor: Theme.subtleTint
            rippleColor: Theme.primary
            pressedScale: 0.96
            onClicked: {
              if (btRowWrap.isConfirmPrompt || btRowWrap.isPinPrompt)
                BluetoothService.respondPairingConfirm(false);
              else
                BluetoothService.toggleDeviceConnection(btRowWrap.modelData);
            }

            Behavior on opacity {
              EffectAnimation {}
            }

            RowLayout {
              id: actionRow
              anchors.centerIn: parent
              spacing: 0

              Text {
                text: (btRowWrap.isConnecting || btRowWrap.isConfirmPrompt || btRowWrap.isPinPrompt) ? "Cancel" : (btRowWrap.connected ? "Disconnect" : "Connect")
                font.family: UserInterface.textFont
                font.pixelSize: UserInterface.size(root.winW, root.winH, "labelMedium")
                font.weight: Font.DemiBold
                color: Theme.text
              }
            }
          }

          ConfirmActions {
            visible: btRowWrap.paired && !btRowWrap.isConfirmPrompt && !btRowWrap.isPinPrompt
            actionEnabled: !BluetoothService.pendingConnectAction
            opacity: BluetoothService.pendingConnectAction ? 0.45 : 1.0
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
            onConfirmed: BluetoothService.removeDevice(btRowWrap.modelData)

            Behavior on opacity {
              EffectAnimation {}
            }
          }
        }
      }

      Loader {
        active: btRowWrap.isPinPrompt
        anchors {
          left: parent.left
          right: parent.right
          top: btRow.bottom
          topMargin: root.gutterSpace
        }
        height: root.actionButtonSize

        sourceComponent: RowLayout {
          spacing: Math.max(2, root.gutterSpace)

          Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: root.actionButtonSize
            topLeftRadius: UserInterface.baseRadius
            bottomLeftRadius: UserInterface.baseRadius
            topRightRadius: UserInterface.innerRadius
            bottomRightRadius: UserInterface.innerRadius
            color: Theme.overlayBackdrop

            TextInput {
              id: pinInput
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
              Component.onCompleted: Qt.callLater(() => forceActiveFocus())
              onAccepted: {
                if (text.trim().length > 0)
                  BluetoothService.respondPairingPin(text);
                text = "";
              }

              Text {
                anchors.fill: parent
                verticalAlignment: TextInput.AlignVCenter
                text: "PIN / Passkey"
                font: pinInput.font
                color: Theme.muted
                visible: pinInput.text.length === 0
              }
            }
          }

          IconButton {
            id: submitPinBtn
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
            topRightRadius: UserInterface.baseRadius
            bottomRightRadius: UserInterface.baseRadius
            interactive: pinInput.text.trim().length > 0
            opacity: submitPinBtn.interactive ? 1.0 : 0.45
            onClicked: {
              BluetoothService.respondPairingPin(pinInput.text);
              pinInput.text = "";
            }

            Behavior on opacity {
              EffectAnimation {}
            }
          }
        }
      }
    }
  }

  ViewStack {
    id: viewStack
    anchors.fill: parent
    winW: root.winW
    winH: root.winH

    Component.onCompleted: {
      const saved = SettingsService.tabSubView("bluetooth");
      if (saved.length > 0)
        push(saved);
    }

    onActiveSubViewChanged: {
      SettingsService.setTabSubView("bluetooth", activeSubView ? subViewSource : "");
    }

    Flickable {
      id: btFlick
      anchors.fill: parent
      contentWidth: width
      contentHeight: sectionsColumn.implicitHeight
      clip: true

      SmoothScroll {
        view: btFlick
      }

      ColumnLayout {
        id: sectionsColumn
        width: btFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: BluetoothService.available ? BluetoothService.iconName : "bluetooth_disabled"
          title: "Bluetooth"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: BluetoothService.available ? (BluetoothService.powered ? "bluetooth" : "bluetooth_disabled") : "bluetooth_disabled"
            title: "Bluetooth"
            subtitle: BluetoothService.available
              ? "Enable or disable the Bluetooth adapter"
              : "No Bluetooth adapter detected"
            subtitleColor: Theme.muted

            Toggle {
              visible: BluetoothService.available
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: BluetoothService.powered
              onToggled: BluetoothService.togglePower()
            }
          }

          Item {
            id: aliasRowWrap
            visible: BluetoothService.available
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight
            readonly property real editorInputWidth: Math.max(140, Math.min(220, Math.round(root.winW * 0.14)))

            SettingsRow {
              anchors.fill: parent
              winW: root.winW
              winH: root.winH
              icon: "badge"
              title: "Device Name"
              subtitle: BluetoothService.aliasError.length > 0
                ? BluetoothService.aliasError
                : (BluetoothService.adapterAlias.length > 0 ? BluetoothService.adapterAlias : "Name visible to other Bluetooth devices")
              subtitleColor: BluetoothService.aliasError.length > 0 ? Theme.error : Theme.muted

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
                opacity: root.editingAlias ? 0.0 : 1.0
                interactive: !root.editingAlias
                onClicked: {
                  aliasInput.text = "";
                  root.editingAlias = true;
                  Qt.callLater(() => {
                    if (root.editingAlias)
                      aliasInput.forceActiveFocus();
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
              id: aliasEditorClip
              anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
              }
              width: aliasRowWrap.editorInputWidth + (root.actionButtonSize * 2) + (Math.max(2, root.gutterSpace) * 2)
              height: root.actionButtonSize
              clip: true
              visible: aliasEditorRow.opacity > 0.01

              RowLayout {
                id: aliasEditorRow
                anchors.fill: parent
                spacing: Math.max(2, root.gutterSpace)
                opacity: root.editingAlias ? 1.0 : 0.0
                transform: Translate {
                  x: root.editingAlias ? 0 : 28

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
                    id: aliasInput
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
                    enabled: root.editingAlias
                    text: ""
                    onAccepted: {
                      const trimmed = text.trim();
                      if (trimmed.length > 0)
                        BluetoothService.setAdapterAlias(trimmed);
                      text = "";
                      root.editingAlias = false;
                      focus = false;
                    }
                    Keys.onEscapePressed: event => {
                      text = "";
                      root.editingAlias = false;
                      focus = false;
                      event.accepted = true;
                    }

                    Text {
                      anchors.fill: parent
                      verticalAlignment: TextInput.AlignVCenter
                      text: "Device name"
                      font: aliasInput.font
                      color: Theme.muted
                      visible: aliasInput.text.length === 0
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
                  interactive: root.editingAlias && aliasInput.text.trim().length > 0 && aliasInput.text.trim() !== BluetoothService.adapterAlias
                  opacity: interactive ? 1.0 : 0.45
                  onClicked: {
                    BluetoothService.setAdapterAlias(aliasInput.text);
                    aliasInput.text = "";
                    root.editingAlias = false;
                    aliasInput.focus = false;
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
                  interactive: root.editingAlias
                  onClicked: {
                    aliasInput.text = "";
                    root.editingAlias = false;
                    aliasInput.focus = false;
                  }
                }
              }
            }
          }

          Item {
            id: discoverableRowWrap
            readonly property bool shown: BluetoothService.available && BluetoothService.powered
            Layout.fillWidth: true
            Layout.preferredHeight: shown ? root.rowHeight : 0
            clip: true
            opacity: shown ? 1.0 : 0.0
            visible: opacity > 0.01

            Behavior on Layout.preferredHeight {
              SpatialAnimation {}
            }
            Behavior on opacity {
              EffectAnimation {}
            }

            SettingsRow {
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.top: parent.top
              height: root.rowHeight
              winW: root.winW
              winH: root.winH
              icon: "visibility"
              title: "Discoverable"
              subtitle: "Allow other devices to find this computer"

              Toggle {
                winW: root.winW
                winH: root.winH
                leftText: "Off"
                rightText: "On"
                checked: BluetoothService.discoverable
                onToggled: BluetoothService.toggleDiscoverable()
              }
            }
          }

          Item {
            id: hideUnnamedRowWrap
            readonly property bool shown: BluetoothService.available && BluetoothService.powered
            Layout.fillWidth: true
            Layout.preferredHeight: shown ? root.rowHeight : 0
            clip: true
            opacity: shown ? 1.0 : 0.0
            visible: opacity > 0.01

            Behavior on Layout.preferredHeight {
              SpatialAnimation {}
            }
            Behavior on opacity {
              EffectAnimation {}
            }

            SettingsRow {
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.top: parent.top
              height: root.rowHeight
              winW: root.winW
              winH: root.winH
              icon: "filter_list"
              title: "Hide Unnamed Devices"
              subtitle: "Filter out raw Bluetooth addresses while scanning"

              Toggle {
                winW: root.winW
                winH: root.winH
                leftText: "Off"
                rightText: "On"
                checked: BluetoothService.hideUnnamedDevices
                onToggled: nextVal => {
                  BluetoothService.hideUnnamedDevices = nextVal;
                }
              }
            }
          }
        }

        Item {
          id: pairedSectionWrap
          readonly property bool shown: BluetoothService.available && BluetoothService.powered && BluetoothService.pairedDevices.length > 0
          Layout.fillWidth: true
          Layout.preferredHeight: shown ? pairedSection.implicitHeight : 0
          clip: true
          opacity: shown ? 1.0 : 0.0
          visible: opacity > 0.01

          Behavior on Layout.preferredHeight {
            SpatialAnimation {}
          }
          Behavior on opacity {
            EffectAnimation {}
          }

          SettingsSection {
            id: pairedSection
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            winW: root.winW
            winH: root.winH
            icon: "bluetooth_connected"
            title: "Paired Devices"

            AnimatedListView {
              id: pairedList
              animationsEnabled: SettingsService.isOpen && BluetoothService.powered
              Layout.fillWidth: true
              Layout.preferredHeight: contentHeight
              interactive: false
              clip: false
              spacing: root.gutterSpace
              model: ScriptModel {
                values: BluetoothService.pairedDevices
                objectProp: "address"
              }
              delegate: deviceRowDelegate
            }
          }
        }

        Item {
          id: devicesSectionWrap
          readonly property bool shown: BluetoothService.available && BluetoothService.powered
          Layout.fillWidth: true
          Layout.preferredHeight: shown ? devicesSection.implicitHeight : 0
          clip: true
          opacity: shown ? 1.0 : 0.0
          visible: opacity > 0.01

          Behavior on Layout.preferredHeight {
            SpatialAnimation {}
          }
          Behavior on opacity {
            EffectAnimation {}
          }

          SettingsSection {
            id: devicesSection
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            winW: root.winW
            winH: root.winH
            icon: "devices"
            title: "Available Devices"
            headerAction: IconButton {
              width: root.actionButtonSize
              height: root.actionButtonSize
              winW: root.winW
              winH: root.winH
              icon: "refresh"
              buttonSize: root.actionButtonSize
              iconSize: root.iconSize
              loading: BluetoothService.scanning
              onClicked: BluetoothService.toggleScan()
            }

            ColumnLayout {
              visible: BluetoothService.availableDevices.length === 0
              Layout.fillWidth: true
              Layout.topMargin: root.sectionSpace
              Layout.bottomMargin: root.sectionSpace
              spacing: root.sectionSpace

              EmptyState {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignHCenter
                winW: root.winW
                winH: root.winH
                icon: ""
                title: BluetoothService.scanning ? "Scanning for devices..." : "No devices found"
                titleSize: root.labelFontSize
                titleColor: Theme.muted
              }
            }

            AnimatedListView {
              id: btList
              visible: BluetoothService.availableDevices.length > 0
              animationsEnabled: SettingsService.isOpen && BluetoothService.powered
              Layout.fillWidth: true
              Layout.preferredHeight: contentHeight
              interactive: false
              clip: false
              spacing: root.gutterSpace
              model: ScriptModel {
                values: BluetoothService.availableDevices
                objectProp: "address"
              }
              delegate: deviceRowDelegate
            }
          }
        }
      }
    }
  }
}
