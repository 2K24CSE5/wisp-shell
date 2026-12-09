pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  readonly property string homeDir: Quickshell.env("HOME")
  readonly property string cacheBase: Quickshell.env("XDG_CACHE_HOME") || (homeDir + "/.cache")
  readonly property string cacheDir: cacheBase + "/wisp-shell"

  readonly property string settingsFile: cacheDir + "/settings.json"
  readonly property string colorsFile: cacheDir + "/colors.json"

  property bool ready: false

  function expand(path) {
    if (typeof path !== "string")
      return "";
    let clean = path.trim().replace(/^file:\/\//, "");
    if (clean.startsWith("~/") && homeDir.length > 0) {
      clean = homeDir + clean.slice(1);
    }
    return clean;
  }

  function toFileUrl(path) {
    const clean = expand(path);
    return clean ? ("file://" + clean) : "";
  }

  Component.onCompleted: mkdirProc.running = true

  Process {
    id: mkdirProc
    command: ["mkdir", "-p", root.cacheDir]
    onRunningChanged: {
      if (!running) {
        root.ready = true;
      }
    }
  }
}
