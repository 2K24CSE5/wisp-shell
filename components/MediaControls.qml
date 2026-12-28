pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.services
import qs.components

RowLayout {
  id: root

  property real winW: 0
  property real winH: 0
  property bool fillButtons: false
  property bool showExtraControls: true
  property real buttonSize: UserInterface.size(winW, winH, "titleMedium")
  property real iconSize: UserInterface.size(winW, winH, "bodyLarge")
  property color inactiveColor: Theme.surface
  property color inactiveHoverColor: Theme.overlay
  property bool highlightPlayWhenIdle: true

  readonly property bool showShuffle: root.showExtraControls && MediaService.canShuffle
  readonly property bool showRepeat: root.showExtraControls && MediaService.canRepeat

  spacing: UserInterface.space(winW, winH, "gutter")

  IconButton {
    visible: root.showShuffle
    Layout.fillWidth: root.fillButtons
    Layout.preferredWidth: root.buttonSize
    Layout.preferredHeight: root.buttonSize
    winW: root.winW
    winH: root.winH
    icon: "shuffle"
    buttonSize: root.buttonSize
    iconSize: root.iconSize
    topLeftRadius: UserInterface.baseRadius
    bottomLeftRadius: UserInterface.baseRadius
    topRightRadius: MediaService.shuffle ? UserInterface.baseRadius : UserInterface.innerRadius
    bottomRightRadius: MediaService.shuffle ? UserInterface.baseRadius : UserInterface.innerRadius
    active: MediaService.shuffle
    activeColor: Theme.primary
    activeHoverColor: Qt.lighter(Theme.primary, 1.1)
    activeIconColor: Theme.background
    backgroundColor: root.inactiveColor
    inactiveHoverColor: root.inactiveHoverColor
    interactive: true
    onClicked: MediaService.toggleShuffle()
  }

  IconButton {
    Layout.fillWidth: root.fillButtons
    Layout.preferredWidth: root.buttonSize
    Layout.preferredHeight: root.buttonSize
    winW: root.winW
    winH: root.winH
    icon: "skip_previous"
    buttonSize: root.buttonSize
    iconSize: root.iconSize
    topLeftRadius: root.showShuffle ? UserInterface.innerRadius : UserInterface.baseRadius
    bottomLeftRadius: root.showShuffle ? UserInterface.innerRadius : UserInterface.baseRadius
    topRightRadius: UserInterface.innerRadius
    bottomRightRadius: UserInterface.innerRadius
    backgroundColor: root.inactiveColor
    inactiveHoverColor: root.inactiveHoverColor
    interactive: true
    onClicked: MediaService.previous()
  }

  IconButton {
    Layout.fillWidth: root.fillButtons
    Layout.preferredWidth: root.buttonSize
    Layout.preferredHeight: root.buttonSize
    winW: root.winW
    winH: root.winH
    icon: MediaService.isPlaying ? "pause" : "play_arrow"
    buttonSize: root.buttonSize
    iconSize: root.iconSize
    radius: UserInterface.innerRadius
    active: root.highlightPlayWhenIdle || MediaService.hasPlayer
    activeColor: Theme.primary
    activeHoverColor: Qt.lighter(Theme.primary, 1.1)
    activeIconColor: Theme.background
    backgroundColor: root.inactiveColor
    inactiveHoverColor: root.inactiveHoverColor
    interactive: true
    onClicked: MediaService.togglePlay()
  }

  IconButton {
    Layout.fillWidth: root.fillButtons
    Layout.preferredWidth: root.buttonSize
    Layout.preferredHeight: root.buttonSize
    winW: root.winW
    winH: root.winH
    icon: "skip_next"
    buttonSize: root.buttonSize
    iconSize: root.iconSize
    topLeftRadius: UserInterface.innerRadius
    bottomLeftRadius: UserInterface.innerRadius
    topRightRadius: root.showRepeat ? UserInterface.innerRadius : UserInterface.baseRadius
    bottomRightRadius: root.showRepeat ? UserInterface.innerRadius : UserInterface.baseRadius
    backgroundColor: root.inactiveColor
    inactiveHoverColor: root.inactiveHoverColor
    interactive: true
    onClicked: MediaService.next()
  }

  IconButton {
    visible: root.showRepeat
    Layout.fillWidth: root.fillButtons
    Layout.preferredWidth: root.buttonSize
    Layout.preferredHeight: root.buttonSize
    winW: root.winW
    winH: root.winH
    icon: MediaService.loopStatus === "track" ? "repeat_one" : "repeat"
    buttonSize: root.buttonSize
    iconSize: root.iconSize
    topLeftRadius: MediaService.loopStatus !== "none" ? UserInterface.baseRadius : UserInterface.innerRadius
    bottomLeftRadius: MediaService.loopStatus !== "none" ? UserInterface.baseRadius : UserInterface.innerRadius
    topRightRadius: UserInterface.baseRadius
    bottomRightRadius: UserInterface.baseRadius
    active: MediaService.loopStatus !== "none"
    activeColor: Theme.primary
    activeHoverColor: Qt.lighter(Theme.primary, 1.1)
    activeIconColor: Theme.background
    backgroundColor: root.inactiveColor
    inactiveHoverColor: root.inactiveHoverColor
    interactive: true
    onClicked: MediaService.cycleRepeat()
  }
}
