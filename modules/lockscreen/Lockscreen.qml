pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.components
import qs.services
import qs.configs

Scope {
  Variants {
    model: Quickshell.screens

    // qmllint disable uncreatable-type
    PanelWindow {
      id: dimWindow
      required property var modelData
      screen: modelData
      color: "transparent"
      visible: IdleService.dimming || IdleService.screenBlanked || dimCurtain.opacity > 0.01
      exclusionMode: ExclusionMode.Ignore
      mask: IdleService.screenBlanked ? null : emptyMask

      Region {
        id: emptyMask
      }

      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.namespace: "wisp-idle-dim"
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

      anchors {
        top: true
        bottom: true
        left: true
        right: true
      }

      Rectangle {
        id: dimCurtain
        anchors.fill: parent
        color: "#000000"
        opacity: 0.0

        NumberAnimation {
          id: fadeInAnim
          target: dimCurtain
          property: "opacity"
          from: 0.0
          to: 1.0
          duration: IdleService.fadeDurationMs
          easing.type: Easing.InOutCubic
        }

        NumberAnimation {
          id: fadeOutAnim
          target: dimCurtain
          property: "opacity"
          to: 0.0
          duration: Motion.durationMicro
          easing.type: Easing.OutCubic
        }

        Connections {
          target: IdleService
          function onDimmingChanged() {
            if (IdleService.dimming) {
              fadeOutAnim.stop();
              fadeInAnim.restart();
            } else {
              fadeInAnim.stop();
              if (!IdleService.screenBlanked && dimCurtain.opacity > 0.0)
                fadeOutAnim.restart();
            }
          }
          function onScreenBlankedChanged() {
            if (IdleService.screenBlanked) {
              fadeInAnim.stop();
              fadeOutAnim.stop();
              dimCurtain.opacity = 1.0;
            } else if (!IdleService.dimming) {
              fadeInAnim.stop();
              fadeOutAnim.stop();
              dimCurtain.opacity = 0.0;
            }
          }
        }

        MouseArea {
          anchors.fill: parent
          enabled: IdleService.screenBlanked
          cursorShape: Qt.BlankCursor
          onPressed: IdleService.wake()
        }
      }
    }
  }

  WlSessionLock {
    id: sessionLock
    locked: LockscreenService.locked

    WlSessionLockSurface {
      id: lockSurface

      readonly property int layoutSpace: UserInterface.space(width, height, "layout")
      readonly property int sectionSpace: UserInterface.space(width, height, "section")
      readonly property int gutterSpace: UserInterface.space(width, height, "gutter")
      readonly property int clockFontSize: UserInterface.size(width, height, "displayMega")
      readonly property int dateFontSize: UserInterface.size(width, height, "bodyLarge")
      readonly property int inputWidth: UserInterface.size(width, height, "lockInputWidth")
      readonly property int placeholderSize: UserInterface.size(width, height, "labelLarge")

      property bool shown: false
      readonly property bool active: shown && !LockscreenService.unlocking

      Component.onCompleted: {
        shown = true;
        Qt.callLater(() => passwordInput.focusInput());
      }

      Timer {
        id: clearErrorTimer
        interval: Motion.durationLong
        onTriggered: LockscreenService.clearError()
      }

      Connections {
        target: LockscreenService
        function onLockVersionChanged() {
          clearErrorTimer.stop();
          passwordInput.clear();
          Qt.callLater(() => passwordInput.focusInput());
        }
        function onFailedChanged() {
          if (LockscreenService.failed) {
            clearErrorTimer.stop();
            passwordInput.clear();
            Qt.callLater(() => passwordInput.focusInput());
          }
        }
      }

      Connections {
        target: IdleService
        function onScreenBlankedChanged() {
          if (!IdleService.screenBlanked)
            Qt.callLater(() => passwordInput.focusInput());
        }
      }

      color: Theme.background

      Item {
        anchors.fill: parent
        opacity: lockSurface.active ? 1.0 : 0.0

        Behavior on opacity {
          EffectAnimation {
            duration: Motion.durationMedium
          }
        }

        Image {
          anchors.fill: parent
          source: WallpaperService.displayedSource
          fillMode: Image.PreserveAspectCrop
          asynchronous: true
          cache: true
          smooth: true
          mipmap: true
          visible: WallpaperService.displayedSource.length > 0 && status === Image.Ready
        }

        Rectangle {
          anchors.fill: parent
          color: Theme.background
          opacity: 0.6
        }
      }

      RowLayout {
        id: statusGroup
        visible: showNotifTile || showConnTile || showBatteryTile
        anchors {
          top: parent.top
          right: parent.right
          topMargin: lockSurface.layoutSpace
          rightMargin: lockSurface.layoutSpace
        }
        spacing: lockSurface.gutterSpace * 2
        opacity: lockSurface.active ? 1.0 : 0.0

        Behavior on opacity {
          EffectAnimation {
            duration: Motion.durationMedium
          }
        }

        readonly property int tileHeight: UserInterface.size(lockSurface.width, lockSurface.height, "titleMedium")
        readonly property int iconSize: UserInterface.size(lockSurface.width, lockSurface.height, "bodyMedium")
        readonly property int labelSize: UserInterface.size(lockSurface.width, lockSurface.height, "labelLarge")
        readonly property int iconGap: lockSurface.gutterSpace * 2
        readonly property bool showNotifTile: NotificationService.doNotDisturb || NotificationService.unreadCount > 0
        readonly property bool showConnTile: NetworkService.iconName.length > 0 || (BluetoothService.available && BluetoothService.iconName.length > 0)
        readonly property bool showBatteryTile: BatteryService.available

        Rectangle {
          visible: statusGroup.showNotifTile
          Layout.preferredHeight: statusGroup.tileHeight
          implicitWidth: notifTileRow.implicitWidth + (lockSurface.sectionSpace * 2)
          color: Theme.background
          topLeftRadius: UserInterface.baseRadius
          bottomLeftRadius: UserInterface.baseRadius
          topRightRadius: (statusGroup.showConnTile || statusGroup.showBatteryTile) ? UserInterface.innerRadius : UserInterface.baseRadius
          bottomRightRadius: (statusGroup.showConnTile || statusGroup.showBatteryTile) ? UserInterface.innerRadius : UserInterface.baseRadius

          RowLayout {
            id: notifTileRow
            anchors.centerIn: parent
            spacing: statusGroup.iconGap

            Text {
              text: NotificationService.doNotDisturb ? "notifications_off" : "notifications"
              font.family: UserInterface.iconFont
              font.pixelSize: statusGroup.iconSize
              color: NotificationService.doNotDisturb ? Theme.muted : Theme.primary
              Layout.alignment: Qt.AlignVCenter
            }

            Text {
              visible: !NotificationService.doNotDisturb && NotificationService.unreadCount > 0
              text: String(NotificationService.unreadCount)
              font.family: UserInterface.textFont
              font.pixelSize: statusGroup.labelSize
              font.weight: Font.Bold
              font.features: ({
                  "tnum": 1
                })
              color: Theme.text
              Layout.alignment: Qt.AlignVCenter
            }
          }
        }

        Rectangle {
          visible: statusGroup.showConnTile
          Layout.preferredHeight: statusGroup.tileHeight
          implicitWidth: connTileRow.implicitWidth + (lockSurface.sectionSpace * 2)
          color: Theme.background
          topLeftRadius: statusGroup.showNotifTile ? UserInterface.innerRadius : UserInterface.baseRadius
          bottomLeftRadius: statusGroup.showNotifTile ? UserInterface.innerRadius : UserInterface.baseRadius
          topRightRadius: statusGroup.showBatteryTile ? UserInterface.innerRadius : UserInterface.baseRadius
          bottomRightRadius: statusGroup.showBatteryTile ? UserInterface.innerRadius : UserInterface.baseRadius

          RowLayout {
            id: connTileRow
            anchors.centerIn: parent
            spacing: lockSurface.sectionSpace

            Text {
              visible: NetworkService.iconName.length > 0
              text: NetworkService.iconName
              font.family: UserInterface.iconFont
              font.pixelSize: statusGroup.iconSize
              color: (NetworkService.isWifi || NetworkService.isEthernet) ? Theme.text : Theme.muted
              Layout.alignment: Qt.AlignVCenter
            }

            Text {
              visible: BluetoothService.available && BluetoothService.iconName.length > 0
              text: BluetoothService.iconName
              font.family: UserInterface.iconFont
              font.pixelSize: statusGroup.iconSize
              color: BluetoothService.connected ? Theme.primary : (BluetoothService.powered ? Theme.text : Theme.muted)
              Layout.alignment: Qt.AlignVCenter
            }
          }
        }

        Rectangle {
          visible: statusGroup.showBatteryTile
          Layout.preferredHeight: statusGroup.tileHeight
          implicitWidth: batteryTileRow.implicitWidth + (lockSurface.sectionSpace * 2)
          color: Theme.background
          topLeftRadius: (statusGroup.showNotifTile || statusGroup.showConnTile) ? UserInterface.innerRadius : UserInterface.baseRadius
          bottomLeftRadius: (statusGroup.showNotifTile || statusGroup.showConnTile) ? UserInterface.innerRadius : UserInterface.baseRadius
          topRightRadius: UserInterface.baseRadius
          bottomRightRadius: UserInterface.baseRadius

          RowLayout {
            id: batteryTileRow
            anchors.centerIn: parent
            spacing: statusGroup.iconGap

            Text {
              text: BatteryService.iconName
              font.family: UserInterface.iconFont
              font.pixelSize: statusGroup.iconSize
              color: (BatteryService.isLow || BatteryService.isWarning) ? Theme.error : (BatteryService.charging ? Theme.primary : Theme.text)
              Layout.alignment: Qt.AlignVCenter
            }

            Text {
              text: BatteryService.percentage + "%"
              font.family: UserInterface.textFont
              font.pixelSize: statusGroup.labelSize
              font.weight: Font.Bold
              font.features: ({
                  "tnum": 1
                })
              color: Theme.text
              Layout.alignment: Qt.AlignVCenter
            }
          }
        }
      }

      ColumnLayout {
        anchors.centerIn: parent
        spacing: lockSurface.layoutSpace
        opacity: lockSurface.active ? 1.0 : 0.0
        scale: lockSurface.active ? 1.0 : 0.96

        Keys.onEscapePressed: event => {
          if (IdleService.screenBlanked) {
            event.accepted = true;
            IdleService.wake();
            return;
          }
          clearErrorTimer.stop();
          passwordInput.clear();
          LockscreenService.clearError();
        }

        Keys.onPressed: event => {
          if (IdleService.screenBlanked) {
            event.accepted = true;
            IdleService.wake();
          }
        }

        Behavior on opacity {
          EffectAnimation {
            duration: Motion.durationMedium
          }
        }

        Behavior on scale {
          SpatialAnimation {
            duration: Motion.durationMedium
          }
        }

        ColumnLayout {
          Layout.alignment: Qt.AlignHCenter
          spacing: lockSurface.sectionSpace

          RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: lockSurface.sectionSpace

            Text {
              text: (Config.clock24Hour ? String(CalendarService.hours24) : String(CalendarService.hours12)).padStart(2, "0") + ":" + CalendarService.minutes
              font.family: UserInterface.textFont
              font.pixelSize: lockSurface.clockFontSize
              font.weight: Font.Bold
              font.features: ({
                  "tnum": 1
                })
              color: Theme.text
              lineHeight: 1.0
              Layout.alignment: Qt.AlignVCenter
            }

            ColumnLayout {
              Layout.alignment: Qt.AlignVCenter
              spacing: 0

              Text {
                text: CalendarService.seconds
                font.family: UserInterface.textFont
                font.pixelSize: UserInterface.size(lockSurface.width, lockSurface.height, "titleSmall")
                font.weight: Font.DemiBold
                font.features: ({
                    "tnum": 1
                  })
                color: Theme.primary
                lineHeight: 1.0
              }

              Text {
                visible: !Config.clock24Hour
                text: CalendarService.period
                font.family: UserInterface.textFont
                font.pixelSize: UserInterface.size(lockSurface.width, lockSurface.height, "labelLarge")
                font.weight: Font.Medium
                color: Theme.muted
                lineHeight: 1.0
              }
            }
          }

          RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: lockSurface.gutterSpace * 2

            Text {
              text: CalendarService.weekdayText + ","
              font.family: UserInterface.textFont
              font.pixelSize: lockSurface.dateFontSize
              font.weight: Font.DemiBold
              color: Theme.text
            }

            Text {
              text: CalendarService.dayMonthText + " " + CalendarService.currentYear
              font.family: UserInterface.textFont
              font.pixelSize: lockSurface.dateFontSize
              font.weight: Font.Medium
              color: Theme.muted
            }
          }
        }

        PasswordInput {
          id: passwordInput
          Layout.alignment: Qt.AlignHCenter
          Layout.preferredWidth: lockSurface.inputWidth
          winW: lockSurface.width
          winH: lockSurface.height
          placeholderText: LockscreenService.failed ? "Incorrect password" : (OsdService.capsLockOn ? "Caps Lock is on" : "Password")
          placeholderSize: lockSurface.placeholderSize
          requireNonEmpty: true
          inputEnabled: !LockscreenService.authenticating && !IdleService.screenBlanked
          loading: LockscreenService.authenticating
          hasError: LockscreenService.failed
          surfaceColor: Theme.background
          eyeHoverColor: Theme.surface
          onTextEdited: value => {
            if (value.length > 0 && LockscreenService.failed && !clearErrorTimer.running)
              clearErrorTimer.start();
          }
          onSubmitted: value => {
            clearErrorTimer.stop();
            passwordInput.clear();
            LockscreenService.submit(value);
          }
        }
      }

      Rectangle {
        id: lockMediaPill
        visible: MediaService.hasPlayer
        anchors {
          bottom: parent.bottom
          horizontalCenter: parent.horizontalCenter
          bottomMargin: lockSurface.layoutSpace
        }
        width: lockSurface.inputWidth
        height: mediaPillArtSize + (lockSurface.sectionSpace * 2) + (MediaService.length > 0 ? (progressHeight + lockSurface.sectionSpace) : 0)
        radius: UserInterface.baseRadius
        color: Theme.background
        opacity: lockSurface.active ? 1.0 : 0.0

        readonly property int mediaPillArtSize: UserInterface.size(lockSurface.width, lockSurface.height, "titleLarge")
        readonly property int mediaBtnSize: UserInterface.size(lockSurface.width, lockSurface.height, "titleMedium")
        readonly property int mediaIconSize: UserInterface.size(lockSurface.width, lockSurface.height, "bodyMedium")
        readonly property int progressHeight: UserInterface.size(lockSurface.width, lockSurface.height, "micro")
        readonly property int progressGap: lockSurface.gutterSpace * 2

        Behavior on opacity {
          EffectAnimation {
            duration: Motion.durationMedium
          }
        }

        ColumnLayout {
          anchors {
            fill: parent
            margins: lockSurface.sectionSpace
          }
          spacing: lockSurface.sectionSpace

          RowLayout {
            Layout.fillWidth: true
            spacing: lockSurface.sectionSpace

            ClippingRectangle {
              Layout.preferredWidth: lockMediaPill.mediaPillArtSize
              Layout.preferredHeight: lockMediaPill.mediaPillArtSize
              Layout.alignment: Qt.AlignVCenter
              radius: UserInterface.baseRadius
              color: lockArtImg.visible ? Theme.surface : "transparent"

              Image {
                id: lockArtImg
                anchors.fill: parent
                source: MediaService.artUrl
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
                smooth: true
                mipmap: true
                visible: MediaService.artUrl.length > 0 && status === Image.Ready
                onStatusChanged: {
                  if (status === Image.Error && !MediaService.useRawArtFallback)
                    MediaService.useRawArtFallback = true;
                }
              }

              Text {
                anchors.centerIn: parent
                visible: !lockArtImg.visible
                text: "music_note"
                font.family: UserInterface.iconFont
                font.pixelSize: lockMediaPill.mediaIconSize
                color: Theme.muted
              }
            }

            ColumnLayout {
              Layout.fillWidth: true
              Layout.alignment: Qt.AlignVCenter
              spacing: 0

              Text {
                Layout.fillWidth: true
                text: MediaService.title
                font.family: UserInterface.textFont
                font.pixelSize: UserInterface.size(lockSurface.width, lockSurface.height, "labelLarge")
                font.weight: Font.DemiBold
                color: Theme.text
                elide: Text.ElideRight
              }

              Text {
                Layout.fillWidth: true
                text: MediaService.artist
                font.family: UserInterface.textFont
                font.pixelSize: UserInterface.size(lockSurface.width, lockSurface.height, "labelMedium")
                color: Theme.muted
                elide: Text.ElideRight
              }
            }

            MediaControls {
              Layout.alignment: Qt.AlignVCenter
              winW: lockSurface.width
              winH: lockSurface.height
              showExtraControls: false
              buttonSize: lockMediaPill.mediaBtnSize
              iconSize: lockMediaPill.mediaIconSize
              inactiveColor: Theme.surface
              inactiveHoverColor: Theme.overlay
            }
          }

          Item {
            id: lockProgressTrack
            visible: MediaService.length > 0
            Layout.fillWidth: true
            Layout.preferredHeight: lockMediaPill.progressHeight

            property real animValue: MediaService.progress
            readonly property real effectiveGap: (animValue > 0.001 && animValue < 0.999) ? lockMediaPill.progressGap : 0
            readonly property real fillWidth: width * animValue

            Behavior on animValue {
              NumberAnimation {
                duration: Motion.durationMicro
                easing.type: Easing.OutCubic
              }
            }

            Rectangle {
              anchors.verticalCenter: parent.verticalCenter
              x: 0
              width: Math.max(0, lockProgressTrack.fillWidth - (lockProgressTrack.effectiveGap * 0.5))
              height: parent.height
              radius: height * 0.5
              visible: width > 1
              color: Theme.primary
            }

            Rectangle {
              anchors.verticalCenter: parent.verticalCenter
              x: Math.min(lockProgressTrack.width, lockProgressTrack.fillWidth + (lockProgressTrack.effectiveGap * 0.5))
              width: Math.max(0, lockProgressTrack.width - x)
              height: parent.height
              radius: height * 0.5
              visible: width > 1
              color: Theme.overlay
            }
          }
        }
      }

      Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: IdleService.screenBlanked ? 1.0 : 0.0
        visible: opacity > 0.01
        focus: IdleService.screenBlanked

        Keys.onPressed: event => {
          if (IdleService.screenBlanked) {
            event.accepted = true;
            IdleService.wake();
          }
        }

        Behavior on opacity {
          EffectAnimation {
            duration: Motion.durationShort
          }
        }

        MouseArea {
          anchors.fill: parent
          enabled: IdleService.screenBlanked
          cursorShape: Qt.BlankCursor
          onPressed: IdleService.wake()
        }
      }
    }
  }
}
