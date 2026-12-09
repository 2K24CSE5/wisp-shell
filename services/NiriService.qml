pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  readonly property string socketPath: Quickshell.env("NIRI_SOCKET")
  readonly property bool available: socketPath.length > 0

  property bool overviewOpen: false

  function handleEventLine(line) {
    const trimmed = line.trim();
    if (trimmed.length === 0)
      return;

    try {
      const event = JSON.parse(trimmed);
      if (event && typeof event.OverviewOpenedOrClosed === "object" && event.OverviewOpenedOrClosed !== null) {
        overviewOpen = Boolean(event.OverviewOpenedOrClosed.is_open);
      }
    } catch (e) {
      console.warn("NiriService: failed to parse event:", e);
    }
  }

  Process {
    id: eventStreamProc
    running: root.available
    command: ["niri", "msg", "--json", "event-stream"]

    stdout: SplitParser {
      onRead: data => root.handleEventLine(data)
    }

    stderr: SplitParser {
      splitMarker: ""
      onRead: data => {
        const msg = data.trim();
        if (msg.length > 0)
          console.warn("NiriService stderr:", msg);
      }
    }

    onRunningChanged: {
      if (!running && root.available) {
        reconnectTimer.restart();
      }
    }
  }

  Timer {
    id: reconnectTimer
    interval: 1000
    repeat: false
    onTriggered: {
      if (root.available && !eventStreamProc.running) {
        eventStreamProc.running = true;
      }
    }
  }
}
