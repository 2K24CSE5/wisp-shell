pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.configs

Singleton {
  id: root

  property bool loading: false
  property bool ready: false
  property string errorText: ""

  property string browser: ""
  property string fileManager: ""
  property string editor: ""
  readonly property string terminal: Config.defaultTerminal

  property var browserOptions: []
  property var fileManagerOptions: []
  property var editorOptions: []
  property var terminalOptions: []

  readonly property string scanScript: [
    "import configparser, json, os, subprocess",
    "def xdg_get(cmd):",
    "  try:",
    "    return subprocess.check_output(cmd, stderr=subprocess.DEVNULL, text=True).strip()",
    "  except Exception:",
    "    return ''",
    "data_home = os.environ.get('XDG_DATA_HOME') or os.path.expanduser('~/.local/share')",
    "dirs = [",
    "  os.path.join(data_home, 'applications'),",
    "  os.path.expanduser('~/.local/share/flatpak/exports/share/applications'),",
    "  '/var/lib/flatpak/exports/share/applications',",
    "  '/usr/local/share/applications',",
    "  '/usr/share/applications',",
    "]",
    "seen = set()",
    "cats = {'browser': {}, 'fileManager': {}, 'editor': {}, 'terminal': {}}",
    "for d in dirs:",
    "  if not os.path.isdir(d):",
    "    continue",
    "  for root_dir, _, files in os.walk(d):",
    "    for fn in files:",
    "      if not fn.endswith('.desktop'):",
    "        continue",
    "      full = os.path.join(root_dir, fn)",
    "      rel = os.path.relpath(full, d).replace(os.sep, '-')",
    "      if rel in seen:",
    "        continue",
    "      seen.add(rel)",
    "      cp = configparser.ConfigParser(interpolation=None, strict=False)",
    "      try:",
    "        cp.read(full, encoding='utf-8')",
    "      except Exception:",
    "        continue",
    "      if 'Desktop Entry' not in cp:",
    "        continue",
    "      e = cp['Desktop Entry']",
    "      if e.get('Type', '') != 'Application':",
    "        continue",
    "      if e.get('Hidden', '').lower() == 'true' or e.get('NoDisplay', '').lower() == 'true':",
    "        continue",
    "      name = e.get('Name', '').strip()",
    "      if not name:",
    "        continue",
    "      c = set(x.strip() for x in e.get('Categories', '').split(';') if x.strip())",
    "      m = set(x.strip() for x in e.get('MimeType', '').split(';') if x.strip())",
    "      if 'WebBrowser' in c or 'x-scheme-handler/http' in m or 'x-scheme-handler/https' in m:",
    "        cats['browser'][rel] = name",
    "      if 'FileManager' in c or 'inode/directory' in m:",
    "        cats['fileManager'][rel] = name",
    "      if 'TextEditor' in c or ('text/plain' in m and ('Utility' in c or 'Development' in c or 'TextEditor' in c)):",
    "        cats['editor'][rel] = name",
    "      if 'TerminalEmulator' in c:",
    "        cats['terminal'][rel] = name",
    "def to_opts(mp):",
    "  return sorted([{'value': k, 'label': v} for k, v in mp.items()], key=lambda x: x['label'].lower())",
    "out = {",
    "  'browser': xdg_get(['xdg-settings', 'get', 'default-web-browser']),",
    "  'fileManager': xdg_get(['xdg-mime', 'query', 'default', 'inode/directory']),",
    "  'editor': xdg_get(['xdg-mime', 'query', 'default', 'text/plain']),",
    "  'browserOptions': to_opts(cats['browser']),",
    "  'fileManagerOptions': to_opts(cats['fileManager']),",
    "  'editorOptions': to_opts(cats['editor']),",
    "  'terminalOptions': to_opts(cats['terminal']),",
    "}",
    "print(json.dumps(out))"
  ].join("\n")

  function refresh(): void {
    if (scanProc.running)
      return;
    loading = true;
    errorText = "";
    scanProc.running = true;
  }

  function applyScanResult(raw: string): void {
    loading = false;
    try {
      const data = JSON.parse(String(raw || "").trim());
      browserOptions = Array.isArray(data.browserOptions) ? data.browserOptions : [];
      fileManagerOptions = Array.isArray(data.fileManagerOptions) ? data.fileManagerOptions : [];
      editorOptions = Array.isArray(data.editorOptions) ? data.editorOptions : [];
      terminalOptions = Array.isArray(data.terminalOptions) ? data.terminalOptions : [];
      browser = String(data.browser || "");
      fileManager = String(data.fileManager || "");
      editor = String(data.editor || "");
      ready = true;
    } catch (e) {
      errorText = "Failed to detect installed applications";
      console.warn("DefaultAppsService:", e);
    }
  }

  function setBrowser(desktopId: string): void {
    const id = String(desktopId || "").trim();
    if (!id || id === browser || applyProc.running)
      return;
    errorText = "";
    applyProc.pendingKind = "browser";
    applyProc.pendingValue = id;
    applyProc.command = ["xdg-settings", "set", "default-web-browser", id];
    applyProc.running = true;
  }

  function setFileManager(desktopId: string): void {
    const id = String(desktopId || "").trim();
    if (!id || id === fileManager || applyProc.running)
      return;
    errorText = "";
    applyProc.pendingKind = "fileManager";
    applyProc.pendingValue = id;
    applyProc.command = ["xdg-mime", "default", id, "inode/directory"];
    applyProc.running = true;
  }

  function setEditor(desktopId: string): void {
    const id = String(desktopId || "").trim();
    if (!id || id === editor || applyProc.running)
      return;
    errorText = "";
    applyProc.pendingKind = "editor";
    applyProc.pendingValue = id;
    applyProc.command = ["xdg-mime", "default", id, "text/plain"];
    applyProc.running = true;
  }

  function setTerminal(desktopId: string): void {
    const id = String(desktopId || "").trim();
    if (!id || id === Config.defaultTerminal)
      return;
    Config.set("defaultTerminal", id);
  }

  Process {
    id: scanProc
    command: ["python3", "-c", root.scanScript]
    stdout: StdioCollector {
      onStreamFinished: root.applyScanResult(text)
    }
    onExited: exitCode => {
      if (exitCode !== 0) {
        root.loading = false;
        if (!root.errorText)
          root.errorText = "Failed to scan applications";
      }
    }
  }

  Process {
    id: applyProc
    property string pendingKind: ""
    property string pendingValue: ""
    property string errBuf: ""
    stderr: StdioCollector {
      onStreamFinished: applyProc.errBuf = String(text || "").trim()
    }
    onExited: exitCode => {
      if (exitCode === 0) {
        if (applyProc.pendingKind === "browser")
          root.browser = applyProc.pendingValue;
        else if (applyProc.pendingKind === "fileManager")
          root.fileManager = applyProc.pendingValue;
        else if (applyProc.pendingKind === "editor")
          root.editor = applyProc.pendingValue;
      } else {
        root.errorText = applyProc.errBuf || "Failed to update default application";
      }
      applyProc.pendingKind = "";
      applyProc.pendingValue = "";
      applyProc.errBuf = "";
    }
  }
}
