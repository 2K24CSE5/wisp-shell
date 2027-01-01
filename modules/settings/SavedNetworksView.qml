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

  signal backClicked

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int rowHeight: UserInterface.size(winW, winH, "displaySmall")
  readonly property int actionButtonSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int iconSize: UserInterface.size(winW, winH, "bodyMedium")
  readonly property int labelFontSize: UserInterface.size(winW, winH, "bodyCompact")

  Component.onCompleted: NetworkSettingsService.refreshSavedProfiles()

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

            EmptyState {
              visible: NetworkSettingsService.savedProfiles.length === 0
              Layout.fillWidth: true
              winW: root.winW
              winH: root.winH
              icon: "wifi_off"
              title: "No saved Wi-Fi networks"
              titleSize: root.labelFontSize
              titleColor: Theme.muted
            }

            AnimatedListView {
              id: savedList
              visible: NetworkSettingsService.savedProfiles.length > 0
              animationsEnabled: SettingsService.isOpen
              Layout.fillWidth: true
              Layout.preferredHeight: contentHeight
              interactive: false
              clip: false
              spacing: root.gutterSpace

              Behavior on Layout.preferredHeight {
                EffectAnimation {}
              }
              model: ScriptModel {
                values: NetworkSettingsService.savedProfiles
                objectProp: "name"
              }

              delegate: SettingsRow {
                id: profileRow
                required property var modelData
                readonly property string profileName: modelData.name || ""
                readonly property bool isConnected: NetworkService.isWifi && NetworkService.ssid === profileRow.profileName
                readonly property bool inRange: NetworkSettingsService.isProfileInRange(profileRow.profileName)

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
                    onConfirmed: NetworkSettingsService.forgetProfile(profileRow.profileName)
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
