pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
  id: root

  property bool isOpen: false
  property rect anchorRect: Qt.rect(0, 0, 0, 0)
  property bool showPointer: true
  property bool selectingRegion: false
  property string regionImagePath: ""
  property string pendingMode: ""
  property string tempRawPath: "/tmp/wisp-screenshot-raw.png"

  function open(): void {
    anchorRect = Qt.rect(0, 0, 0, 0);
    isOpen = true;
  }

  function close(): void {
    isOpen = false;
  }

  function toggle(): void {
    isOpen ? close() : open();
  }

  function toggleFromWidget(rect): void {
    if (isOpen) {
      close();
    } else {
      anchorRect = rect;
      isOpen = true;
    }
  }

  function toggleShowPointer(): void {
    showPointer = !showPointer;
  }

  function makeOutputPath(): string {
    const now = new Date();
    const pad = n => String(n).padStart(2, "0");
    const stamp = now.getFullYear() + "-" + pad(now.getMonth() + 1) + "-" + pad(now.getDate())
      + " " + pad(now.getHours()) + "-" + pad(now.getMinutes()) + "-" + pad(now.getSeconds());
    const home = Quickshell.env("HOME") || "/tmp";
    return home + "/Pictures/Screenshots/Screenshot from " + stamp + ".png";
  }

  function runCapture(mode: string): void {
    if (captureProc.running)
      return;
    const ptr = root.showPointer ? "true" : "false";
    if (mode === "region") {
      root.regionImagePath = "";
      captureProc.isRegionPrep = true;
      const grimPtr = root.showPointer ? "-c " : "";
      captureProc.command = ["sh", "-c", "rm -f '" + root.tempRawPath + "' && mkdir -p \"$HOME/Pictures/Screenshots\" && if command -v grim >/dev/null; then grim " + grimPtr + "'" + root.tempRawPath + "'; else niri msg action screenshot --show-pointer " + ptr + "; exit 2; fi"];
    } else if (mode === "screen") {
      captureProc.isRegionPrep = false;
      captureProc.command = ["niri", "msg", "action", "screenshot-screen", "--show-pointer", ptr];
    } else if (mode === "window") {
      captureProc.isRegionPrep = false;
      captureProc.command = ["niri", "msg", "action", "screenshot-window", "--show-pointer", ptr];
    } else {
      return;
    }
    captureProc.running = true;
  }

  function capture(mode: string): void {
    if (root.isOpen) {
      root.pendingMode = mode;
      root.close();
      captureTimer.restart();
    } else {
      root.runCapture(mode);
    }
  }

  function captureRegion(): void {
    root.capture("region");
  }

  function captureScreen(): void {
    root.capture("screen");
  }

  function captureWindow(): void {
    root.capture("window");
  }

  function cancelRegion(reopenPanel = true): void {
    root.selectingRegion = false;
    root.regionImagePath = "";
    cleanupProc.running = true;
    if (reopenPanel)
      root.isOpen = true;
  }

  function finishRegionSaved(outPath: string): void {
    root.selectingRegion = false;
    root.regionImagePath = "";
    const esc = s => "'" + String(s).replace(/'/g, "'\\''") + "'";
    const pathArg = esc(outPath);
    const tmpArg = esc(root.tempRawPath);
    finishProc.command = ["sh", "-c", "rm -f " + tmpArg + "; if command -v wl-copy >/dev/null; then wl-copy --type image/png < " + pathArg + "; fi; if command -v notify-send >/dev/null; then notify-send -a niri -i " + pathArg + " 'Screenshot captured' 'You can paste the image from the clipboard.'; fi"];
    finishProc.running = true;
  }

  Timer {
    id: captureTimer
    interval: 220
    repeat: false
    onTriggered: {
      const mode = root.pendingMode;
      root.pendingMode = "";
      if (mode.length > 0)
        root.runCapture(mode);
    }
  }

  Process {
    id: captureProc
    property bool isRegionPrep: false
    running: false
    onExited: exitCode => {
      if (isRegionPrep && exitCode === 0) {
        root.regionImagePath = "file://" + root.tempRawPath + "?t=" + Date.now();
        root.selectingRegion = true;
      }
      isRegionPrep = false;
    }
  }

  Process {
    id: cleanupProc
    running: false
    command: ["rm", "-f", root.tempRawPath]
  }

  Component.onCompleted: cleanupProc.running = true

  Process {
    id: finishProc
    running: false
  }

  Connections {
    target: NiriService
    function onOverviewOpenChanged() {
      if (root.isOpen)
        root.close();
      if (root.selectingRegion)
        root.cancelRegion(false);
    }
  }

  IpcHandler {
    target: "screenshot"

    function open(): void {
      root.open();
    }

    function close(): void {
      root.close();
    }

    function toggle(): void {
      root.toggle();
    }

    function region(): void {
      root.captureRegion();
    }

    function screen(): void {
      root.captureScreen();
    }

    function window(): void {
      root.captureWindow();
    }
  }
}
