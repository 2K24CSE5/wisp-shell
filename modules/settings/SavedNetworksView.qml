pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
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
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int actionButtonSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int iconSize: UserInterface.size(winW, winH, "bodyMedium")
  readonly property int labelFontSize: UserInterface.size(winW, winH, "bodyCompact")

  property var savedProfiles: []

  function refresh(): void {
    if (profilesProc.running)
      return;
    profilesProc.running = true;
  }

  function parseProfiles(raw: string): void {
    const lines = String(raw || "").split("\n");
    const list = [];
    const seen = {};
    for (let i = 0; i < lines.length; i++) {
      const line = lines[i].trim();
      if (!line)
        continue;
      const idx = line.lastIndexOf(":");
      if (idx <= 0)
        continue;
      const name = line.slice(0, idx).replace(/\\:/g, ":").trim();
      const type = line.slice(idx + 1).trim();
      if (type !== "802-11-wireless" || !name || seen[name])
        continue;
      seen[name] = true;
      list.push({ name: name });
    }
    list.sort((a, b) => {
      const aConn = a.name === NetworkService.ssid;
      const bConn = b.name === NetworkService.ssid;
      if (aConn !== bConn)
        return aConn ? -1 : 1;
      return a.name.localeCompare(b.name);
    });
    savedProfiles = list;
  }

  function isProfileInRange(name: string): bool {
    const nets = NetworkService.wifiNetworks;
    for (let i = 0; i < nets.length; i++) {
      if (nets[i].ssid === name)
        return true;
    }
    return false;
  }

  function forgetProfile(name: string): void {
    if (!name || forgetProc.running)
      return;
    forgetProc.command = ["nmcli", "connection", "delete", "id", name];
    forgetProc.running = true;
  }

  Component.onCompleted: refresh()

  Process {
    id: profilesProc
    command: ["nmcli", "-t", "-f", "NAME,TYPE", "connection", "show"]
    stdout: StdioCollector {
      onStreamFinished: root.parseProfiles(text)
    }
  }

  Process {
    id: forgetProc
    onExited: {
      NetworkService.rebuildNetworks();
      root.refresh();
    }
  }

  ViewStack {
    id: subStack
    anchors.fill: parent
    winW: root.winW
    winH: root.winH

    ColumnLayout {
      anchors.fill: parent
      spacing: root.layoutSpace

      Header {
        winW: root.winW
        winH: root.winH
        title: "Saved Networks"
        onBackClicked: root.backClicked()
      }

      Flickable {
        id: savedFlick
        Layout.fillWidth: true
        Layout.fillHeight: true
        contentWidth: width
        contentHeight: pageColumn.implicitHeight
        clip: true

        SmoothScroll {
          view: savedFlick
        }

        ColumnLayout {
          id: pageColumn
          width: savedFlick.width
          spacing: root.layoutSpace

          SettingsSection {
            winW: root.winW
            winH: root.winH
            icon: "history"
            title: "Saved Wi-Fi Profiles"

            Text {
              visible: root.savedProfiles.length === 0
              Layout.fillWidth: true
              Layout.preferredHeight: root.rowHeight
              horizontalAlignment: Text.AlignHCenter
              verticalAlignment: Text.AlignVCenter
              text: "No saved Wi-Fi networks"
              font.family: UserInterface.textFont
              font.pixelSize: root.labelFontSize
              color: Theme.muted
            }

            AnimatedListView {
              id: savedList
              visible: root.savedProfiles.length > 0
              animationsEnabled: SettingsService.isOpen
              Layout.fillWidth: true
              Layout.preferredHeight: contentHeight
              interactive: false
              clip: false
              spacing: root.gutterSpace
              model: ScriptModel {
                values: root.savedProfiles
                objectProp: "name"
              }

              delegate: SettingsRow {
                id: profileRow
                required property var modelData
                readonly property string profileName: modelData.name || ""
                readonly property bool isConnected: NetworkService.isWifi && NetworkService.ssid === profileRow.profileName
                readonly property bool inRange: root.isProfileInRange(profileRow.profileName)

                width: savedList.width
                height: root.rowHeight
                winW: root.winW
                winH: root.winH
                icon: profileRow.isConnected ? "wifi" : "bookmark"
                title: profileRow.profileName
                subtitle: profileRow.isConnected ? "Connected" : (profileRow.inRange ? "In range" : "Out of range")
                subtitleColor: profileRow.isConnected ? Theme.primary : Theme.muted

                RowLayout {
                  spacing: Math.max(2, root.gutterSpace)

                  IconButton {
                    Layout.preferredWidth: root.actionButtonSize
                    Layout.preferredHeight: root.actionButtonSize
                    winW: root.winW
                    winH: root.winH
                    icon: "tune"
                    buttonSize: root.actionButtonSize
                    iconSize: root.iconSize
                    topLeftRadius: UserInterface.baseRadius
                    bottomLeftRadius: UserInterface.baseRadius
                    topRightRadius: UserInterface.innerRadius
                    bottomRightRadius: UserInterface.innerRadius
                    backgroundColor: Theme.overlayBackdrop
                    inactiveHoverColor: Theme.subtleTint
                    onClicked: {
                      NetworkService.detailsTargetSsid = profileRow.isConnected ? "" : profileRow.profileName;
                      subStack.push(Qt.resolvedUrl("NetworkDetailsView.qml"));
                    }
                  }

                  ConfirmActions {
                    winW: root.winW
                    winH: root.winH
                    btnSize: root.actionButtonSize
                    iconPx: root.iconSize
                    confirmIconPx: root.iconSize
                    idleIcon: ""
                    idleText: "Forget"
                    idleHoverColor: Theme.subtleTint
                    idleTopLeftRadius: UserInterface.innerRadius
                    idleBottomLeftRadius: UserInterface.innerRadius
                    onConfirmed: root.forgetProfile(profileRow.profileName)
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
