pragma Singleton
import Quickshell
import QtQuick
import qs.configs
import qs.services

Singleton {
  id: root

  readonly property bool alwaysShowWidgets: Boolean(Config.alwaysShowWidgets)
  readonly property bool desiredAtTop: Config.widgetsPosition === "top"
  readonly property bool overviewOpen: Boolean(NiriService.overviewOpen)

  property bool positionSwapping: false
  property bool barAtTop: desiredAtTop
  property bool barLayoutActive: alwaysShowWidgets
  property bool barHiding: false
  property bool zoneActive: alwaysShowWidgets
  property real revealTarget: alwaysShowWidgets ? 1.0 : 0.0

  readonly property bool barModeActive: alwaysShowWidgets

  Component.onCompleted: {
    barAtTop = desiredAtTop;
    barLayoutActive = alwaysShowWidgets;
    barHiding = false;
    zoneActive = alwaysShowWidgets;
    revealTarget = alwaysShowWidgets ? 1.0 : 0.0;
  }

  Connections {
    target: Config

    function onWidgetsPositionChanged() {
      const hasVisibleWidgets = root.overviewOpen || root.alwaysShowWidgets;
      if (!hasVisibleWidgets) {
        swapTimer.stop();
        root.positionSwapping = false;
        root.barAtTop = root.desiredAtTop;
        return;
      }
      root.positionSwapping = true;
      swapTimer.restart();
    }
  }

  onAlwaysShowWidgetsChanged: {
    if (alwaysShowWidgets) {
      layoutReleaseTimer.stop();
      zoneReleaseTimer.stop();
      barHiding = false;
      barLayoutActive = true;
      zoneActive = true;
      revealTarget = 1.0;
    } else {
      barHiding = true;
      revealTarget = 0.0;
      layoutReleaseTimer.restart();
      zoneReleaseTimer.restart();
    }
  }

  Timer {
    id: swapTimer
    interval: Motion.durationMedium + 40
    repeat: false
    onTriggered: {
      root.barAtTop = root.desiredAtTop;
      root.positionSwapping = false;
    }
  }

  Timer {
    id: layoutReleaseTimer
    interval: Motion.durationWallpaper + 80
    repeat: false
    onTriggered: {
      if (!root.alwaysShowWidgets) {
        root.barLayoutActive = false;
        root.barHiding = false;
      }
    }
  }

  Timer {
    id: zoneReleaseTimer
    interval: Motion.durationMedium + 40
    repeat: false
    onTriggered: {
      if (!root.alwaysShowWidgets)
        root.zoneActive = false;
    }
  }
}
