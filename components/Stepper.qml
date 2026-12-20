import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.components

RowLayout {
  id: root

  property real winW: 0
  property real winH: 0

  property int value: 0
  property int minValue: 0
  property int maxValue: 100
  property int step: 1

  signal decrement
  signal increment
  signal changed(int nextValue)

  readonly property bool canDecrement: root.value > root.minValue
  readonly property bool canIncrement: root.value < root.maxValue

  readonly property int gapSpacing: UserInterface.space(root.winW, root.winH, "section")
  readonly property int sectionSpace: UserInterface.space(root.winW, root.winH, "section")

  readonly property int actionSize: UserInterface.size(root.winW, root.winH, "titleMedium")
  readonly property int actionIconSize: UserInterface.size(root.winW, root.winH, "bodySmall")
  readonly property int valueFontSize: UserInterface.size(root.winW, root.winH, "labelLarge")

  property int liveValue: value
  property bool heldStepping: false

  spacing: root.gapSpacing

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

  function applyStep(delta) {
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
    repeatTimer.start();
  }

  TextMetrics {
    id: valueMetrics
    font.family: UserInterface.textFont
    font.pixelSize: root.valueFontSize
    font.weight: Font.Medium
    text: String(root.value)
  }

  Timer {
    id: repeatTimer
    property int pendingDelta: 0
    interval: Motion.durationMicro
    repeat: true
    onTriggered: {
      if (!root.applyStep(pendingDelta))
        root.stopHold();
    }
  }

  Rectangle {
    id: minusBtn
    Layout.preferredWidth: root.actionSize
    Layout.preferredHeight: root.actionSize
    radius: UserInterface.baseRadius
    color: "transparent"
    opacity: root.canDecrement ? 1.0 : 0.45
    scale: (minusMouse.pressed && root.canDecrement) ? 0.94 : ((minusMouse.containsMouse && root.canDecrement) ? 1.03 : 1.0)

    Behavior on scale {
      NumberAnimation {
        duration: Motion.durationMicro
        easing.type: Easing.Bezier
        easing.bezierCurve: Motion.expressiveSpatial
      }
    }

    HoverPlate {
      id: minusHover
      surfaceColor: Theme.overlay
      hovered: minusMouse.containsMouse && root.canDecrement
      pressed: minusMouse.pressed && root.canDecrement
      pressedScale: 1.0
    }

    Text {
      anchors.centerIn: parent
      text: "remove"
      font.family: UserInterface.iconFont
      font.pixelSize: root.actionIconSize
      color: Theme.text
    }

    Ripple {
      id: minusRipple
      cornerRadius: parent.radius
      rippleColor: Theme.text
    }

    MouseArea {
      id: minusMouse
      anchors.fill: parent
      enabled: root.canDecrement
      hoverEnabled: true
      pressAndHoldInterval: Motion.durationMedium
      cursorShape: root.canDecrement ? Qt.PointingHandCursor : Qt.ArrowCursor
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

  Rectangle {
    id: valueBox
    Layout.preferredWidth: Math.max(root.actionSize * 1.4, valueMetrics.advanceWidth + root.sectionSpace * 2)
    Layout.preferredHeight: root.actionSize
    radius: UserInterface.baseRadius
    color: Theme.overlay

    Text {
      anchors.centerIn: parent
      text: String(root.value)
      font.family: UserInterface.textFont
      font.pixelSize: root.valueFontSize
      font.weight: Font.Medium
      color: Theme.text
    }
  }

  Rectangle {
    id: plusBtn
    Layout.preferredWidth: root.actionSize
    Layout.preferredHeight: root.actionSize
    radius: UserInterface.baseRadius
    color: "transparent"
    opacity: root.canIncrement ? 1.0 : 0.45
    scale: (plusMouse.pressed && root.canIncrement) ? 0.94 : ((plusMouse.containsMouse && root.canIncrement) ? 1.03 : 1.0)

    Behavior on scale {
      NumberAnimation {
        duration: Motion.durationMicro
        easing.type: Easing.Bezier
        easing.bezierCurve: Motion.expressiveSpatial
      }
    }

    HoverPlate {
      id: plusHover
      surfaceColor: Theme.overlay
      hovered: plusMouse.containsMouse && root.canIncrement
      pressed: plusMouse.pressed && root.canIncrement
      pressedScale: 1.0
    }

    Text {
      anchors.centerIn: parent
      text: "add"
      font.family: UserInterface.iconFont
      font.pixelSize: root.actionIconSize
      color: Theme.text
    }

    Ripple {
      id: plusRipple
      cornerRadius: parent.radius
      rippleColor: Theme.text
    }

    MouseArea {
      id: plusMouse
      anchors.fill: parent
      enabled: root.canIncrement
      hoverEnabled: true
      pressAndHoldInterval: Motion.durationMedium
      cursorShape: root.canIncrement ? Qt.PointingHandCursor : Qt.ArrowCursor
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
