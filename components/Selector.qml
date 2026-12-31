import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.components

Rectangle {
  id: root

  property real winW: 0
  property real winH: 0

  property var value: 0
  property int minValue: 0
  property int maxValue: 100
  property int step: 1
  property var options: []
  property color segmentColor: Theme.overlay
  property color hoverColor: Theme.subtleTint

  signal decrement
  signal increment
  signal changed(var nextValue)

  readonly property bool hasOptions: Array.isArray(root.options) && root.options.length > 0
  readonly property int currentIndex: {
    if (!root.hasOptions)
      return -1;
    let bestIdx = 0;
    let bestDiff = Infinity;
    const isNumeric = typeof root.value === "number";
    for (let i = 0; i < root.options.length; i++) {
      const raw = root.options[i].value;
      if (raw === root.value || String(raw) === String(root.value))
        return i;
      if (isNumeric) {
        const diff = Math.abs(Number(raw) - root.value);
        if (Number.isFinite(diff) && diff < bestDiff) {
          bestDiff = diff;
          bestIdx = i;
        }
      }
    }
    return bestIdx;
  }
  readonly property string displayText: root.hasOptions ? String(root.options[root.currentIndex].label) : String(root.value)
  readonly property string widthRefText: {
    if (root.hasOptions) {
      let longest = "";
      for (let i = 0; i < root.options.length; i++) {
        const lbl = String(root.options[i].label);
        if (lbl.length > longest.length)
          longest = lbl;
      }
      return longest;
    }
    const minStr = String(root.minValue);
    const maxStr = String(root.maxValue);
    const curStr = String(root.value);
    const len = Math.max(minStr.length, maxStr.length, curStr.length);
    return "0".repeat(len);
  }

  readonly property bool canDecrement: root.hasOptions ? (root.currentIndex > 0) : (root.value > root.minValue)
  readonly property bool canIncrement: root.hasOptions ? (root.currentIndex < root.options.length - 1) : (root.value < root.maxValue)

  readonly property int sectionSpace: UserInterface.space(root.winW, root.winH, "section")
  readonly property int gutterSpace: UserInterface.space(root.winW, root.winH, "gutter")

  readonly property int controlHeight: UserInterface.size(root.winW, root.winH, "titleLarge")
  readonly property int innerPad: Math.max(2, root.gutterSpace)
  readonly property int actionSize: Math.max(16, controlHeight - (innerPad * 2))
  readonly property int actionIconSize: UserInterface.size(root.winW, root.winH, "bodySmall")
  readonly property int valueFontSize: UserInterface.size(root.winW, root.winH, "labelMedium")
  readonly property int outerRadius: UserInterface.baseRadius
  readonly property int innerRadius: UserInterface.innerRadius
  readonly property int valueWidth: Math.max(controlHeight * 1.2, Math.ceil(valueMetrics.advanceWidth) + (sectionSpace * 2))

  property var liveValue: value
  property bool heldStepping: false
  property int swapDirection: 1
  property bool initialized: false

  Component.onCompleted: Qt.callLater(() => {
    root.initialized = true;
  })

  implicitWidth: rowLayout.implicitWidth + (root.innerPad * 2)
  implicitHeight: root.controlHeight
  radius: root.outerRadius
  color: root.segmentColor
  clip: true

  onValueChanged: {
    if (!repeatTimer.running)
      liveValue = value;
  }

  onCanDecrementChanged: {
    if (!canDecrement && repeatTimer.pendingDelta < 0)
      stopHold();
  }

  onCanIncrementChanged: {
    if (!canIncrement && repeatTimer.pendingDelta > 0)
      stopHold();
  }

  function clampValue(val) {
    return Math.max(root.minValue, Math.min(root.maxValue, val));
  }

  function stopHold() {
    repeatTimer.stop();
    repeatTimer.pendingDelta = 0;
    heldStepping = false;
    liveValue = root.value;
  }

  onDisplayTextChanged: {
    if (root.initialized)
      valueSwapAnim.restart();
  }

  function applyStep(delta) {
    root.swapDirection = delta < 0 ? -1 : 1;
    if (root.hasOptions) {
      const dir = delta < 0 ? -1 : 1;
      const nextIdx = Math.max(0, Math.min(root.options.length - 1, root.currentIndex + dir));
      if (nextIdx === root.currentIndex)
        return false;
      const nextVal = root.options[nextIdx].value;
      root.liveValue = nextVal;
      if (dir < 0)
        root.decrement();
      else
        root.increment();
      root.changed(nextVal);
      return true;
    }

    const base = repeatTimer.running ? root.liveValue : root.value;
    const next = root.clampValue(base + delta);
    if (next === base)
      return false;

    root.liveValue = next;
    if (delta < 0)
      root.decrement();
    else if (delta > 0)
      root.increment();
    root.changed(next);
    return true;
  }

  function startPress(delta) {
    stopHold();
    root.applyStep(delta);
  }

  function startHoldRepeat(delta) {
    heldStepping = true;
    repeatTimer.pendingDelta = delta;
    repeatTimer.holdTicks = 0;
    repeatTimer.interval = 120;
    repeatTimer.start();
  }

  TextMetrics {
    id: valueMetrics
    font.family: UserInterface.textFont
    font.pixelSize: root.valueFontSize
    font.weight: Font.DemiBold
    text: root.widthRefText
  }

  Timer {
    id: repeatTimer
    property int pendingDelta: 0
    property int holdTicks: 0
    interval: 120
    repeat: true
    onTriggered: {
      holdTicks++;
      if (holdTicks >= 20)
        interval = 28;
      else if (holdTicks >= 10)
        interval = 45;
      else if (holdTicks >= 4)
        interval = 80;
      if (!root.applyStep(pendingDelta))
        root.stopHold();
    }
  }

  DirectionalSwapAnimation {
    id: valueSwapAnim
    fadeTargets: [valueText]
    translateTargets: [valueText]
    direction: root.swapDirection
    distance: 4
    duration: Motion.durationMicro
  }

  RowLayout {
    id: rowLayout
    anchors.fill: parent
    anchors.margins: root.innerPad
    spacing: 0

    Rectangle {
      id: minusBtn
      Layout.preferredWidth: root.actionSize
      Layout.preferredHeight: root.actionSize
      topLeftRadius: Math.max(root.innerRadius, root.outerRadius - root.innerPad)
      bottomLeftRadius: Math.max(root.innerRadius, root.outerRadius - root.innerPad)
      topRightRadius: root.innerRadius
      bottomRightRadius: root.innerRadius
      color: "transparent"
      clip: true
      opacity: root.canDecrement ? 1.0 : 0.35
      scale: (minusMouse.pressed && root.canDecrement) ? 0.92 : 1.0

      Behavior on opacity {
        EffectAnimation {
          duration: Motion.durationMicro
        }
      }

      Behavior on scale {
        SpatialAnimation {
          duration: Motion.durationMicro
        }
      }

      SurfacePlate {
        showResting: false
        plateTopLeftRadius: minusBtn.topLeftRadius
        plateBottomLeftRadius: minusBtn.bottomLeftRadius
        plateTopRightRadius: minusBtn.topRightRadius
        plateBottomRightRadius: minusBtn.bottomRightRadius
        surfaceColor: root.hoverColor
        hovered: root.enabled && minusMouse.containsMouse && root.canDecrement
        pressed: root.enabled && minusMouse.pressed && root.canDecrement
        pressedScale: 1.0
      }

      Text {
        anchors.centerIn: parent
        text: "chevron_left"
        font.family: UserInterface.iconFont
        font.pixelSize: root.actionIconSize
        color: Theme.text
      }

      Ripple {
        id: minusRipple
        topLeftRadius: minusBtn.topLeftRadius
        bottomLeftRadius: minusBtn.bottomLeftRadius
        topRightRadius: minusBtn.topRightRadius
        bottomRightRadius: minusBtn.bottomRightRadius
        rippleColor: Theme.primary
      }

      MouseArea {
        id: minusMouse
        anchors.fill: parent
        enabled: root.enabled && root.canDecrement
        hoverEnabled: root.enabled && root.canDecrement
        pressAndHoldInterval: Motion.durationMedium
        cursorShape: (root.enabled && root.canDecrement) ? Qt.PointingHandCursor : Qt.ArrowCursor
        onPressed: mouse => {
          minusRipple.trigger(mouse.x, mouse.y);
          root.startPress(-root.step);
        }
        onPressAndHold: root.startHoldRepeat(-root.step)
        onReleased: root.stopHold()
        onCanceled: root.stopHold()
        onExited: {
          if (!pressed)
            root.stopHold();
        }
      }
    }

    Item {
      id: valueBox
      Layout.preferredWidth: root.valueWidth
      Layout.fillHeight: true
      clip: true

      Text {
        id: valueText
        x: 0
        width: parent.width
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignHCenter
        text: root.displayText
        font.family: UserInterface.textFont
        font.pixelSize: root.valueFontSize
        font.weight: Font.DemiBold
        color: Theme.text
      }
    }

    Rectangle {
      id: plusBtn
      Layout.preferredWidth: root.actionSize
      Layout.preferredHeight: root.actionSize
      topLeftRadius: root.innerRadius
      bottomLeftRadius: root.innerRadius
      topRightRadius: Math.max(root.innerRadius, root.outerRadius - root.innerPad)
      bottomRightRadius: Math.max(root.innerRadius, root.outerRadius - root.innerPad)
      color: "transparent"
      clip: true
      opacity: root.canIncrement ? 1.0 : 0.35
      scale: (plusMouse.pressed && root.canIncrement) ? 0.92 : 1.0

      Behavior on opacity {
        EffectAnimation {
          duration: Motion.durationMicro
        }
      }

      Behavior on scale {
        SpatialAnimation {
          duration: Motion.durationMicro
        }
      }

      SurfacePlate {
        showResting: false
        plateTopLeftRadius: plusBtn.topLeftRadius
        plateBottomLeftRadius: plusBtn.bottomLeftRadius
        plateTopRightRadius: plusBtn.topRightRadius
        plateBottomRightRadius: plusBtn.bottomRightRadius
        surfaceColor: root.hoverColor
        hovered: root.enabled && plusMouse.containsMouse && root.canIncrement
        pressed: root.enabled && plusMouse.pressed && root.canIncrement
        pressedScale: 1.0
      }

      Text {
        anchors.centerIn: parent
        text: "chevron_right"
        font.family: UserInterface.iconFont
        font.pixelSize: root.actionIconSize
        color: Theme.text
      }

      Ripple {
        id: plusRipple
        topLeftRadius: plusBtn.topLeftRadius
        bottomLeftRadius: plusBtn.bottomLeftRadius
        topRightRadius: plusBtn.topRightRadius
        bottomRightRadius: plusBtn.bottomRightRadius
        rippleColor: Theme.primary
      }

      MouseArea {
        id: plusMouse
        anchors.fill: parent
        enabled: root.enabled && root.canIncrement
        hoverEnabled: root.enabled && root.canIncrement
        pressAndHoldInterval: Motion.durationMedium
        cursorShape: (root.enabled && root.canIncrement) ? Qt.PointingHandCursor : Qt.ArrowCursor
        onPressed: mouse => {
          plusRipple.trigger(mouse.x, mouse.y);
          root.startPress(root.step);
        }
        onPressAndHold: root.startHoldRepeat(root.step)
        onReleased: root.stopHold()
        onCanceled: root.stopHold()
        onExited: {
          if (!pressed)
            root.stopHold();
        }
      }
    }
  }
}
