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

  property bool pointerOverWidget: false
  property bool positionSwapping: false
  property bool barAtTop: desiredAtTop
  property bool barLayoutActive: alwaysShowWidgets
  property bool barHiding: false
  property bool zoneActive: alwaysShowWidgets
  property real revealTarget: alwaysShowWidgets ? 1.0 : 0.0

  readonly property bool useBarLayout: barLayoutActive || barHiding
  readonly property color barBackdropColor: useBarLayout ? Theme.background : "transparent"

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

  function frameInset(w, h) {
    return UserInterface.overviewInset(w, h, "target", 0);
  }

  function frameMargin(w, h, widgetSize) {
    return Math.max(0, Math.round((frameInset(w, h) - widgetSize) / 2));
  }

  function cornerOffsetFor(w, h, widgetSize) {
    return UserInterface.overviewInset(w, h, "margin", widgetSize);
  }

  function widgetGapFor(w, h, insetA, insetB) {
    return UserInterface.space(w, h, "section") + insetA + insetB;
  }

  function verticalMarginFor(w, h, quickH, quickCornerOffset) {
    return root.useBarLayout ? frameMargin(w, h, quickH) : Math.round(quickCornerOffset);
  }

  function clockLeftMarginFor(w, h, settingsSize, cornerOffset) {
    return root.useBarLayout ? frameMargin(w, h, settingsSize) : Math.round(cornerOffset);
  }

  function batteryRightMarginFor(verticalMargin, quickW, gap) {
    return Math.round(verticalMargin + quickW + gap);
  }

  function trayRightMarginFor(batteryRightMargin, batteryW, gap) {
    return Math.round(batteryRightMargin + batteryW + gap);
  }

  function barHeightFor(w, h) {
    return UserInterface.size(w, h, "bodyLarge") + (UserInterface.space(w, h, "section") * 4);
  }

  function setPointerOverWidget(hovered) {
    root.pointerOverWidget = hovered;
  }
}
