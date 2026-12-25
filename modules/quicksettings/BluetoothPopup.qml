pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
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
  readonly property real headerFontSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property real iconSize: UserInterface.size(winW, winH, "bodyWide")
  readonly property real labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property real subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property real actionSize: UserInterface.size(winW, winH, "titleLarge")

  ColumnLayout {
    anchors {
      fill: parent
      margins: btRoot.layoutSpace
    }
    spacing: btRoot.sectionSpace

    RowLayout {
      Layout.fillWidth: true
      spacing: btRoot.sectionSpace

      Rectangle {
        Layout.preferredWidth: btRoot.actionSize
        Layout.preferredHeight: btRoot.actionSize
        radius: UserInterface.baseRadius
        color: Theme.surface

        HoverPlate {
          radius: parent.radius
          surfaceColor: Theme.overlay
          hovered: btBackMouse.containsMouse
          pressed: btBackMouse.pressed
          pressedScale: 0.94
        }

        Text {
          anchors.centerIn: parent
          text: "arrow_back"
          font.family: UserInterface.iconFont
          font.pixelSize: btRoot.iconSize
          color: Theme.text
        }

        Ripple {
          id: btBackRipple
          cornerRadius: parent.radius
          rippleColor: Theme.primary
        }

        MouseArea {
          id: btBackMouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onPressed: mouse => btBackRipple.trigger(mouse.x, mouse.y)
          onClicked: QuickSettingsService.closePopups()
        }
      }

      Text {
        Layout.fillWidth: true
        text: "Bluetooth Devices"
        font.family: UserInterface.textFont
        font.pixelSize: btRoot.headerFontSize
        font.weight: Font.Bold
        color: Theme.text
        verticalAlignment: Text.AlignVCenter
      }

      Rectangle {
        Layout.preferredWidth: btRoot.actionSize
        Layout.preferredHeight: btRoot.actionSize
        radius: UserInterface.baseRadius
        color: Theme.surface

        HoverPlate {
          radius: parent.radius
          surfaceColor: Theme.overlay
          hovered: btScanMouse.containsMouse
          pressed: btScanMouse.pressed
          pressedScale: 0.94
        }

        Text {
          anchors.centerIn: parent
          text: "refresh"
          font.family: UserInterface.iconFont
          font.pixelSize: btRoot.iconSize
          color: BluetoothService.scanning ? Theme.primary : Theme.text
        }

        Ripple {
          id: btScanRipple
          cornerRadius: parent.radius
          rippleColor: Theme.primary
        }

        MouseArea {
          id: btScanMouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onPressed: mouse => btScanRipple.trigger(mouse.x, mouse.y)
          onClicked: BluetoothService.toggleScan()
        }
      }
    }

    Text {
      visible: !BluetoothService.powered || (BluetoothService.devices.length === 0 && !BluetoothService.scanning)
      Layout.fillWidth: true
      Layout.fillHeight: true
      horizontalAlignment: Text.AlignHCenter
      verticalAlignment: Text.AlignVCenter
      text: !BluetoothService.powered ? "Bluetooth is turned off" : "No devices found"
      font.family: UserInterface.textFont
      font.pixelSize: btRoot.labelFontSize
      color: Theme.muted
    }

    Text {
      visible: BluetoothService.powered && BluetoothService.devices.length === 0 && BluetoothService.scanning
      Layout.fillWidth: true
      Layout.fillHeight: true
      horizontalAlignment: Text.AlignHCenter
      verticalAlignment: Text.AlignVCenter
      text: "Scanning..."
      font.family: UserInterface.textFont
      font.pixelSize: btRoot.labelFontSize
      color: Theme.muted
    }

    ListView {
      id: btList
      visible: BluetoothService.powered && BluetoothService.devices.length > 0
      Layout.fillWidth: true
      Layout.fillHeight: true
      spacing: btRoot.gutterSpace
      model: BluetoothService.devices

      SmoothScroll {}

      delegate: Rectangle {
        id: btRow
        required property var modelData

        width: btList.width
        height: UserInterface.size(btRoot.winW, btRoot.winH, "headlineSmall")
        radius: UserInterface.baseRadius
        color: modelData.connected ? Theme.primary : Theme.surface

        readonly property color fgColor: modelData.connected ? Theme.background : Theme.text
        readonly property color subColor: modelData.connected ? Theme.background : Theme.muted
        readonly property string displayName: modelData.name || modelData.deviceName || modelData.address || "Unknown device"

        HoverPlate {
          radius: btRow.radius
          surfaceColor: Theme.overlay
          hovered: btMouse.containsMouse && !btRow.modelData.connected
          pressed: btMouse.pressed && !btRow.modelData.connected
          pressedScale: 0.98
        }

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
        }

        Ripple {
          id: btRipple
          cornerRadius: btRow.radius
          rippleColor: btRow.modelData.connected ? Theme.background : Theme.primary
        }

        MouseArea {
          id: btMouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onPressed: mouse => btRipple.trigger(mouse.x, mouse.y)
          onClicked: BluetoothService.toggleDeviceConnection(btRow.modelData)
        }
      }
    }
  }
}
