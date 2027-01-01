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

  signal backClicked

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int inputHeight: UserInterface.size(winW, winH, "titleLarge")
  readonly property int inputFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property int inputWidth: Math.round(UserInterface.size(winW, winH, "displayMega") * 2.6)

  readonly property string ifaceName: NetworkSettingsService.ifaceName
  readonly property string ifaceType: NetworkSettingsService.ifaceType
  readonly property string stateText: NetworkSettingsService.stateText
  readonly property string connectionName: NetworkSettingsService.connectionName
  readonly property string macAddress: NetworkSettingsService.macAddress
  readonly property string ipv4Address: NetworkSettingsService.ipv4Address
  readonly property string ipv4Gateway: NetworkSettingsService.ipv4Gateway
  readonly property string ipv4Dns: NetworkSettingsService.ipv4Dns
  readonly property string ipv6Address: NetworkSettingsService.ipv6Address
  readonly property string linkSpeed: NetworkSettingsService.linkSpeed
  readonly property string signalText: NetworkSettingsService.signalText
  readonly property string securityText: NetworkSettingsService.securityText
  readonly property bool autoConnect: NetworkSettingsService.autoConnect
  readonly property string meteredMode: NetworkSettingsService.meteredMode
  readonly property string macMode: NetworkSettingsService.macMode
  readonly property string boundMacAddress: NetworkSettingsService.boundMacAddress
  readonly property var availableMacOptions: NetworkSettingsService.availableMacOptions
  readonly property string ipv4Method: NetworkSettingsService.ipv4Method
  readonly property string ipv4CustomAddress: NetworkSettingsService.ipv4CustomAddress
  readonly property string ipv4CustomGateway: NetworkSettingsService.ipv4CustomGateway
  readonly property string ipv4CustomDns: NetworkSettingsService.ipv4CustomDns
  readonly property string ipv6Method: NetworkSettingsService.ipv6Method
  readonly property string ipv6CustomAddress: NetworkSettingsService.ipv6CustomAddress
  readonly property string ipv6CustomGateway: NetworkSettingsService.ipv6CustomGateway
  readonly property string ipv6CustomDns: NetworkSettingsService.ipv6CustomDns
  readonly property string targetSsid: NetworkSettingsService.targetSsid
  readonly property bool isTargetOther: NetworkSettingsService.isTargetOther

  readonly property var ipv4MethodOptions: [
    { value: "auto", label: "Auto" },
    { value: "manual", label: "Manual" }
  ]

  readonly property var ipv6MethodOptions: [
    { value: "auto", label: "Auto" },
    { value: "manual", label: "Manual" },
    { value: "disabled", label: "Off" }
  ]

  readonly property var meteredOptions: [
    { value: "unknown", label: "Auto" },
    { value: "yes", label: "Yes" },
    { value: "no", label: "No" }
  ]

  readonly property var macModeOptions: [
    { value: "preserve", label: "Preserve" },
    { value: "permanent", label: "Permanent" },
    { value: "stable", label: "Stable" },
    { value: "random", label: "Random" }
  ]

  function setIpv6Method(nextValue: string): void { NetworkSettingsService.setIpv6Method(nextValue); }
  function saveIpv6Address(raw: string): void { NetworkSettingsService.saveIpv6Address(raw); }
  function saveIpv6Gateway(raw: string): void { NetworkSettingsService.saveIpv6Gateway(raw); }
  function saveIpv6Dns(raw: string): void { NetworkSettingsService.saveIpv6Dns(raw); }
  function setIpv4Method(nextValue: string): void { NetworkSettingsService.setIpv4Method(nextValue); }
  function saveIpv4Address(raw: string): void { NetworkSettingsService.saveIpv4Address(raw); }
  function saveIpv4Gateway(raw: string): void { NetworkSettingsService.saveIpv4Gateway(raw); }
  function saveIpv4Dns(raw: string): void { NetworkSettingsService.saveIpv4Dns(raw); }
  function setAutoConnect(nextValue: bool): void { NetworkSettingsService.setAutoConnect(nextValue); }
  function setMeteredMode(nextValue: string): void { NetworkSettingsService.setMeteredMode(nextValue); }
  function setMacMode(nextValue: string): void { NetworkSettingsService.setMacMode(nextValue); }
  function setBoundMacAddress(nextValue: string): void { NetworkSettingsService.setBoundMacAddress(nextValue); }

  Component.onCompleted: NetworkSettingsService.refreshDetails()

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: root.isTargetOther ? root.targetSsid : "Network Details"
      onBackClicked: root.backClicked()
    }

    Flickable {
      id: detailsFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: pageColumn.implicitHeight
      clip: true

      SmoothScroll {
        view: detailsFlick
      }

      ColumnLayout {
        id: pageColumn
        width: detailsFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          visible: root.connectionName.length > 0
          winW: root.winW
          winH: root.winH
          icon: "tune"
          title: "Options"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "autorenew"
            title: "Auto-Connect"
            subtitle: "Connect automatically when in range"

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: root.autoConnect
              onToggled: nextVal => root.setAutoConnect(nextVal)
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "data_usage"
            title: "Metered Connection"
            subtitle: "Limit background data usage on this network"

            SegmentedControl {
              winW: root.winW
              winH: root.winH
              segmentColor: Theme.overlayBackdrop
              hoverColor: Theme.subtleTint
              options: root.meteredOptions
              value: root.meteredMode
              onSelected: nextVal => root.setMeteredMode(nextVal)
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "shield"
            title: "MAC Address"
            subtitle: {
              if (root.macMode === "permanent")
                return "Hardware MAC (best for MAC filtering) · applies on reconnect";
              if (/^([0-9a-f]{2}:){5}[0-9a-f]{2}$/.test(root.macMode))
                return "Custom: " + root.macMode.toUpperCase() + " · applies on reconnect";
              return "Applies on next reconnect";
            }

            SegmentedControl {
              winW: root.winW
              winH: root.winH
              segmentColor: Theme.overlayBackdrop
              hoverColor: Theme.subtleTint
              options: root.macModeOptions
              value: root.macMode
              onSelected: nextVal => root.setMacMode(nextVal)
            }
          }

          SettingsRow {
            visible: root.availableMacOptions.length > 1
            winW: root.winW
            winH: root.winH
            icon: "devices"
            title: "Device MAC"
            subtitle: "Bind this profile to a specific interface"

            Selector {
              winW: root.winW
              winH: root.winH
              options: root.availableMacOptions
              value: root.boundMacAddress
              onChanged: nextVal => root.setBoundMacAddress(nextVal)
            }
          }
        }

        SettingsSection {
          visible: root.connectionName.length > 0
          winW: root.winW
          winH: root.winH
          icon: "dns"
          title: "IPv4 & DNS"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "settings_ethernet"
            title: "IPv4 Method"
            subtitle: "Applies on next reconnect"

            SegmentedControl {
              winW: root.winW
              winH: root.winH
              segmentColor: Theme.overlayBackdrop
              hoverColor: Theme.subtleTint
              options: root.ipv4MethodOptions
              value: root.ipv4Method
              onSelected: nextVal => root.setIpv4Method(nextVal)
            }
          }

          Item {
            id: staticIpWrap
            readonly property bool shown: root.ipv4Method === "manual"
            Layout.fillWidth: true
            Layout.preferredHeight: shown ? (root.rowHeight * 2 + root.sectionSpace) : 0
            clip: true
            opacity: shown ? 1.0 : 0.0
            visible: opacity > 0.01

            Behavior on Layout.preferredHeight {
              SpatialAnimation {}
            }
            Behavior on opacity {
              EffectAnimation {}
            }

            ColumnLayout {
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.top: parent.top
              spacing: root.sectionSpace

              SettingsRow {
                height: root.rowHeight
                winW: root.winW
                winH: root.winH
                icon: "lan"
                title: "Static IPv4"
                subtitle: "CIDR format, e.g. 192.168.1.50/24"

                Rectangle {
                  Layout.preferredWidth: root.inputWidth
                  Layout.preferredHeight: root.inputHeight
                  radius: UserInterface.baseRadius
                  color: Theme.overlayBackdrop

                  TextInput {
                    id: addrInput
                    anchors {
                      fill: parent
                      leftMargin: root.sectionSpace
                      rightMargin: root.sectionSpace
                    }
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.ipv4CustomAddress
                    color: Theme.text
                    selectionColor: Theme.primary
                    selectedTextColor: Theme.background
                    font.family: UserInterface.textFont
                    font.pixelSize: root.inputFontSize
                    clip: true
                    selectByMouse: true
                    onEditingFinished: root.saveIpv4Address(text)

                    Text {
                      anchors.fill: parent
                      verticalAlignment: Text.AlignVCenter
                      visible: addrInput.text.length === 0
                      text: "192.168.1.50/24"
                      font.family: UserInterface.textFont
                      font.pixelSize: root.inputFontSize
                      color: Theme.muted
                    }
                  }
                }
              }

              SettingsRow {
                height: root.rowHeight
                winW: root.winW
                winH: root.winH
                icon: "alt_route"
                title: "Gateway"
                subtitle: "Router address, e.g. 192.168.1.1"

                Rectangle {
                  Layout.preferredWidth: root.inputWidth
                  Layout.preferredHeight: root.inputHeight
                  radius: UserInterface.baseRadius
                  color: Theme.overlayBackdrop

                  TextInput {
                    id: gwInput
                    anchors {
                      fill: parent
                      leftMargin: root.sectionSpace
                      rightMargin: root.sectionSpace
                    }
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.ipv4CustomGateway
                    color: Theme.text
                    selectionColor: Theme.primary
                    selectedTextColor: Theme.background
                    font.family: UserInterface.textFont
                    font.pixelSize: root.inputFontSize
                    clip: true
                    selectByMouse: true
                    onEditingFinished: root.saveIpv4Gateway(text)

                    Text {
                      anchors.fill: parent
                      verticalAlignment: Text.AlignVCenter
                      visible: gwInput.text.length === 0
                      text: "192.168.1.1"
                      font.family: UserInterface.textFont
                      font.pixelSize: root.inputFontSize
                      color: Theme.muted
                    }
                  }
                }
              }
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "dns"
            title: "Custom DNS"
            subtitle: "Leave blank for automatic DNS"

            Rectangle {
              Layout.preferredWidth: root.inputWidth
              Layout.preferredHeight: root.inputHeight
              radius: UserInterface.baseRadius
              color: Theme.overlayBackdrop

              TextInput {
                id: dnsInput
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                verticalAlignment: TextInput.AlignVCenter
                text: root.ipv4CustomDns
                color: Theme.text
                selectionColor: Theme.primary
                selectedTextColor: Theme.background
                font.family: UserInterface.textFont
                font.pixelSize: root.inputFontSize
                clip: true
                selectByMouse: true
                onEditingFinished: root.saveIpv4Dns(text)

                Text {
                  anchors.fill: parent
                  verticalAlignment: Text.AlignVCenter
                  visible: dnsInput.text.length === 0
                  text: "1.1.1.1, 8.8.8.8"
                  font.family: UserInterface.textFont
                  font.pixelSize: root.inputFontSize
                  color: Theme.muted
                }
              }
            }
          }
        }

        SettingsSection {
          visible: root.connectionName.length > 0
          winW: root.winW
          winH: root.winH
          icon: "public"
          title: "IPv6 & DNS"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "settings_ethernet"
            title: "IPv6 Method"
            subtitle: "Applies on next reconnect"

            SegmentedControl {
              winW: root.winW
              winH: root.winH
              segmentColor: Theme.overlayBackdrop
              hoverColor: Theme.subtleTint
              options: root.ipv6MethodOptions
              value: root.ipv6Method
              onSelected: nextVal => root.setIpv6Method(nextVal)
            }
          }

          Item {
            id: staticIpv6Wrap
            readonly property bool shown: root.ipv6Method === "manual"
            Layout.fillWidth: true
            Layout.preferredHeight: shown ? (root.rowHeight * 2 + root.sectionSpace) : 0
            clip: true
            opacity: shown ? 1.0 : 0.0
            visible: opacity > 0.01

            Behavior on Layout.preferredHeight {
              SpatialAnimation {}
            }
            Behavior on opacity {
              EffectAnimation {}
            }

            ColumnLayout {
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.top: parent.top
              spacing: root.sectionSpace

              SettingsRow {
                height: root.rowHeight
                winW: root.winW
                winH: root.winH
                icon: "lan"
                title: "Static IPv6"
                subtitle: "CIDR format, e.g. 2001:db8::10/64"

                Rectangle {
                  Layout.preferredWidth: root.inputWidth
                  Layout.preferredHeight: root.inputHeight
                  radius: UserInterface.baseRadius
                  color: Theme.overlayBackdrop

                  TextInput {
                    id: addr6Input
                    anchors {
                      fill: parent
                      leftMargin: root.sectionSpace
                      rightMargin: root.sectionSpace
                    }
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.ipv6CustomAddress
                    color: Theme.text
                    selectionColor: Theme.primary
                    selectedTextColor: Theme.background
                    font.family: UserInterface.textFont
                    font.pixelSize: root.inputFontSize
                    clip: true
                    selectByMouse: true
                    onEditingFinished: root.saveIpv6Address(text)

                    Text {
                      anchors.fill: parent
                      verticalAlignment: Text.AlignVCenter
                      visible: addr6Input.text.length === 0
                      text: "2001:db8::10/64"
                      font.family: UserInterface.textFont
                      font.pixelSize: root.inputFontSize
                      color: Theme.muted
                    }
                  }
                }
              }

              SettingsRow {
                height: root.rowHeight
                winW: root.winW
                winH: root.winH
                icon: "alt_route"
                title: "Gateway"
                subtitle: "Router IPv6 address"

                Rectangle {
                  Layout.preferredWidth: root.inputWidth
                  Layout.preferredHeight: root.inputHeight
                  radius: UserInterface.baseRadius
                  color: Theme.overlayBackdrop

                  TextInput {
                    id: gw6Input
                    anchors {
                      fill: parent
                      leftMargin: root.sectionSpace
                      rightMargin: root.sectionSpace
                    }
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.ipv6CustomGateway
                    color: Theme.text
                    selectionColor: Theme.primary
                    selectedTextColor: Theme.background
                    font.family: UserInterface.textFont
                    font.pixelSize: root.inputFontSize
                    clip: true
                    selectByMouse: true
                    onEditingFinished: root.saveIpv6Gateway(text)

                    Text {
                      anchors.fill: parent
                      verticalAlignment: Text.AlignVCenter
                      visible: gw6Input.text.length === 0
                      text: "2001:db8::1"
                      font.family: UserInterface.textFont
                      font.pixelSize: root.inputFontSize
                      color: Theme.muted
                    }
                  }
                }
              }
            }
          }

          SettingsRow {
            visible: root.ipv6Method !== "disabled"
            winW: root.winW
            winH: root.winH
            icon: "dns"
            title: "Custom IPv6 DNS"
            subtitle: "Leave blank for automatic DNS"

            Rectangle {
              Layout.preferredWidth: root.inputWidth
              Layout.preferredHeight: root.inputHeight
              radius: UserInterface.baseRadius
              color: Theme.overlayBackdrop

              TextInput {
                id: dns6Input
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                verticalAlignment: TextInput.AlignVCenter
                text: root.ipv6CustomDns
                color: Theme.text
                selectionColor: Theme.primary
                selectedTextColor: Theme.background
                font.family: UserInterface.textFont
                font.pixelSize: root.inputFontSize
                clip: true
                selectByMouse: true
                onEditingFinished: root.saveIpv6Dns(text)

                Text {
                  anchors.fill: parent
                  verticalAlignment: Text.AlignVCenter
                  visible: dns6Input.text.length === 0
                  text: "2606:4700:4700::1111"
                  font.family: UserInterface.textFont
                  font.pixelSize: root.inputFontSize
                  color: Theme.muted
                }
              }
            }
          }
        }

        SettingsSection {
          visible: root.ifaceName.length > 0
          winW: root.winW
          winH: root.winH
          icon: NetworkService.iconName
          title: "Connection"

          SettingsRow {
            visible: root.connectionName.length > 0
            winW: root.winW
            winH: root.winH
            icon: NetworkService.iconName
            title: "Network"
            subtitle: root.connectionName
          }

          SettingsRow {
            visible: root.ifaceType.length > 0
            winW: root.winW
            winH: root.winH
            icon: "info"
            title: "Type"
            subtitle: root.ifaceType + (root.ifaceName ? (" (" + root.ifaceName + ")") : "")
          }

          SettingsRow {
            visible: root.signalText.length > 0
            winW: root.winW
            winH: root.winH
            icon: "network_wifi"
            title: "Signal Strength"
            subtitle: root.signalText
          }

          SettingsRow {
            visible: root.linkSpeed.length > 0
            winW: root.winW
            winH: root.winH
            icon: "speed"
            title: "Link Speed"
            subtitle: root.linkSpeed
          }

          SettingsRow {
            visible: root.securityText.length > 0
            winW: root.winW
            winH: root.winH
            icon: "lock"
            title: "Security"
            subtitle: root.securityText
          }
        }

        SettingsSection {
          visible: root.ipv4Address.length > 0 || root.ipv4Gateway.length > 0 || root.ipv4Dns.length > 0 || root.ipv6Address.length > 0 || root.macAddress.length > 0
          winW: root.winW
          winH: root.winH
          icon: "router"
          title: "Addressing"

          SettingsRow {
            visible: root.ipv4Address.length > 0
            winW: root.winW
            winH: root.winH
            icon: "lan"
            title: "IPv4 Address"
            subtitle: root.ipv4Address
          }

          SettingsRow {
            visible: root.ipv4Gateway.length > 0
            winW: root.winW
            winH: root.winH
            icon: "alt_route"
            title: "Default Gateway"
            subtitle: root.ipv4Gateway
          }

          SettingsRow {
            visible: root.ipv4Dns.length > 0
            winW: root.winW
            winH: root.winH
            icon: "dns"
            title: "DNS"
            subtitle: root.ipv4Dns
          }

          SettingsRow {
            visible: root.ipv6Address.length > 0
            winW: root.winW
            winH: root.winH
            icon: "public"
            title: "IPv6 Address"
            subtitle: root.ipv6Address
          }

          SettingsRow {
            visible: root.macAddress.length > 0
            winW: root.winW
            winH: root.winH
            icon: "memory"
            title: "Hardware Address"
            subtitle: root.macAddress
          }
        }
      }
    }
  }
}
