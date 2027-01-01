pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.configs

Singleton {
  id: root

  readonly property var apps: {
    const raw = Array.isArray(Config.startupApps) ? Config.startupApps : [];
    const list = [];
    for (let i = 0; i < raw.length; i++) {
      const entry = raw[i];
      if (!entry || typeof entry !== "object")
        continue;
      const command = String(entry.command || "").trim();
      if (!command)
        continue;
      const id = String(entry.id || ("app_" + i));
      const name = String(entry.name || "").trim();
      list.push({
        id: id,
        name: name,
        command: command,
        enabled: entry.enabled !== false
      });
    }
    return list;
  }

  readonly property var allEntries: {
    const combined = [];
    for (let i = 0; i < xdgApps.length; i++) {
      const x = xdgApps[i];
      combined.push({
        id: "xdg:" + x.id,
        source: "xdg",
        title: x.name,
        subtitle: x.command || "~/.config/autostart",
        icon: x.icon || "",
        path: x.path,
        enabled: Boolean(x.enabled)
      });
    }
    for (let i = 0; i < apps.length; i++) {
      const a = apps[i];
      combined.push({
        id: "niri:" + a.id,
        source: "niri",
        rawId: a.id,
        rawName: a.name,
        rawCommand: a.command,
        title: a.name.length > 0 ? a.name : a.command,
        subtitle: a.name.length > 0 ? a.command : "Custom command",
        enabled: Boolean(a.enabled)
      });
    }
    return combined;
  }

  property var xdgApps: []
  property var availableApps: []
  property string appSearchQuery: ""
  property bool loadingXdg: false
  property string errorText: ""

  readonly property var filteredAvailableApps: {
    const q = String(appSearchQuery || "").trim().toLowerCase();
    const existing = {};
    for (let i = 0; i < xdgApps.length; i++)
      existing[xdgApps[i].id] = true;
    const out = [];
    for (let i = 0; i < availableApps.length; i++) {
      const app = availableApps[i];
      if (existing[app.id])
        continue;
      if (q.length > 0 && app.name.toLowerCase().indexOf(q) === -1 && app.exec.toLowerCase().indexOf(q) === -1)
        continue;
      out.push(app);
      if (out.length >= 20)
        break;
    }
    return out;
  }

  readonly property string scanXdgScript: [
    "import configparser, json, os",
    "cfg = os.environ.get('XDG_CONFIG_HOME') or os.path.expanduser('~/.config')",
    "d = os.path.join(cfg, 'autostart')",
    "items = []",
    "if os.path.isdir(d):",
    "  for fn in sorted(os.listdir(d)):",
    "    if not fn.endswith('.desktop'):",
    "      continue",
    "    full = os.path.join(d, fn)",
    "    if not os.path.isfile(full):",
    "      continue",
    "    cp = configparser.ConfigParser(interpolation=None, strict=False)",
    "    try:",
    "      cp.read(full, encoding='utf-8')",
    "    except Exception:",
    "      continue",
    "    if 'Desktop Entry' not in cp:",
    "      continue",
    "    e = cp['Desktop Entry']",
    "    name = e.get('Name', '').strip() or fn[:-8]",
    "    cmd = e.get('Exec', '').strip()",
    "    icon = e.get('Icon', '').strip()",
    "    hidden = e.get('Hidden', '').strip().lower() == 'true'",
    "    gnome_enabled = e.get('X-GNOME-Autostart-enabled', '').strip().lower()",
    "    enabled = (not hidden) and (gnome_enabled != 'false')",
    "    items.append({'id': fn, 'name': name, 'command': cmd, 'icon': icon, 'path': full, 'enabled': enabled})",
    "data_home = os.environ.get('XDG_DATA_HOME') or os.path.expanduser('~/.local/share')",
    "app_dirs = [",
    "  os.path.join(data_home, 'applications'),",
    "  os.path.expanduser('~/.local/share/flatpak/exports/share/applications'),",
    "  '/var/lib/flatpak/exports/share/applications',",
    "  '/usr/local/share/applications',",
    "  '/usr/share/applications',",
    "]",
    "seen = set()",
    "avail = []",
    "for ad in app_dirs:",
    "  if not os.path.isdir(ad):",
    "    continue",
    "  for fn in sorted(os.listdir(ad)):",
    "    if not fn.endswith('.desktop') or fn in seen:",
    "      continue",
    "    full = os.path.join(ad, fn)",
    "    if not os.path.isfile(full):",
    "      continue",
    "    cp = configparser.ConfigParser(interpolation=None, strict=False)",
    "    try:",
    "      cp.read(full, encoding='utf-8')",
    "    except Exception:",
    "      continue",
    "    if 'Desktop Entry' not in cp:",
    "      continue",
    "    e = cp['Desktop Entry']",
    "    if e.get('Type', '') != 'Application':",
    "      continue",
    "    if e.get('Hidden', '').lower() == 'true' or e.get('NoDisplay', '').lower() == 'true':",
    "      continue",
    "    name = e.get('Name', '').strip()",
    "    cmd = e.get('Exec', '').strip()",
    "    icon = e.get('Icon', '').strip()",
    "    if not name or not cmd:",
    "      continue",
    "    seen.add(fn)",
    "    avail.append({'id': fn, 'name': name, 'exec': cmd, 'icon': icon, 'path': full})",
    "icon_by_id = {a['id']: a['icon'] for a in avail if a.get('icon')}",
    "for item in items:",
    "  if not item['icon']:",
    "    item['icon'] = icon_by_id.get(item['id'], '')",
    "avail.sort(key=lambda x: x['name'].lower())",
    "print(json.dumps({'autostart': items, 'available': avail}))"
  ].join("\n")

  readonly property string addXdgScript: [
    "import os, shutil, sys",
    "src = sys.argv[1]",
    "cfg = os.environ.get('XDG_CONFIG_HOME') or os.path.expanduser('~/.config')",
    "d = os.path.join(cfg, 'autostart')",
    "os.makedirs(d, exist_ok=True)",
    "dst = os.path.join(d, os.path.basename(src))",
    "shutil.copyfile(src, dst)"
  ].join("\n")

  readonly property string toggleXdgScript: [
    "import sys",
    "path, want = sys.argv[1], sys.argv[2] == 'true'",
    "with open(path, 'r', encoding='utf-8') as f:",
    "  lines = f.read().splitlines()",
    "out = []",
    "saw_hidden = False",
    "saw_gnome = False",
    "in_entry = False",
    "for line in lines:",
    "  s = line.strip()",
    "  if s.startswith('[') and s.endswith(']'):",
    "    if in_entry:",
    "      if not saw_hidden:",
    "        out.append('Hidden=' + ('false' if want else 'true'))",
    "        saw_hidden = True",
    "      if not saw_gnome:",
    "        out.append('X-GNOME-Autostart-enabled=' + ('true' if want else 'false'))",
    "        saw_gnome = True",
    "    in_entry = (s == '[Desktop Entry]')",
    "    out.append(line)",
    "    continue",
    "  if in_entry and s.startswith('Hidden='):",
    "    out.append('Hidden=' + ('false' if want else 'true'))",
    "    saw_hidden = True",
    "    continue",
    "  if in_entry and s.startswith('X-GNOME-Autostart-enabled='):",
    "    out.append('X-GNOME-Autostart-enabled=' + ('true' if want else 'false'))",
    "    saw_gnome = True",
    "    continue",
    "  out.append(line)",
    "if in_entry:",
    "  if not saw_hidden:",
    "    out.append('Hidden=' + ('false' if want else 'true'))",
    "  if not saw_gnome:",
    "    out.append('X-GNOME-Autostart-enabled=' + ('true' if want else 'false'))",
    "with open(path, 'w', encoding='utf-8') as f:",
    "  f.write('\\n'.join(out) + '\\n')"
  ].join("\n")

  function refreshXdg(): void {
    if (scanXdgProc.running)
      return;
    loadingXdg = true;
    scanXdgProc.running = true;
  }

  function addApp(rawCommand: string, rawName: string): bool {
    const command = String(rawCommand || "").trim();
    const name = String(rawName || "").trim();
    if (!command) {
      errorText = "Enter a command to run at startup";
      return false;
    }
    for (let i = 0; i < apps.length; i++) {
      if (apps[i].command === command) {
        errorText = "Command already in startup apps";
        return false;
      }
    }
    errorText = "";
    const next = apps.slice();
    next.push({
      id: "startup_" + Date.now() + "_" + Math.floor(Math.random() * 10000),
      name: name,
      command: command,
      enabled: true
    });
    Config.set("startupApps", next);
    return true;
  }

  function updateApp(id: string, rawCommand: string, rawName: string): bool {
    const command = String(rawCommand || "").trim();
    const name = String(rawName || "").trim();
    if (!id || !command) {
      errorText = "Enter a command to run at startup";
      return false;
    }
    for (let i = 0; i < apps.length; i++) {
      if (apps[i].id !== id && apps[i].command === command) {
        errorText = "Command already in startup apps";
        return false;
      }
    }
    errorText = "";
    const next = apps.map(item => item.id === id ? {
      id: item.id,
      name: name,
      command: command,
      enabled: item.enabled
    } : item);
    Config.set("startupApps", next);
    return true;
  }

  function setEnabled(id: string, enabled: bool): void {
    const next = apps.map(item => item.id === id ? {
      id: item.id,
      name: item.name,
      command: item.command,
      enabled: enabled
    } : item);
    Config.set("startupApps", next);
  }

  function removeApp(id: string): void {
    const next = apps.filter(item => item.id !== id);
    Config.set("startupApps", next);
  }

  function addXdgApp(srcPath: string): void {
    if (!srcPath || xdgActionProc.running)
      return;
    appSearchQuery = "";
    xdgActionProc.command = ["python3", "-c", root.addXdgScript, srcPath];
    xdgActionProc.running = true;
  }

  function setXdgEnabled(filePath: string, enabled: bool): void {
    if (!filePath || xdgActionProc.running)
      return;
    xdgActionProc.command = ["python3", "-c", root.toggleXdgScript, filePath, enabled ? "true" : "false"];
    xdgActionProc.running = true;
  }

  function setEntryEnabled(entry: var, enabled: bool): void {
    if (!entry)
      return;
    if (entry.source === "xdg")
      setXdgEnabled(String(entry.path || ""), enabled);
    else
      setEnabled(String(entry.rawId || ""), enabled);
  }

  function removeEntry(entry: var): void {
    if (!entry)
      return;
    if (entry.source === "xdg")
      removeXdgApp(String(entry.path || ""));
    else
      removeApp(String(entry.rawId || ""));
  }

  function removeXdgApp(filePath: string): void {
    if (!filePath || xdgActionProc.running)
      return;
    xdgActionProc.command = ["rm", "-f", filePath];
    xdgActionProc.running = true;
  }

  function resolveIcon(iconName: string): string {
    const clean = String(iconName || "").trim();
    if (!clean)
      return "";
    if (clean.indexOf("file://") === 0 || clean.indexOf("image://") === 0)
      return clean;
    if (clean.indexOf("/") === 0)
      return Directory.toFileUrl(clean);
    return Quickshell.iconPath(clean, true) || "";
  }

  function escapeKdl(value: string): string {
    return String(value || "").replace(/\\/g, "\\\\").replace(/"/g, '\\"');
  }

  function kdlLines(): string {
    const lines = [];
    for (let i = 0; i < apps.length; i++) {
      if (!apps[i].enabled)
        continue;
      lines.push('spawn-sh-at-startup "' + escapeKdl(apps[i].command) + '"');
    }
    return lines.join("\n");
  }

  Process {
    id: scanXdgProc
    command: ["python3", "-c", root.scanXdgScript]
    stdout: StdioCollector {
      onStreamFinished: {
        root.loadingXdg = false;
        try {
          const parsed = JSON.parse(String(text || "{}").trim());
          root.xdgApps = Array.isArray(parsed.autostart) ? parsed.autostart : [];
          root.availableApps = Array.isArray(parsed.available) ? parsed.available : [];
        } catch (e) {
          console.warn("StartupAppsService XDG parse error:", e);
          root.xdgApps = [];
          root.availableApps = [];
        }
      }
    }
    onExited: exitCode => {
      if (exitCode !== 0)
        root.loadingXdg = false;
    }
  }

  Process {
    id: xdgActionProc
    onExited: root.refreshXdg()
  }
}
