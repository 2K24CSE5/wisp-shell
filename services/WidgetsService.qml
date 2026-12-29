pragma Singleton
import Quickshell
import QtQuick
import qs.configs
import qs.services

Singleton {
  id: root

  readonly property bool desiredAtTop: Config.widgetsPosition === "top"
  readonly property bool overviewOpen: Boolean(NiriService.overviewOpen)

  property bool pointerOverWidget: false
  property bool positionSwapping: false
  property bool widgetsAtTop: desiredAtTop
  property bool overviewSettled: false

  onOverviewOpenChanged: {
    if (overviewOpen) {
      overviewSettleTimer.restart();
    } else {
      overviewSettleTimer.stop();
      overviewSettled = false;
    }
  }

  Timer {
    id: overviewSettleTimer
    interval: Motion.durationWallpaper
    repeat: false
    onTriggered: {
      if (root.overviewOpen)
        root.overviewSettled = true;
    }
  }

  Connections {
    target: Config

    function onWidgetsPositionChanged() {
      if (!root.overviewOpen) {
        swapTimer.stop();
        root.positionSwapping = false;
        root.widgetsAtTop = root.desiredAtTop;
        return;
      }
      root.positionSwapping = true;
      swapTimer.restart();
    }
  }

  Timer {
    id: swapTimer
    interval: Motion.durationMedium + 40
    repeat: false
    onTriggered: {
      root.widgetsAtTop = root.desiredAtTop;
      root.positionSwapping = false;
    }
  }

  function cornerOffsetFor(w, h, widgetSize) {
    return UserInterface.overviewInset(w, h, "margin", widgetSize);
  }

  function widgetGapFor(w, h, insetA, insetB) {
    return UserInterface.space(w, h, "section") + insetA + insetB;
  }

  function batteryRightMarginFor(verticalMargin, quickW, gap) {
    return Math.round(verticalMargin + quickW + gap);
  }

  function trayRightMarginFor(batteryRightMargin, batteryW, gap) {
    return Math.round(batteryRightMargin + batteryW + gap);
  }

  function privacyRightMarginFor(trayRightMargin, trayW, gap) {
    return Math.round(trayRightMargin + trayW + gap);
  }

  function setPointerOverWidget(hovered) {
    root.pointerOverWidget = hovered;
  }
}
