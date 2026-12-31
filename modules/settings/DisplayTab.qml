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
  property string selectedOutputName: ""
  onSelectedOutputNameChanged: sectionSwapAnim.restart()

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int iconSize: UserInterface.size(winW, winH, "bodyLarge")
  readonly property int actionButtonSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int rowHeight: UserInterface.size(root.winW, root.winH, "displaySmall")
  readonly property int monitorCardHeight: UserInterface.size(root.winW, root.winH, "displayMega")
  readonly property int previewTitleFontSize: UserInterface.size(root.winW, root.winH, "bodyCompact")
  readonly property int previewSubtitleFontSize: UserInterface.size(root.winW, root.winH, "labelMedium")
  readonly property var selectedOutput: {
    const list = DisplayService.outputs;
    if (!Array.isArray(list) || list.length === 0)
      return null;
    if (root.selectedOutputName.length > 0) {
      for (let i = 0; i < list.length; i++) {
        if (list[i].name === root.selectedOutputName)
          return list[i];
      }
    }
    return list[0];
  }
  readonly property bool hasBrightnessControls: BrightnessService.available || BrightnessService.externalDisplays.length > 0 || BrightnessService.auxLights.length > 0
  readonly property string brightnessSummary: {
    const parts = [];
    if (BrightnessService.available)
      parts.push("Built-in " + BrightnessService.brightnessPercent + "%");
    if (BrightnessService.externalDisplays.length > 0)
      parts.push(BrightnessService.externalDisplays.length + " external");
    if (BrightnessService.auxLights.length > 0)
      parts.push(BrightnessService.auxLights.length + " light" + (BrightnessService.auxLights.length === 1 ? "" : "s"));
    return parts.join(" · ");
  }

  Component.onCompleted: DisplayService.refresh()

  Connections {
    target: SettingsService
    function onTabSubViewsChanged() {
      if (!SettingsService.tabSubView("display") && viewStack.showingSubView)
        viewStack.pop();
    }
  }

  ViewStack {
    id: viewStack
    anchors.fill: parent
    winW: root.winW
    winH: root.winH

    Component.onCompleted: {
      const saved = SettingsService.tabSubView("display");
      if (saved.length > 0)
        push(saved);
    }

    onActiveSubViewChanged: {
      SettingsService.setTabSubView("display", activeSubView ? subViewSource : "");
    }

  ColumnLayout {
    id: layout
    anchors.fill: parent
    spacing: root.layoutSpace

    Flickable {
      id: displayFlick
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: sectionsColumn.implicitHeight
      clip: true

      SmoothScroll {
        view: displayFlick
      }

      ColumnLayout {
        id: sectionsColumn
        width: displayFlick.width
        spacing: root.layoutSpace

        SettingsSection {
          visible: DisplayService.outputs.length > 0
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "devices"
          title: DisplayService.outputs.length > 1 ? "Displays" : "Display"
          headerAction: IconButton {
            width: root.actionButtonSize
            height: root.actionButtonSize
            winW: root.winW
            winH: root.winH
            icon: "refresh"
            buttonSize: root.actionButtonSize
            iconSize: root.iconSize
            onClicked: DisplayService.refresh()
          }

          GridLayout {
            Layout.fillWidth: true
            columns: Math.min(3, Math.max(1, DisplayService.outputs.length))
            columnSpacing: root.sectionSpace
            rowSpacing: root.sectionSpace

            Repeater {
              model: DisplayService.outputs.length

              InteractiveSurface {
                id: monitorCard
                required property int index
                readonly property var outputData: DisplayService.outputs[index] || null
                readonly property bool isSelected: Boolean(root.selectedOutput && monitorCard.outputData && root.selectedOutput.name === monitorCard.outputData.name)
                readonly property bool isEnabled: monitorCard.outputData ? DisplayService.effectiveEnabled(monitorCard.outputData) : false

                Layout.fillWidth: true
                Layout.preferredHeight: root.monitorCardHeight
                radius: UserInterface.baseRadius
                color: monitorCard.isSelected ? Theme.primaryTint : Theme.overlay
                hoverColor: monitorCard.isSelected ? Theme.primaryTint : Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.06)
                rippleColor: Theme.primary
                pressedScale: 0.97
                opacity: monitorCard.isEnabled ? 1.0 : 0.45
                interactive: !viewStack.showingSubView
                onClicked: {
                  if (monitorCard.outputData)
                    root.selectedOutputName = monitorCard.outputData.name;
                }

                Behavior on opacity {
                  NumberAnimation { duration: Motion.durationShort; easing.type: Easing.OutCubic }
                }

                ColumnLayout {
                  anchors.centerIn: parent
                  width: Math.max(0, parent.width - root.sectionSpace * 2)
                  spacing: 2

                  Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: DisplayService.displayTitle(monitorCard.outputData)
                    font.family: UserInterface.textFont
                    font.pixelSize: root.previewTitleFontSize
                    font.weight: monitorCard.isSelected ? Font.DemiBold : Font.Normal
                    color: monitorCard.isSelected ? Theme.primary : Theme.text
                  }

                  Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: {
                      if (!monitorCard.isEnabled || !monitorCard.outputData)
                        return "Off";
                      const match = String(DisplayService.effectiveMode(monitorCard.outputData) || "").match(/^(\d+)x(\d+)/);
                      return match ? (match[1] + "×" + match[2]) : "";
                    }
                    font.family: UserInterface.textFont
                    font.pixelSize: root.previewSubtitleFontSize
                    color: Theme.text
                    opacity: 0.72
                  }
                }
              }
            }
          }
        }

        SettingsSection {
          id: selectedOutputSection
          visible: root.selectedOutput !== null
          Layout.fillWidth: true
          winW: root.winW
          winH: root.winH
          icon: "monitor"
          title: root.selectedOutput ? DisplayService.displayTitle(root.selectedOutput) : "Display"

          SequentialAnimation {
            id: sectionSwapAnim
            NumberAnimation {
              target: selectedOutputSection
              property: "opacity"
              from: 0.45
              to: 1.0
              duration: Motion.durationMedium
              easing.type: Easing.Bezier
              easing.bezierCurve: Motion.expressiveEffects
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "info"
            title: root.selectedOutput ? ((root.selectedOutput.make + " " + root.selectedOutput.model).trim() || "Connected Display") : "Connected Display"
            subtitle: root.selectedOutput ? root.selectedOutput.currentModeLabel : ""

            IconButton {
              visible: root.selectedOutput !== null && DisplayService.hasOverride(root.selectedOutput.name)
              Layout.preferredWidth: root.actionButtonSize
              Layout.preferredHeight: root.actionButtonSize
              winW: root.winW
              winH: root.winH
              icon: "restart_alt"
              buttonSize: root.actionButtonSize
              iconSize: root.iconSize
              onClicked: {
                if (root.selectedOutput)
                  DisplayService.resetOutputOverride(root.selectedOutput.name);
              }
            }
          }

          SettingsRow {
            id: enabledRow
            readonly property bool canToggle: root.selectedOutput !== null && (!DisplayService.effectiveEnabled(root.selectedOutput) || DisplayService.canDisableOutput(root.selectedOutput.name))
            visible: DisplayService.outputs.length > 1 && root.selectedOutput !== null
            winW: root.winW
            winH: root.winH
            icon: "power_settings_new"
            title: "Enabled"
            subtitle: "Turn this display output on or off"
            enabled: enabledRow.canToggle
            opacity: enabledRow.canToggle ? 1.0 : 0.45

            Toggle {
              winW: root.winW
              winH: root.winH
              leftText: "Off"
              rightText: "On"
              checked: root.selectedOutput !== null && DisplayService.effectiveEnabled(root.selectedOutput)
              onToggled: {
                if (!root.selectedOutput)
                  return;
                const nextEnabled = !DisplayService.effectiveEnabled(root.selectedOutput);
                if (!nextEnabled && !DisplayService.canDisableOutput(root.selectedOutput.name))
                  return;
                DisplayService.saveOutputOverride(root.selectedOutput.name, { enabled: nextEnabled }, !nextEnabled);
              }
            }
          }

          Item {
            id: positionRowWrap
            readonly property bool shown: DisplayService.outputs.length > 1 && root.selectedOutput !== null && root.selectedOutput.name !== DisplayService.outputs[0].name
            Layout.fillWidth: true
            Layout.preferredHeight: shown ? root.rowHeight : 0
            clip: true
            opacity: shown ? 1.0 : 0.0
            visible: opacity > 0.01

            Behavior on Layout.preferredHeight {
              NumberAnimation { duration: Motion.durationMedium; easing.type: Easing.Bezier; easing.bezierCurve: Motion.expressiveSpatial }
            }
            Behavior on opacity {
              NumberAnimation { duration: Motion.durationShort; easing.type: Easing.Bezier; easing.bezierCurve: Motion.expressiveEffects }
            }

            SettingsRow {
              id: positionRow
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.top: parent.top
              height: root.rowHeight
              winW: root.winW
              winH: root.winH
              icon: "open_with"
              title: "Position"
              subtitle: "Place relative to " + DisplayService.displayTitle(root.selectedOutput ? DisplayService.anchorOutputFor(root.selectedOutput.name) : null)

              SegmentedControl {
                winW: root.winW
                winH: root.winH
                segmentColor: Theme.overlay
                hoverColor: Theme.subtle
                options: DisplayService.positionOptions
                value: root.selectedOutput ? DisplayService.positionRelativeTo(root.selectedOutput) : "right"
                onSelected: nextValue => {
                  if (root.selectedOutput)
                    DisplayService.setOutputPosition(root.selectedOutput.name, nextValue);
                }
              }
            }
          }

          SettingsRow {
            winW: root.winW
            winH: root.winH
            icon: "screen_rotation"
            title: "Rotation"
            subtitle: "Orient the display output"

            SegmentedControl {
              winW: root.winW
              winH: root.winH
              segmentColor: Theme.overlay
              hoverColor: Theme.subtle
              options: DisplayService.transformOptions
              value: root.selectedOutput ? DisplayService.effectiveTransform(root.selectedOutput) : "normal"
              onSelected: nextValue => {
                if (root.selectedOutput)
                  DisplayService.saveOutputOverride(root.selectedOutput.name, { transform: nextValue }, true);
              }
            }
          }

          Item {
            id: resolutionRowWrap
            readonly property bool shown: root.selectedOutput !== null && root.selectedOutput.modeOptions.length > 1
            Layout.fillWidth: true
            Layout.preferredHeight: shown ? root.rowHeight : 0
            clip: true
            opacity: shown ? 1.0 : 0.0
            visible: opacity > 0.01

            Behavior on Layout.preferredHeight {
              NumberAnimation { duration: Motion.durationMedium; easing.type: Easing.Bezier; easing.bezierCurve: Motion.expressiveSpatial }
            }
            Behavior on opacity {
              NumberAnimation { duration: Motion.durationShort; easing.type: Easing.Bezier; easing.bezierCurve: Motion.expressiveEffects }
            }

            SettingsRow {
              id: resolutionRow
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.top: parent.top
              height: root.rowHeight
              winW: root.winW
              winH: root.winH
              icon: "display_settings"
              title: "Resolution"
              subtitle: "Choose resolution and refresh rate"

              Stepper {
                winW: root.winW
                winH: root.winH
                options: root.selectedOutput ? root.selectedOutput.modeOptions : []
                value: root.selectedOutput ? DisplayService.effectiveMode(root.selectedOutput) : ""
                onChanged: nextValue => {
                  if (root.selectedOutput)
                    DisplayService.saveOutputOverride(root.selectedOutput.name, { mode: nextValue }, true);
                }
              }
            }
          }

          Item {
            id: vrrRowWrap
            readonly property bool shown: root.selectedOutput !== null && root.selectedOutput.vrrSupported
            Layout.fillWidth: true
            Layout.preferredHeight: shown ? root.rowHeight : 0
            clip: true
            opacity: shown ? 1.0 : 0.0
            visible: opacity > 0.01

            Behavior on Layout.preferredHeight {
              NumberAnimation { duration: Motion.durationMedium; easing.type: Easing.Bezier; easing.bezierCurve: Motion.expressiveSpatial }
            }
            Behavior on opacity {
              NumberAnimation { duration: Motion.durationShort; easing.type: Easing.Bezier; easing.bezierCurve: Motion.expressiveEffects }
            }

            SettingsRow {
              id: vrrRow
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.top: parent.top
              height: root.rowHeight
              winW: root.winW
              winH: root.winH
              icon: "sync"
              title: "Variable Refresh Rate"
              subtitle: "Reduce screen tearing on supported displays"

              SegmentedControl {
                winW: root.winW
                winH: root.winH
                segmentColor: Theme.overlay
                hoverColor: Theme.subtle
                options: DisplayService.vrrOptions
                value: root.selectedOutput ? DisplayService.effectiveVrr(root.selectedOutput) : "off"
                onSelected: nextValue => {
                  if (root.selectedOutput)
                    DisplayService.saveOutputOverride(root.selectedOutput.name, { vrr: nextValue });
                }
              }
            }
          }
        }

        SettingsSection {
          visible: root.hasBrightnessControls
          winW: root.winW
          winH: root.winH
          icon: "brightness_medium"
          title: "Brightness & Lights"

          Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.overlay
              rippleColor: Theme.primary
              pressedScale: 0.99
              interactive: !viewStack.showingSubView
              onClicked: viewStack.push(Qt.resolvedUrl("DisplayBrightnessView.qml"))

              SettingsRow {
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: BrightnessService.iconName
                title: "Brightness & Lights"
                subtitle: root.brightnessSummary

                Text {
                  text: "chevron_right"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.iconSize
                  color: Theme.text
                }
              }
            }
          }
        }

        SettingsSection {
          visible: BrightnessService.nightLightAvailable
          winW: root.winW
          winH: root.winH
          icon: "nightlight"
          title: "Night Light"

          Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.rowHeight

            InteractiveSurface {
              anchors {
                fill: parent
                leftMargin: -root.sectionSpace
                rightMargin: -root.sectionSpace
              }
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.overlay
              rippleColor: Theme.primary
              pressedScale: 0.99
              interactive: !viewStack.showingSubView
              onClicked: viewStack.push(Qt.resolvedUrl("NightLightView.qml"))

              SettingsRow {
                anchors {
                  fill: parent
                  leftMargin: root.sectionSpace
                  rightMargin: root.sectionSpace
                }
                winW: root.winW
                winH: root.winH
                icon: "bedtime"
                title: "Night Light"
                subtitle: {
                  if (!BrightnessService.nightLightEnabled)
                    return "Off";
                  if (BrightnessService.nightLightScheduleEnabled)
                    return BrightnessService.nightLightStartTime + "–" + BrightnessService.nightLightEndTime + " · " + BrightnessService.nightLightTemp + "K";
                  return "On · " + BrightnessService.nightLightTemp + "K";
                }

                Text {
                  text: "chevron_right"
                  font.family: UserInterface.iconFont
                  font.pixelSize: root.iconSize
                  color: Theme.text
                }
              }
            }
          }
        }
      }
    }
  }
  }

  Rectangle {
    id: confirmPill
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: root.sectionSpace
    z: 10
    implicitWidth: pillRow.implicitWidth + root.layoutSpace * 2
    implicitHeight: pillRow.implicitHeight + root.sectionSpace * 2
    radius: UserInterface.baseRadius
    color: Theme.surface
    opacity: DisplayService.pendingConfirmation ? 1.0 : 0.0
    visible: opacity > 0.01
    transform: Translate {
      y: DisplayService.pendingConfirmation ? 0 : (confirmPill.height + root.sectionSpace)

      Behavior on y {
        NumberAnimation { duration: Motion.durationMedium; easing.type: Easing.Bezier; easing.bezierCurve: Motion.expressiveSpatial }
      }
    }

    Behavior on opacity {
      NumberAnimation { duration: Motion.durationShort; easing.type: Easing.Bezier; easing.bezierCurve: Motion.expressiveEffects }
    }

    MouseArea {
      anchors.fill: parent
      acceptedButtons: Qt.AllButtons
      hoverEnabled: true
      cursorShape: Qt.ArrowCursor
    }

    RowLayout {
      id: pillRow
      anchors.centerIn: parent
      spacing: root.layoutSpace

      RowLayout {
        spacing: root.sectionSpace

        Text {
          text: "timer"
          font.family: UserInterface.iconFont
          font.pixelSize: root.iconSize
          color: Theme.text
        }

        Text {
          text: "Keep changes? · " + DisplayService.confirmationSecondsLeft + "s"
          font.family: UserInterface.textFont
          font.pixelSize: root.previewTitleFontSize
          font.weight: Font.DemiBold
          color: Theme.text
        }
      }

      ConfirmPair {
        winW: root.winW
        winH: root.winH
        confirming: true
        confirmTimeoutMs: 0
        confirmColor: Theme.primary
        reverseOrder: true
        onConfirmed: DisplayService.confirmPendingChange()
        onCancelled: DisplayService.revertPendingChange()
      }
    }
  }
}
