import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.components

IconButton {
  id: root

  property bool loading: false
  readonly property bool effectiveLoading: loading || minSpinTimer.running
  property real scanProgress: effectiveLoading ? 1.0 : 0.0

  onLoadingChanged: {
    if (loading)
      minSpinTimer.restart();
  }

  Timer {
    id: minSpinTimer
    interval: 600
    repeat: false
  }

  icon: ""
  buttonSize: UserInterface.size(winW, winH, "titleLarge")
  iconSize: UserInterface.size(winW, winH, "bodyLarge")
  Layout.preferredWidth: buttonSize
  Layout.preferredHeight: buttonSize

  Behavior on scanProgress {
    SpatialAnimation {}
  }

  Text {
    anchors.centerIn: parent
    text: "refresh"
    font.family: UserInterface.iconFont
    font.pixelSize: root.iconSize
    color: Theme.text
    opacity: 1.0 - root.scanProgress
    scale: 1.0 - (0.2 * root.scanProgress)
    rotation: 45 * root.scanProgress
  }

  LoadingIndicator {
    anchors.centerIn: parent
    iconSize: Math.round(root.iconSize * 0.85)
    running: root.effectiveLoading
    opacity: root.scanProgress
    scale: 0.8 + (0.2 * root.scanProgress)
  }
}
