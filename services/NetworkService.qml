pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  readonly property bool connected: activeType !== "none"
  readonly property bool isEthernet: activeType === "ethernet"
  readonly property bool isWifi: activeType === "wifi"

  property string activeType: "none"
  property string ssid: ""

  readonly property string iconName: {
    if (isEthernet)
      return "settings_ethernet";
    if (isWifi)
      return "wifi";
    return "wifi_off";
  }

  function refresh(): void {
    if (!activeQueryProc.running) {
      activeQueryProc.running = true;
    }
  }

  Component.onCompleted: refresh()

  Process {
    id: monitorProc
    command: ["nmcli", "monitor"]
    running: true

    stdout: SplitParser {
      onRead: data => {
        if (data && data.trim().length > 0) {
          debounceTimer.restart();
        }
      }
    }

    onExited: (exitCode, exitStatus) => {
      restartTimer.restart();
    }
  }

  Timer {
    id: debounceTimer
    interval: 150
    repeat: false
    onTriggered: root.refresh()
  }

  Timer {
    id: restartTimer
    interval: 2000
    repeat: false
    onTriggered: {
      if (!monitorProc.running) {
        monitorProc.running = true;
      }
    }
  }

  Process {
    id: activeQueryProc
    command: ["nmcli", "-t", "-f", "TYPE,STATE", "con", "show", "--active"]

    property string buffer: ""

    stdout: SplitParser {
      onRead: data => {
        activeQueryProc.buffer += data + "\n";
      }
    }

    onExited: (exitCode, exitStatus) => {
      const lines = activeQueryProc.buffer.trim().split("\n");
      activeQueryProc.buffer = "";

      let hasEthernet = false;
      let hasWifi = false;

      for (let i = 0; i < lines.length; i++) {
        const line = lines[i].trim();
        if (!line)
          continue;
        const parts = line.split(":");
        const type = parts[0] || "";
        const state = parts[1] || "";
        if (state === "activated") {
          if (type.indexOf("ethernet") !== -1)
            hasEthernet = true;
          else if (type.indexOf("wireless") !== -1 || type === "wifi")
            hasWifi = true;
        }
      }

      if (hasEthernet) {
        root.activeType = "ethernet";
        root.ssid = "";
      } else if (hasWifi) {
        root.activeType = "wifi";
        if (!ssidQueryProc.running) {
          ssidQueryProc.running = true;
        }
      } else {
        root.activeType = "none";
        root.ssid = "";
      }
    }
  }

  Process {
    id: ssidQueryProc
    command: ["nmcli", "-t", "-f", "ACTIVE,SSID", "dev", "wifi"]

    property string buffer: ""

    stdout: SplitParser {
      onRead: data => {
        ssidQueryProc.buffer += data + "\n";
      }
    }

    onExited: (exitCode, exitStatus) => {
      const lines = ssidQueryProc.buffer.trim().split("\n");
      ssidQueryProc.buffer = "";

      for (let i = 0; i < lines.length; i++) {
        const line = lines[i].trim();
        if (line.startsWith("yes:")) {
          const parts = line.split(":");
          root.ssid = parts[1] || "";
          return;
        }
      }
    }
  }
}
