pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.configs

Singleton {
  id: root

  property bool reloadingNiri: false
  property string niriStatusText: ""
  property bool niriStatusError: false

  function reloadNiri(): void {
    if (validateProc.running || reloadProc.running)
      return;
    reloadingNiri = true;
    niriStatusText = "";
    niriStatusError = false;
    validateProc.command = ["niri", "validate", "-c", Directory.expand(Directory.niriConfigFile)];
    validateProc.running = true;
  }

  Process {
    id: validateProc
    property string errBuf: ""
    stderr: StdioCollector {
      onStreamFinished: validateProc.errBuf = String(text || "").trim()
    }
    onExited: exitCode => {
      if (exitCode !== 0) {
        root.reloadingNiri = false;
        root.niriStatusError = true;
        const firstLine = validateProc.errBuf.split("\n").find(l => l.trim().length > 0) || "Niri config validation failed";
        root.niriStatusText = firstLine.trim();
        validateProc.errBuf = "";
        return;
      }
      validateProc.errBuf = "";
      reloadProc.command = ["niri", "msg", "action", "load-config-file"];
      reloadProc.running = true;
    }
  }

  Process {
    id: reloadProc
    property string errBuf: ""
    stderr: StdioCollector {
      onStreamFinished: reloadProc.errBuf = String(text || "").trim()
    }
    onExited: exitCode => {
      root.reloadingNiri = false;
      if (exitCode === 0) {
        root.niriStatusError = false;
        root.niriStatusText = "Niri configuration validated and reloaded";
      } else {
        root.niriStatusError = true;
        root.niriStatusText = reloadProc.errBuf || "Failed to reload Niri config";
      }
      reloadProc.errBuf = "";
    }
  }
}
