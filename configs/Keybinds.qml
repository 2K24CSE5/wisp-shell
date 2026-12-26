pragma Singleton
import Quickshell
import QtQuick
import qs.configs

Singleton {
  id: root

  readonly property var groups: [
    {
      title: "Shell",
      icon: "wisp",
      items: [
        {
          id: "launcher",
          icon: "search",
          title: "Launcher",
          subtitle: "Toggle application launcher",
          defaultKeys: "Mod+L",
          action: 'spawn-sh "qs -c wisp-shell ipc call launcher toggle";'
        },
        {
          id: "settings",
          icon: "settings",
          title: "Settings",
          subtitle: "Toggle settings window",
          defaultKeys: "Mod+S",
          action: 'spawn-sh "qs -c wisp-shell ipc call settings toggle";'
        },
        {
          id: "notification",
          icon: "notifications",
          title: "Notification",
          subtitle: "Toggle notification center",
          defaultKeys: "Mod+N",
          action: 'spawn-sh "qs -c wisp-shell ipc call notification toggle";'
        },
        {
          id: "quickSettings",
          icon: "tune",
          title: "Quick Settings",
          subtitle: "Toggle quick settings panel",
          defaultKeys: "Mod+Comma",
          action: 'spawn-sh "qs -c wisp-shell ipc call quickSettings toggle";'
        },
        {
          id: "battery",
          icon: "battery_full",
          title: "Battery",
          subtitle: "Toggle battery panel",
          defaultKeys: "Mod+B",
          action: 'spawn-sh "qs -c wisp-shell ipc call battery toggle";'
        },
        {
          id: "calendar",
          icon: "calendar_month",
          title: "Calendar",
          subtitle: "Toggle calendar panel",
          defaultKeys: "Mod+C",
          action: 'spawn-sh "qs -c wisp-shell ipc call calendar toggle";'
        }
      ]
    },
    {
      title: "Windows & Workspaces",
      icon: "space_dashboard",
      items: [
        {
          id: "terminal",
          icon: "terminal",
          title: "Terminal",
          subtitle: "Open Ghostty terminal",
          defaultKeys: "Mod+T",
          action: 'spawn-sh "ghostty";'
        },
        {
          id: "closeWindow",
          icon: "close",
          title: "Close Window",
          subtitle: "Close the focused window",
          defaultKeys: "Mod+Q",
          action: "close-window;"
        },
        {
          id: "overview",
          icon: "grid_view",
          title: "Overview",
          subtitle: "Toggle workspace overview",
          defaultKeys: "Mod+O",
          action: "toggle-overview;"
        },
        {
          id: "focusLeft",
          icon: "arrow_back",
          title: "Focus Left",
          subtitle: "Focus previous column",
          defaultKeys: "Mod+Left",
          action: "focus-column-left;"
        },
        {
          id: "focusRight",
          icon: "arrow_forward",
          title: "Focus Right",
          subtitle: "Focus next column",
          defaultKeys: "Mod+Right",
          action: "focus-column-right;"
        },
        {
          id: "workspaceUp",
          icon: "arrow_upward",
          title: "Workspace Up",
          subtitle: "Switch to previous workspace",
          defaultKeys: "Mod+Page_Up",
          action: "focus-workspace-up;"
        },
        {
          id: "workspaceDown",
          icon: "arrow_downward",
          title: "Workspace Down",
          subtitle: "Switch to next workspace",
          defaultKeys: "Mod+Page_Down",
          action: "focus-workspace-down;"
        },
        {
          id: "screenshot",
          icon: "screenshot_monitor",
          title: "Screenshot",
          subtitle: "Capture a screenshot",
          defaultKeys: "Print",
          action: "screenshot;"
        }
      ]
    }
  ]

  function findItem(id) {
    for (let g = 0; g < groups.length; g++) {
      const items = groups[g].items;
      for (let i = 0; i < items.length; i++) {
        if (items[i].id === id)
          return items[i];
      }
    }
    return null;
  }

  function isValidId(id) {
    return typeof id === "string" && findItem(id) !== null;
  }

  function keysFor(id) {
    const item = findItem(id);
    if (!item)
      return "";
    const overrides = (Config.keybinds && typeof Config.keybinds === "object") ? Config.keybinds : {};
    const value = overrides[id];
    return (typeof value === "string" && isValidCombo(value.trim())) ? value.trim() : item.defaultKeys;
  }

  function isModified(id) {
    const item = findItem(id);
    if (!item)
      return false;
    return keysFor(id) !== item.defaultKeys;
  }

  function hasAnyOverride() {
    const overrides = (Config.keybinds && typeof Config.keybinds === "object") ? Config.keybinds : {};
    return Object.keys(overrides).length > 0;
  }

  function findConflict(combo, excludeId) {
    if (typeof combo !== "string" || combo.trim().length === 0)
      return null;
    const target = combo.trim();
    for (let g = 0; g < groups.length; g++) {
      const items = groups[g].items;
      for (let i = 0; i < items.length; i++) {
        const item = items[i];
        if (item.id === excludeId)
          continue;
        if (keysFor(item.id) === target)
          return item;
      }
    }
    return null;
  }

  function displayKeys(combo) {
    const raw = String(combo || "");
    const replacements = {
      Page_Up: "PgUp",
      Page_Down: "PgDn",
      Comma: ",",
      Period: ".",
      Slash: "/",
      Backslash: "\\",
      Minus: "-",
      Equal: "=",
      BracketLeft: "[",
      BracketRight: "]",
      Semicolon: ";",
      Apostrophe: "'",
      Grave: "`",
      Space: "Space"
    };
    return raw.split("+").map(part => replacements[part] || part).join(" + ");
  }

  function keycapParts(combo) {
    return displayKeys(combo).split(" + ").filter(p => p.length > 0);
  }

  function keyName(key) {
    const map = {};
    map[Qt.Key_Return] = "Return";
    map[Qt.Key_Enter] = "Return";
    map[Qt.Key_Space] = "Space";
    map[Qt.Key_Tab] = "Tab";
    map[Qt.Key_Backspace] = "BackSpace";
    map[Qt.Key_Delete] = "Delete";
    map[Qt.Key_Home] = "Home";
    map[Qt.Key_End] = "End";
    map[Qt.Key_PageUp] = "Page_Up";
    map[Qt.Key_PageDown] = "Page_Down";
    map[Qt.Key_Left] = "Left";
    map[Qt.Key_Right] = "Right";
    map[Qt.Key_Up] = "Up";
    map[Qt.Key_Down] = "Down";
    map[Qt.Key_Print] = "Print";
    map[Qt.Key_Comma] = "Comma";
    map[Qt.Key_Period] = "Period";
    map[Qt.Key_Slash] = "Slash";
    map[Qt.Key_Backslash] = "Backslash";
    map[Qt.Key_Minus] = "Minus";
    map[Qt.Key_Equal] = "Equal";
    map[Qt.Key_BracketLeft] = "BracketLeft";
    map[Qt.Key_BracketRight] = "BracketRight";
    map[Qt.Key_Semicolon] = "Semicolon";
    map[Qt.Key_Apostrophe] = "Apostrophe";
    map[Qt.Key_QuoteLeft] = "Grave";

    if (key in map)
      return map[key];
    if (key >= Qt.Key_F1 && key <= Qt.Key_F12)
      return "F" + (key - Qt.Key_F1 + 1);
    if (key >= Qt.Key_A && key <= Qt.Key_Z)
      return String.fromCharCode(key);
    if (key >= Qt.Key_0 && key <= Qt.Key_9)
      return String.fromCharCode(key);
    return "";
  }

  function isStandaloneKey(name) {
    return name === "Print" || /^F([1-9]|1[0-2])$/.test(name);
  }

  function isValidCombo(combo) {
    if (typeof combo !== "string")
      return false;
    const parts = combo.trim().split("+").filter(p => p.length > 0);
    if (parts.length === 0)
      return false;
    const key = parts[parts.length - 1];
    if (parts.length === 1)
      return isStandaloneKey(key);
    const hasPrimaryMod = parts.indexOf("Mod") !== -1 || parts.indexOf("Ctrl") !== -1 || parts.indexOf("Alt") !== -1;
    return hasPrimaryMod && key.length > 0;
  }

  function eventToCombo(event) {
    if (!event)
      return "";
    const k = event.key;
    if (k === Qt.Key_Shift || k === Qt.Key_Control || k === Qt.Key_Alt || k === Qt.Key_Meta || k === Qt.Key_Super_L || k === Qt.Key_Super_R)
      return "";
    const name = keyName(k);
    if (name.length === 0)
      return "";

    const hasPrimaryMod = Boolean(event.modifiers & (Qt.MetaModifier | Qt.ControlModifier | Qt.AltModifier));
    if (!hasPrimaryMod && !isStandaloneKey(name))
      return "";

    const parts = [];
    if (event.modifiers & Qt.MetaModifier)
      parts.push("Mod");
    if (event.modifiers & Qt.ControlModifier)
      parts.push("Ctrl");
    if (event.modifiers & Qt.AltModifier)
      parts.push("Alt");
    if (event.modifiers & Qt.ShiftModifier)
      parts.push("Shift");
    parts.push(name);
    return parts.join("+");
  }

  function kdlLines() {
    const lines = [];
    for (let g = 0; g < groups.length; g++) {
      const items = groups[g].items;
      for (let i = 0; i < items.length; i++) {
        const item = items[i];
        lines.push("  " + keysFor(item.id) + " { " + item.action + " }");
      }
    }
    return lines.join("\n");
  }
}
