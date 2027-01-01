pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.services
import qs.configs

Item {
  id: btRoot
  property real winW: 0
  property real winH: 0

  readonly property real layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property real sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property real gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property real iconSize: UserInterface.size(winW, winH, "bodyWide")
  readonly property real labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property real subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property real actionSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property real listRowHeight: UserInterface.size(winW, winH, "headlineMedium")
  readonly property real rowActionSize: UserInterface.size(winW, winH, "titleSmall")

  ColumnLayout {
    anchors {
      fill: parent
      margins: btRoot.layoutSpace
    }
    spacing: btRoot.sectionSpace

    Header {
      winW: btRoot.winW
      winH: btRoot.winH
      title: "Bluetooth Devices"
      titleRole: "bodyLarge"
      onBackClicked: QuickSettingsService.closePopups()

      IconButton {
        winW: btRoot.winW
        winH: btRoot.winH
        icon: "refresh"
        buttonSize: btRoot.actionSize
        iconSize: btRoot.iconSize
        backgroundColor: Theme.surfaceBackdrop
        loading: BluetoothService.scanning
        onClicked: BluetoothService.toggleScan()
      }
    }

    ColumnLayout {
      visible: !BluetoothService.powered || (BluetoothService.devices.length === 0 && !BluetoothService.scanning)
      Layout.fillWidth: true
      Layout.fillHeight: true
      spacing: btRoot.sectionSpace

      Item {
        Layout.fillHeight: true
      }

      EmptyState {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignHCenter
        winW: btRoot.winW
        winH: btRoot.winH
        icon: !BluetoothService.powered ? "bluetooth_disabled" : "bluetooth_searching"
        title: !BluetoothService.powered ? "Bluetooth is turned off" : "No devices found"
        titleSize: btRoot.labelFontSize
        titleColor: Theme.muted
      }

      InteractiveSurface {
        visible: !BluetoothService.powered
        Layout.alignment: Qt.AlignHCenter
        implicitWidth: turnOnBtLabel.implicitWidth + (btRoot.layoutSpace * 2)
        implicitHeight: btRoot.actionSize
        radius: UserInterface.baseRadius
        color: Theme.primary
        hoverColor: Qt.lighter(Theme.primary, 1.1)
        rippleColor: Theme.background
        pressedScale: 0.96
        onClicked: BluetoothService.togglePower()

        Text {
          id: turnOnBtLabel
          anchors.centerIn: parent
          text: "Turn on"
          font.family: UserInterface.textFont
          font.pixelSize: btRoot.labelFontSize
          font.weight: Font.DemiBold
          color: Theme.background
        }
      }

      Item {
        Layout.fillHeight: true
      }
    }

    ColumnLayout {
      visible: BluetoothService.powered && BluetoothService.devices.length === 0 && BluetoothService.scanning
      Layout.fillWidth: true
      Layout.fillHeight: true
      spacing: btRoot.sectionSpace

      Item {
        Layout.fillHeight: true
      }

      LoadingIndicator {
        Layout.alignment: Qt.AlignHCenter
        iconSize: btRoot.actionSize
        running: BluetoothService.scanning
      }

      EmptyState {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignHCenter
        winW: btRoot.winW
        winH: btRoot.winH
        title: "Scanning..."
        titleSize: btRoot.labelFontSize
        titleColor: Theme.muted
      }

      Item {
        Layout.fillHeight: true
      }
    }

    AnimatedListView {
      id: btList
      visible: BluetoothService.powered && BluetoothService.devices.length > 0
      animationsEnabled: QuickSettingsService.isOpen
      Layout.fillWidth: true
      Layout.fillHeight: true
      spacing: btRoot.gutterSpace
      model: ScriptModel {
        values: BluetoothService.devices
        objectProp: "address"
      }

      SmoothScroll {}

      delegate: InteractiveSurface {
        id: btRow
        required property var modelData

        width: btList.width
        height: btRoot.listRowHeight
        radius: UserInterface.baseRadius
        color: modelData.connected ? Theme.primaryTint : Theme.surfaceBackdrop
        hoverColor: Theme.subtleTint
        showHover: !btRow.modelData.connected
        rippleColor: Theme.primary
        pressedScale: 0.98
        onClicked: BluetoothService.toggleDeviceConnection(btRow.modelData)

        readonly property color fgColor: modelData.connected ? Theme.primary : Theme.text
        readonly property color subColor: modelData.connected ? Theme.primary : Theme.muted
        readonly property string displayName: modelData.name || modelData.deviceName || modelData.address || "Unknown device"

        RowLayout {
          anchors {
            fill: parent
            leftMargin: btRoot.sectionSpace
            rightMargin: btRoot.sectionSpace
          }
          spacing: btRoot.sectionSpace

          Text {
            text: BluetoothService.deviceIcon(btRow.modelData)
            font.family: UserInterface.iconFont
            font.pixelSize: btRoot.iconSize
            color: btRow.fgColor
          }

          ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Text {
              Layout.fillWidth: true
              text: btRow.displayName
              elide: Text.ElideRight
              font.family: UserInterface.textFont
              font.pixelSize: btRoot.labelFontSize
              font.weight: Font.DemiBold
              color: btRow.fgColor
            }

            Text {
              readonly property string statusText: BluetoothService.deviceStatusText(btRow.modelData)
              visible: statusText.length > 0
              Layout.fillWidth: true
              text: statusText
              elide: Text.ElideRight
              font.family: UserInterface.textFont
              font.pixelSize: btRoot.subLabelFontSize
              color: btRow.subColor
              opacity: 0.85
            }
          }

          ConfirmActions {
            visible: Boolean(btRow.modelData.paired)
            winW: btRoot.winW
            winH: btRoot.winH
            btnSize: btRoot.rowActionSize
            idleBackgroundColor: "transparent"
            idleHoverColor: btRow.modelData.connected ? Theme.primaryTint : Theme.overlayBackdrop
            idleRippleColor: Theme.primary
            idleIconColor: btRow.subColor
            idleHoverIconColor: Theme.error
            onConfirmed: BluetoothService.removeDevice(btRow.modelData)
          }
        }
      }
    }
  }
}
