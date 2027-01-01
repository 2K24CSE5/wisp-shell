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
  readonly property int chipHeight: UserInterface.size(winW, winH, "titleMedium")
  readonly property int chipIconSize: UserInterface.size(winW, winH, "labelLarge")
  readonly property int heroValueSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int actionButtonSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int actionIconSize: UserInterface.size(winW, winH, "bodyMedium")
  readonly property int labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")
  readonly property int progressHeight: UserInterface.size(winW, winH, "micro")

  readonly property bool canClearUsage: NetworkSettingsService.usageRange === "session"
    ? (NetworkSettingsService.totalRxBytes > 0 || NetworkSettingsService.totalTxBytes > 0)
    : (Object.keys(NetworkSettingsService.usageHistoryDaily || {}).length > 0 || Object.keys(NetworkSettingsService.usageHistoryDailyPerApp || {}).length > 0)
  readonly property int monthlyUsedPercent: NetworkSettingsService.dataLimitBytes > 0 ? Math.min(999, Math.round((NetworkSettingsService.monthlyTotalBytes / NetworkSettingsService.dataLimitBytes) * 100)) : 0
  readonly property var rangeOptions: [
    { value: "session", label: "Session" },
    { value: "today", label: "Today" },
    { value: "7d", label: "7d" },
    { value: "30d", label: "30d" }
  ]

  component TrafficPillPair: RowLayout {
    id: pillPair

    property real rxBytes: 0
    property real txBytes: 0

    spacing: Math.max(2, root.gutterSpace)

    Rectangle {
      implicitWidth: rxRow.implicitWidth + root.sectionSpace * 2
      implicitHeight: root.chipHeight
      topLeftRadius: UserInterface.baseRadius
      bottomLeftRadius: UserInterface.baseRadius
      topRightRadius: UserInterface.innerRadius
      bottomRightRadius: UserInterface.innerRadius
      color: Theme.overlayBackdrop

      Behavior on implicitWidth {
        EffectAnimation {
          duration: Motion.durationShort
        }
      }

      RowLayout {
        id: rxRow
        anchors.centerIn: parent
        spacing: root.gutterSpace

        Text {
          text: "download"
          font.family: UserInterface.iconFont
          font.pixelSize: root.chipIconSize
          color: Theme.text
        }

        AnimatedCounter {
          value: pillPair.rxBytes
          formatter: v => NetworkSettingsService.formatBytes(v)
          font.pixelSize: root.subLabelFontSize
          font.weight: Font.DemiBold
          color: Theme.text
        }
      }
    }

    Rectangle {
      implicitWidth: txRow.implicitWidth + root.sectionSpace * 2
      implicitHeight: root.chipHeight
      topLeftRadius: UserInterface.innerRadius
      bottomLeftRadius: UserInterface.innerRadius
      topRightRadius: UserInterface.baseRadius
      bottomRightRadius: UserInterface.baseRadius
      color: Theme.overlayBackdrop

      Behavior on implicitWidth {
        EffectAnimation {
          duration: Motion.durationShort
        }
      }

      RowLayout {
        id: txRow
        anchors.centerIn: parent
        spacing: root.gutterSpace

        Text {
          text: "upload"
          font.family: UserInterface.iconFont
          font.pixelSize: root.chipIconSize
          color: Theme.text
        }

        AnimatedCounter {
          value: pillPair.txBytes
          formatter: v => NetworkSettingsService.formatBytes(v)
          font.pixelSize: root.subLabelFontSize
          font.weight: Font.DemiBold
          color: Theme.text
        }
      }
    }
  }

  Component.onCompleted: {
    NetworkSettingsService.refreshUsage();
    NetworkSettingsService.refreshPerAppUsage();
  }

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: "Data Usage"
      onBackClicked: root.backClicked()

      RowLayout {
        spacing: Math.max(2, root.gutterSpace)

        ConfirmActions {
          visible: root.canClearUsage
          winW: root.winW
          winH: root.winH
          btnSize: root.actionButtonSize
          iconPx: root.actionIconSize
          confirmIconPx: root.actionIconSize
          idleIcon: "delete_sweep"
          idleBackgroundColor: Theme.surfaceBackdrop
          idleHoverColor: Theme.subtleTint
          idleTopLeftRadius: UserInterface.baseRadius
          idleBottomLeftRadius: UserInterface.baseRadius
          idleTopRightRadius: UserInterface.innerRadius
          idleBottomRightRadius: UserInterface.innerRadius
          onConfirmed: {
            if (NetworkSettingsService.usageRange === "session")
              NetworkSettingsService.resetUsageBaseline();
            else
              NetworkSettingsService.clearUsageHistory();
          }
        }

        IconButton {
          Layout.preferredWidth: root.actionButtonSize
          Layout.preferredHeight: root.actionButtonSize
          winW: root.winW
          winH: root.winH
          icon: "refresh"
          buttonSize: root.actionButtonSize
          iconSize: root.actionIconSize
          topLeftRadius: root.canClearUsage ? UserInterface.innerRadius : UserInterface.baseRadius
          bottomLeftRadius: root.canClearUsage ? UserInterface.innerRadius : UserInterface.baseRadius
          topRightRadius: UserInterface.baseRadius
          bottomRightRadius: UserInterface.baseRadius
          backgroundColor: Theme.surfaceBackdrop
          onClicked: NetworkSettingsService.refreshUsage()

          Behavior on topLeftRadius {
            EffectAnimation {
              duration: Motion.durationShort
            }
          }

          Behavior on bottomLeftRadius {
            EffectAnimation {
              duration: Motion.durationShort
            }
          }
        }
      }
    }

    Flickable {
      id: usageFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: pageCol.implicitHeight
      clip: true

      SmoothScroll {
        view: usageFlick
      }

      ColumnLayout {
        id: pageCol
        width: usageFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "data_usage"
          title: "Overview"
          headerAction: SegmentedControl {
            winW: root.winW
            winH: root.winH
            fillWidth: false
            segmentColor: Theme.surfaceBackdrop
            options: root.rangeOptions
            value: NetworkSettingsService.usageRange
            onSelected: nextVal => NetworkSettingsService.usageRange = String(nextVal)
          }

          RowLayout {
            Layout.fillWidth: true
            spacing: root.sectionSpace

            ColumnLayout {
              Layout.fillWidth: true
              spacing: root.gutterSpace

              AnimatedCounter {
                Layout.fillWidth: true
                value: NetworkSettingsService.rangeTotalBytes
                formatter: v => NetworkSettingsService.formatBytes(v)
                elide: Text.ElideRight
                font.pixelSize: root.heroValueSize
                font.weight: Font.Bold
                color: Theme.text
              }

              Text {
                Layout.fillWidth: true
                text: "Total"
                elide: Text.ElideRight
                font.family: UserInterface.textFont
                font.pixelSize: root.subLabelFontSize
                color: Theme.muted
              }
            }

            TrafficPillPair {
              Layout.alignment: Qt.AlignVCenter
              rxBytes: Number(NetworkSettingsService.rangeRxBytes || 0)
              txBytes: Number(NetworkSettingsService.rangeTxBytes || 0)
            }
          }

          AnimatedListView {
            id: ifaceList
            visible: NetworkSettingsService.usageInterfaces.length > 1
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
              values: NetworkSettingsService.usageInterfaces
              objectProp: "name"
            }

            delegate: SettingsRow {
              id: ifaceRow
              required property var modelData

              width: ifaceList.width
              height: root.rowHeight
              winW: root.winW
              winH: root.winH
              icon: String(ifaceRow.modelData.name || "").indexOf("wl") === 0 ? "wifi" : "settings_ethernet"
              title: String(ifaceRow.modelData.name || "")
              subtitle: "Total: " + NetworkSettingsService.formatBytes(ifaceRow.modelData.totalBytes)

              TrafficPillPair {
                rxBytes: Number(ifaceRow.modelData.rxBytes || 0)
                txBytes: Number(ifaceRow.modelData.txBytes || 0)
              }
            }
          }
        }

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "speed"
          title: "Data Limit"

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "notifications_active"
            title: "Monthly Limit Alert"
            subtitle: "Warn when 30-day usage nears your cap"

            Toggle {
              winW: root.winW
              winH: root.winH
              checked: Config.networkDataLimitEnabled
              onToggled: nextVal => {
                Config.set("networkDataLimitEnabled", nextVal);
                NetworkSettingsService.checkDataLimitAlert();
              }
            }
          }

          ExpandableSection {
            expanded: Config.networkDataLimitEnabled
            spacing: root.sectionSpace

            SettingsRow {
              winW: root.winW
              winH: root.winH
              icon: "data_saver_on"
              title: "Limit (GiB)"
              subtitle: "Monthly threshold for desktop alerts"

              Selector {
                winW: root.winW
                winH: root.winH
                value: Config.networkDataLimitGb
                minValue: 1
                maxValue: 500
                step: 1
                onChanged: nextVal => Config.set("networkDataLimitGb", Number(nextVal))
              }
            }

            SettingsRow {
              winW: root.winW
              winH: root.winH
              icon: "warning"
              title: "Warning (%)"
              subtitle: "Notify before reaching the monthly limit"

              Selector {
                winW: root.winW
                winH: root.winH
                value: Config.networkDataWarningPercent
                minValue: 10
                maxValue: 99
                step: 5
                onChanged: nextVal => {
                  Config.set("networkDataWarningPercent", Number(nextVal));
                  NetworkSettingsService.checkDataLimitAlert();
                }
              }
            }

            ColumnLayout {
              Layout.fillWidth: true
              spacing: root.gutterSpace * 2

              RowLayout {
                Layout.fillWidth: true
                spacing: root.sectionSpace

                Text {
                  Layout.fillWidth: true
                  text: NetworkSettingsService.formatBytes(NetworkSettingsService.monthlyTotalBytes) + " of " + Config.networkDataLimitGb + " GiB used (30d)"
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: root.subLabelFontSize
                  color: NetworkSettingsService.dataLimitExceeded ? Theme.error : (NetworkSettingsService.dataLimitWarning ? Theme.warning : Theme.muted)
                }

                AnimatedCounter {
                  value: root.monthlyUsedPercent
                  formatter: v => Math.round(v) + "%"
                  font.pixelSize: root.subLabelFontSize
                  font.weight: Font.DemiBold
                  color: NetworkSettingsService.dataLimitExceeded ? Theme.error : (NetworkSettingsService.dataLimitWarning ? Theme.warning : Theme.text)
                }
              }

              CapsuleBar {
                Layout.fillWidth: true
                Layout.preferredHeight: root.progressHeight
                value: NetworkSettingsService.dataLimitProgress
                gap: root.gutterSpace * 2
                fillColor: NetworkSettingsService.dataLimitExceeded ? Theme.error : (NetworkSettingsService.dataLimitWarning ? Theme.warning : Theme.primary)
                trackColor: Theme.overlayBackdrop
              }
            }
          }
        }

        SettingsSection {
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "apps"
          title: "Per-App Usage"

          EmptyState {
            visible: NetworkSettingsService.perAppItems.length === 0
            Layout.fillWidth: true
            winW: root.winW
            winH: root.winH
            title: NetworkSettingsService.perAppStatusText.length > 0 ? NetworkSettingsService.perAppStatusText : "Scanning per-app traffic..."
            titleSize: root.labelFontSize
            titleColor: Theme.muted
          }

          AnimatedListView {
            id: appUsageList
            visible: NetworkSettingsService.perAppItems.length > 0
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
              values: NetworkSettingsService.perAppItems
              objectProp: "name"
            }

            delegate: SettingsRow {
              id: appUsageRow
              required property var modelData

              width: appUsageList.width
              height: root.rowHeight
              winW: root.winW
              winH: root.winH
              icon: "terminal"
              iconSource: String(appUsageRow.modelData.iconSource || "")
              title: String(appUsageRow.modelData.displayName || appUsageRow.modelData.name || "")
              subtitle: "Total: " + NetworkSettingsService.formatBytes(appUsageRow.modelData.totalBytes)

              TrafficPillPair {
                rxBytes: Number(appUsageRow.modelData.rxBytes || 0)
                txBytes: Number(appUsageRow.modelData.txBytes || 0)
              }
            }
          }
        }
      }
    }
  }
}
