pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
  id: root

  property string osName: ""
  property string kernelVersion: ""
  property string hostName: ""
  property string uptimeText: ""
  property string cpuName: ""
  property string memoryText: ""
  property string gpuName: ""
  property string niriVersion: ""
  property string quickshellVersion: ""
  property bool infoReady: false

  readonly property var specRows: {
    const rows = [];
    if (osName.length > 0)
      rows.push({ label: "OS", value: osName });
    if (niriVersion.length > 0)
      rows.push({ label: "Compositor", value: niriVersion });
    if (quickshellVersion.length > 0)
      rows.push({ label: "Shell", value: quickshellVersion });
    if (kernelVersion.length > 0)
      rows.push({ label: "Kernel", value: kernelVersion });
    if (hostName.length > 0)
      rows.push({ label: "Hostname", value: hostName });
    if (uptimeText.length > 0)
      rows.push({ label: "Uptime", value: uptimeText });
    if (cpuName.length > 0)
      rows.push({ label: "Processor", value: cpuName });
    if (gpuName.length > 0)
      rows.push({ label: "Graphics", value: gpuName });
    if (memoryText.length > 0)
      rows.push({ label: "Memory", value: memoryText });
    return rows;
  }

  function refresh(): void {
    if (infoProc.running)
      return;
    infoProc.running = true;
  }

  Process {
    id: infoProc
    running: false
    command: ["sh", "-c", [
      "os=$(grep -m1 '^PRETTY_NAME=' /etc/os-release 2>/dev/null | cut -d= -f2- | tr -d '\"')",
      "kernel=$(uname -r 2>/dev/null)",
      "host=$(uname -n 2>/dev/null)",
      "up=$(awk '{ s=int($1); d=int(s/86400); h=int((s%86400)/3600); m=int((s%3600)/60); if (d>0) printf \"%dd %dh %dm\", d, h, m; else if (h>0) printf \"%dh %dm\", h, m; else printf \"%dm\", m }' /proc/uptime 2>/dev/null)",
      "cpu=$(grep -m1 'model name' /proc/cpuinfo 2>/dev/null | cut -d: -f2- | sed 's/^ *//')",
      "mem=$(awk '/MemTotal:/ { printf \"%.1f GiB\", $2 / 1048576 }' /proc/meminfo 2>/dev/null)",
      "gpu=$(command -v lspci >/dev/null && lspci 2>/dev/null | grep -iE 'vga|3d|display' | head -n1 | sed 's/^[^:]*:[^:]*: *//' || true)",
      "niri=$(command -v niri >/dev/null && niri --version 2>/dev/null | head -n1 || true)",
      "qs=$(command -v qs >/dev/null && qs --version 2>/dev/null | head -n1 | sed 's/ (.*//' || true)",
      "printf 'OS=%s\\nKERNEL=%s\\nHOST=%s\\nUP=%s\\nCPU=%s\\nMEM=%s\\nGPU=%s\\nNIRI=%s\\nQS=%s\\n' \"$os\" \"$kernel\" \"$host\" \"$up\" \"$cpu\" \"$mem\" \"$gpu\" \"$niri\" \"$qs\""
    ].join("; ")]

    stdout: StdioCollector {
      onStreamFinished: {
        const lines = text.split("\n");
        for (let i = 0; i < lines.length; i++) {
          const idx = lines[i].indexOf("=");
          if (idx <= 0)
            continue;
          const key = lines[i].slice(0, idx);
          const val = lines[i].slice(idx + 1).trim();
          if (key === "OS")
            root.osName = val;
          else if (key === "KERNEL")
            root.kernelVersion = val;
          else if (key === "HOST")
            root.hostName = val;
          else if (key === "UP")
            root.uptimeText = val;
          else if (key === "CPU")
            root.cpuName = val;
          else if (key === "MEM")
            root.memoryText = val;
          else if (key === "GPU")
            root.gpuName = val;
          else if (key === "NIRI")
            root.niriVersion = val;
          else if (key === "QS")
            root.quickshellVersion = val;
        }
        root.infoReady = true;
      }
    }
  }
}
