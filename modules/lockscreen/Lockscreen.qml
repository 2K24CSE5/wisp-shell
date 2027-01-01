pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Wayland
import Quickshell.Widgets
import qs.components
import qs.services
import qs.configs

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
      readonly property int cardWidth: UserInterface.size(width, height, "lockCardWidth")
      readonly property int mediaWidth: UserInterface.size(width, height, "lockInputWidth")
      readonly property int placeholderSize: UserInterface.size(width, height, "labelLarge")
      readonly property int statusIconSize: UserInterface.size(width, height, "titleSmall")
      readonly property int statusSubFontSize: UserInterface.size(width, height, "labelMedium")
      readonly property int pillHeight: UserInterface.size(width, height, "titleMedium")
      readonly property int pillIconSize: UserInterface.size(width, height, "bodyMedium")
      readonly property int mediaArtSize: UserInterface.size(width, height, "titleLarge")
      readonly property int progressHeight: UserInterface.size(width, height, "micro")
      readonly property int dividerThickness: Math.max(1, Math.round(gutterSpace / 4))
      readonly property color cardSurface: Theme.backdrop
      readonly property color sectionSurface: Theme.surfaceBackdrop
      readonly property color controlSurface: Theme.overlayBackdrop
      readonly property color controlHover: Theme.subtleTint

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
          id: lockSharpBg
          anchors.fill: parent
          source: WallpaperService.displayedSource
          fillMode: Image.PreserveAspectCrop
          sourceSize: Qt.size(Math.max(1, Math.round(width)), Math.max(1, Math.round(height)))
          asynchronous: true
          cache: true
          smooth: true
          mipmap: true
          visible: WallpaperService.displayedSource.length > 0 && status === Image.Ready
        }
      }

      Rectangle {
        id: statusGroup
        color: lockSurface.cardSurface
        visible: showNotifTile || showConnTile || showBatteryTile
        anchors {
          top: parent.top
          right: parent.right
          topMargin: lockSurface.layoutSpace
          rightMargin: lockSurface.layoutSpace
        }
        radius: UserInterface.baseRadius
        implicitWidth: statusRow.implicitWidth + (innerPad * 2)
        implicitHeight: lockSurface.pillHeight + (innerPad * 2)
        opacity: lockSurface.active ? 1.0 : 0.0

        Behavior on opacity {
          EffectAnimation {
            duration: Motion.durationMedium
          }
        }

        readonly property int innerPad: lockSurface.gutterSpace
        readonly property int iconGap: lockSurface.gutterSpace * 2
        readonly property bool showNotifTile: NotificationService.doNotDisturb || NotificationService.unreadCount > 0
        readonly property bool showConnTile: NetworkService.iconName.length > 0 || (BluetoothService.available && BluetoothService.iconName.length > 0)
        readonly property bool showBatteryTile: BatteryService.available

        RowLayout {
          id: statusRow
          anchors.centerIn: parent
          spacing: lockSurface.sectionSpace

          RowLayout {
            visible: statusGroup.showNotifTile
            spacing: statusGroup.iconGap
            Layout.leftMargin: lockSurface.sectionSpace
            Layout.rightMargin: (statusGroup.showConnTile || statusGroup.showBatteryTile) ? 0 : lockSurface.sectionSpace

            Text {
              text: NotificationService.doNotDisturb ? "notifications_off" : "notifications"
              font.family: UserInterface.iconFont
              font.pixelSize: lockSurface.pillIconSize
              color: NotificationService.doNotDisturb ? Theme.muted : Theme.primary
              Layout.alignment: Qt.AlignVCenter
            }

            Text {
              visible: !NotificationService.doNotDisturb && NotificationService.unreadCount > 0
              text: String(NotificationService.unreadCount)
              font.family: UserInterface.textFont
              font.pixelSize: lockSurface.placeholderSize
              font.weight: Font.Bold
              font.features: ({
                  "tnum": 1
                })
              color: Theme.text
              Layout.alignment: Qt.AlignVCenter
            }
          }

          Rectangle {
            visible: statusGroup.showNotifTile && (statusGroup.showConnTile || statusGroup.showBatteryTile)
            Layout.preferredWidth: lockSurface.dividerThickness
            Layout.preferredHeight: lockSurface.pillIconSize
            color: lockSurface.controlSurface
            Layout.alignment: Qt.AlignVCenter
          }

          RowLayout {
            visible: statusGroup.showConnTile
            spacing: lockSurface.sectionSpace
            Layout.leftMargin: statusGroup.showNotifTile ? 0 : lockSurface.sectionSpace
            Layout.rightMargin: statusGroup.showBatteryTile ? 0 : lockSurface.sectionSpace

            Text {
              visible: NetworkService.iconName.length > 0
              text: NetworkService.iconName
              font.family: UserInterface.iconFont
              font.pixelSize: lockSurface.pillIconSize
              color: (NetworkService.isWifi || NetworkService.isEthernet) ? Theme.text : Theme.muted
              Layout.alignment: Qt.AlignVCenter
            }

            Text {
              visible: BluetoothService.available && BluetoothService.iconName.length > 0
              text: BluetoothService.iconName
              font.family: UserInterface.iconFont
              font.pixelSize: lockSurface.pillIconSize
              color: BluetoothService.connected ? Theme.primary : (BluetoothService.powered ? Theme.text : Theme.muted)
              Layout.alignment: Qt.AlignVCenter
            }
          }

          Rectangle {
            visible: statusGroup.showConnTile && statusGroup.showBatteryTile
            Layout.preferredWidth: lockSurface.dividerThickness
            Layout.preferredHeight: lockSurface.pillIconSize
            color: lockSurface.controlSurface
            Layout.alignment: Qt.AlignVCenter
          }

          RowLayout {
            visible: statusGroup.showBatteryTile
            spacing: statusGroup.iconGap
            Layout.leftMargin: (statusGroup.showNotifTile || statusGroup.showConnTile) ? 0 : lockSurface.sectionSpace
            Layout.rightMargin: lockSurface.sectionSpace

            Text {
              text: BatteryService.iconName
              font.family: UserInterface.iconFont
              font.pixelSize: lockSurface.pillIconSize
              color: (BatteryService.isLow || BatteryService.isWarning) ? Theme.error : (BatteryService.charging ? Theme.primary : Theme.text)
              Layout.alignment: Qt.AlignVCenter
            }

            Text {
              text: BatteryService.percentage + "%"
              font.family: UserInterface.textFont
              font.pixelSize: lockSurface.placeholderSize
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

      Rectangle {
        id: lockCard
        color: lockSurface.cardSurface
        anchors.centerIn: parent
        width: lockSurface.cardWidth
        implicitHeight: lockCardCol.implicitHeight + (lockSurface.layoutSpace * 2)
        radius: UserInterface.baseRadius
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
          id: lockCardCol
          anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            leftMargin: lockSurface.layoutSpace
            rightMargin: lockSurface.layoutSpace
          }
          spacing: lockSurface.layoutSpace * 2

          Column {
            Layout.fillWidth: true
            spacing: lockSurface.gutterSpace * 2

            Row {
              anchors.horizontalCenter: parent.horizontalCenter
              spacing: lockSurface.sectionSpace

              Text {
                id: clockText
                text: (Config.clock24Hour ? String(CalendarService.hours24) : String(CalendarService.hours12)).padStart(2, "0") + ":" + CalendarService.minutes
                font.family: UserInterface.textFont
                font.pixelSize: lockSurface.clockFontSize
                font.weight: Font.Bold
                font.features: ({
                    "tnum": 1
                  })
                color: Theme.text
                lineHeight: 1.0
                anchors.verticalCenter: parent.verticalCenter
              }

              Column {
                visible: Config.calendarShowSeconds || !Config.clock24Hour
                anchors.verticalCenter: parent.verticalCenter
                spacing: 0

                Text {
                  visible: Config.calendarShowSeconds
                  text: CalendarService.seconds
                  font.family: UserInterface.textFont
                  font.pixelSize: lockSurface.statusIconSize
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
                  font.pixelSize: lockSurface.placeholderSize
                  font.weight: Font.Medium
                  color: Theme.muted
                  lineHeight: 1.0
                }
              }
            }

            Row {
              anchors.horizontalCenter: parent.horizontalCenter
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
            Layout.fillWidth: true
            winW: lockSurface.width
            winH: lockSurface.height
            placeholderText: LockscreenService.failed ? "Incorrect password" : (OsdService.capsLockOn ? "Caps Lock is on" : "Password")
            placeholderSize: lockSurface.placeholderSize
            requireNonEmpty: true
            inputEnabled: !LockscreenService.authenticating && !IdleService.screenBlanked
            loading: LockscreenService.authenticating
            hasError: LockscreenService.failed
            surfaceColor: lockSurface.sectionSurface
            eyeHoverColor: lockSurface.controlHover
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
      }

      Rectangle {
        id: lockMediaPill
        color: lockSurface.cardSurface
        visible: MediaService.hasPlayer
        anchors {
          bottom: parent.bottom
          horizontalCenter: parent.horizontalCenter
          bottomMargin: lockSurface.layoutSpace
        }
        width: lockSurface.mediaWidth
        height: lockSurface.mediaArtSize + (lockSurface.sectionSpace * 2) + (MediaService.length > 0 ? (lockSurface.progressHeight + lockSurface.sectionSpace) : 0)
        radius: UserInterface.baseRadius
        opacity: lockSurface.active ? 1.0 : 0.0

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
              Layout.preferredWidth: lockSurface.mediaArtSize
              Layout.preferredHeight: lockSurface.mediaArtSize
              Layout.alignment: Qt.AlignVCenter
              radius: UserInterface.baseRadius
              color: lockArtImg.visible ? lockSurface.sectionSurface : "transparent"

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
                font.pixelSize: lockSurface.pillIconSize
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
                font.pixelSize: lockSurface.placeholderSize
                font.weight: Font.DemiBold
                color: Theme.text
                elide: Text.ElideRight
              }

              Text {
                Layout.fillWidth: true
                text: MediaService.artist
                font.family: UserInterface.textFont
                font.pixelSize: lockSurface.statusSubFontSize
                color: Theme.muted
                elide: Text.ElideRight
              }
            }

            MediaControls {
              Layout.alignment: Qt.AlignVCenter
              winW: lockSurface.width
              winH: lockSurface.height
              showExtraControls: false
              buttonSize: lockSurface.pillHeight
              iconSize: lockSurface.pillIconSize
              inactiveColor: lockSurface.sectionSurface
              inactiveHoverColor: lockSurface.controlHover
            }
          }

          CapsuleBar {
            visible: MediaService.length > 0
            Layout.fillWidth: true
            Layout.preferredHeight: lockSurface.progressHeight
            value: MediaService.progress
            gap: lockMediaPill.progressGap
            fillColor: Theme.primary
            trackColor: lockSurface.controlSurface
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
