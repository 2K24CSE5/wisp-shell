pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  property bool available: false
  property real brightness: 0.0
  property int _pendingPercent: -1

  readonly property int brightnessPercent: Math.round(brightness * 100)
  readonly property string iconName: {
    if (brightnessPercent < 34)
      return "brightness_low";
    if (brightnessPercent < 67)
      return "brightness_medium";
    return "brightness_high";
  }

  function refresh(): void {
    if (!queryProc.running) {
      queryProc.running = true;
    }
  }

  function setBrightness(value: real): void {
    if (!root.available)
      return;
    const clamped = Math.max(0.01, Math.min(1.0, value));
    const pct = Math.round(clamped * 100);
    root.brightness = pct / 100.0;

    if (setProc.running) {
      root._pendingPercent = pct;
      return;
    }
    setProc.command = ["brightnessctl", "set", pct + "%"];
    setProc.running = true;
  }

  Component.onCompleted: refresh()

  Timer {
    id: pollTimer
    interval: 2000
    repeat: true
    running: true
    onTriggered: root.refresh()
  }

  Process {
    id: queryProc
    command: ["brightnessctl", "-m"]

    property string buffer: ""

    stdout: SplitParser {
      onRead: data => {
        queryProc.buffer += data + "\n";
      }
    }

    onExited: (exitCode, exitStatus) => {
      const lines = queryProc.buffer.trim().split("\n");
      queryProc.buffer = "";

      if (exitCode !== 0 || lines.length === 0) {
        root.available = false;
        return;
      }

      for (let i = 0; i < lines.length; i++) {
        const line = lines[i].trim();
        if (!line)
          continue;
        // Format: device,class,current,percent%,max
        const parts = line.split(",");
        if (parts.length >= 4 && parts[1] === "backlight") {
          const pctStr = parts[3].replace("%", "");
          const pct = parseFloat(pctStr);
          if (!isNaN(pct)) {
            root.available = true;
            root.brightness = Math.max(0.0, Math.min(1.0, pct / 100.0));
            return;
          }
        }
      }

      root.available = false;
    }
  }

  Process {
    id: setProc
    running: false

    onExited: (exitCode, exitStatus) => {
      if (root._pendingPercent >= 0) {
        const nextPct = root._pendingPercent;
        root._pendingPercent = -1;
        setProc.command = ["brightnessctl", "set", nextPct + "%"];
        setProc.running = true;
      } else {
        root.refresh();
      }
    }
  }
}
