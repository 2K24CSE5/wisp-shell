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
          id: "clipboard",
          icon: "content_paste",
          title: "Clipboard",
          subtitle: "Toggle clipboard history",
          defaultKeys: "Mod+P",
          action: 'spawn-sh "qs -c wisp-shell ipc call clipboard toggle";'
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
        },
        {
          id: "media",
          icon: "music_note",
          title: "Media",
          subtitle: "Toggle media panel",
          defaultKeys: "Mod+M",
          action: 'spawn-sh "qs -c wisp-shell ipc call media toggle";'
        },
        {
          id: "privacy",
          icon: "shield",
          title: "Privacy",
          subtitle: "Toggle privacy panel",
          defaultKeys: "Mod+Period",
          action: 'spawn-sh "qs -c wisp-shell ipc call privacy toggle";'
        },
        {
          id: "screenshot",
          icon: "screenshot_monitor",
          title: "Screenshot",
          subtitle: "Toggle screenshot panel",
          defaultKeys: "Print",
          action: 'spawn-sh "qs -c wisp-shell ipc call screenshot toggle";'
        },
        {
          id: "lockscreen",
          icon: "lock",
          title: "Lock Screen",
          subtitle: "Lock the session",
          defaultKeys: "Mod+Escape",
          action: 'spawn-sh "qs -c wisp-shell ipc call lockscreen lock";'
        }
      ]
    },
    {
      title: "Windows",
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
          id: "focusUp",
          icon: "arrow_upward",
          title: "Focus Up",
          subtitle: "Focus window above",
          defaultKeys: "Mod+Up",
          action: "focus-window-up;"
        },
        {
          id: "focusDown",
          icon: "arrow_downward",
          title: "Focus Down",
          subtitle: "Focus window below",
          defaultKeys: "Mod+Down",
          action: "focus-window-down;"
        },
        {
          id: "moveLeft",
          icon: "keyboard_double_arrow_left",
          title: "Move Column Left",
          subtitle: "Move focused column left",
          defaultKeys: "Mod+Shift+Left",
          action: "move-column-left;"
        },
        {
          id: "moveRight",
          icon: "keyboard_double_arrow_right",
          title: "Move Column Right",
          subtitle: "Move focused column right",
          defaultKeys: "Mod+Shift+Right",
          action: "move-column-right;"
        },
        {
          id: "maximizeColumn",
          icon: "open_in_full",
          title: "Maximize Column",
          subtitle: "Toggle maximized column width",
          defaultKeys: "Mod+F",
          action: "maximize-column;"
        },
        {
          id: "fullscreenWindow",
          icon: "fullscreen",
          title: "Fullscreen",
          subtitle: "Toggle window fullscreen",
          defaultKeys: "Mod+Shift+F",
          action: "fullscreen-window;"
        },
        {
          id: "toggleFloating",
          icon: "picture_in_picture_alt",
          title: "Toggle Floating",
          subtitle: "Switch window floating state",
          defaultKeys: "Mod+V",
          action: "toggle-window-floating;"
        },
        {
          id: "centerColumn",
          icon: "center_focus_strong",
          title: "Center Column",
          subtitle: "Center focused column on screen",
          defaultKeys: "Mod+R",
          action: "center-column;"
        }
      ]
    },
    {
      title: "Workspaces",
      icon: "grid_view",
      items: [
        {
          id: "overview",
          icon: "grid_view",
          title: "Overview",
          subtitle: "Toggle workspace overview",
          defaultKeys: "Mod+O",
          action: "toggle-overview;"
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
          id: "moveWorkspaceUp",
          icon: "north",
          title: "Move to Workspace Up",
          subtitle: "Move column to previous workspace",
          defaultKeys: "Mod+Shift+Page_Up",
          action: "move-column-to-workspace-up;"
        },
        {
          id: "moveWorkspaceDown",
          icon: "south",
          title: "Move to Workspace Down",
          subtitle: "Move column to next workspace",
          defaultKeys: "Mod+Shift+Page_Down",
          action: "move-column-to-workspace-down;"
        },
        {
          id: "moveNewWorkspaceAbove",
          icon: "vertical_align_top",
          title: "Move to New Workspace Above",
          subtitle: "Move column to a new workspace above",
          defaultKeys: "Mod+Ctrl+Page_Up",
          action: "move-column-to-new-workspace-above;"
        },
        {
          id: "moveNewWorkspaceBelow",
          icon: "vertical_align_bottom",
          title: "Move to New Workspace Below",
          subtitle: "Move column to a new workspace below",
          defaultKeys: "Mod+Ctrl+Page_Down",
          action: "move-column-to-new-workspace-below;"
        },
        {
          id: "workspace1",
          icon: "filter_1",
          title: "Workspace 1",
          subtitle: "Switch to workspace 1",
          defaultKeys: "Mod+1",
          action: "focus-workspace 1;"
        },
        {
          id: "workspace2",
          icon: "filter_2",
          title: "Workspace 2",
          subtitle: "Switch to workspace 2",
          defaultKeys: "Mod+2",
          action: "focus-workspace 2;"
        },
        {
          id: "workspace3",
          icon: "filter_3",
          title: "Workspace 3",
          subtitle: "Switch to workspace 3",
          defaultKeys: "Mod+3",
          action: "focus-workspace 3;"
        },
        {
          id: "workspace4",
          icon: "filter_4",
          title: "Workspace 4",
          subtitle: "Switch to workspace 4",
          defaultKeys: "Mod+4",
          action: "focus-workspace 4;"
        },
        {
          id: "workspace5",
          icon: "filter_5",
          title: "Workspace 5",
          subtitle: "Switch to workspace 5",
          defaultKeys: "Mod+5",
          action: "focus-workspace 5;"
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

  function defaultTrigger(combo) {
    return isModifierOnly(combo) ? "release" : "press";
  }

  function parseEntry(raw) {
    const s = String(raw || "").trim();
    if (s.startsWith("release:")) {
      const c = s.slice(8).trim();
      return { combo: c, trigger: "release" };
    }
    if (s.startsWith("press:")) {
      const c = s.slice(6).trim();
      return { combo: c, trigger: "press" };
    }
    return { combo: s, trigger: defaultTrigger(s) };
  }

  function formatEntry(combo, trigger) {
    const c = String(combo || "").trim();
    const t = (trigger === "release" || trigger === "press") ? trigger : defaultTrigger(c);
    return t === defaultTrigger(c) ? c : (t + ":" + c);
  }

  function rawFor(id) {
    const item = findItem(id);
    if (!item)
      return "";
    const overrides = (Config.keybinds && typeof Config.keybinds === "object") ? Config.keybinds : {};
    const value = overrides[id];
    if (typeof value === "string") {
      const parsed = parseEntry(value);
      if (isValidCombo(parsed.combo))
        return formatEntry(parsed.combo, parsed.trigger);
    }
    return item.defaultKeys;
  }

  function keysFor(id) {
    return parseEntry(rawFor(id)).combo;
  }

  function triggerFor(id) {
    return parseEntry(rawFor(id)).trigger;
  }

  function isModified(id) {
    const item = findItem(id);
    if (!item)
      return false;
    return rawFor(id) !== item.defaultKeys;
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

  function isModifierName(name) {
    return name === "Mod" || name === "Ctrl" || name === "Alt" || name === "Shift";
  }

  function isModifierOnly(combo) {
    if (typeof combo !== "string")
      return false;
    const parts = combo.trim().split("+").filter(p => p.length > 0);
    if (parts.length === 0)
      return false;
    for (let i = 0; i < parts.length; i++) {
      if (!isModifierName(parts[i]))
        return false;
    }
    return true;
  }

  function isStandaloneKey(name) {
    return isModifierName(name) || name === "Print" || /^F([1-9]|1[0-2])$/.test(name);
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

  function kdlLines() {
    const lines = [];
    for (let g = 0; g < groups.length; g++) {
      const items = groups[g].items;
      for (let i = 0; i < items.length; i++) {
        const item = items[i];
        const combo = keysFor(item.id);
        const trigger = triggerFor(item.id);
        if (trigger === "release") {
          lines.push("  " + combo + " {\n    release {\n      " + item.action + "\n    }\n  }");
        } else {
          lines.push("  " + combo + " { " + item.action + " }");
        }
      }
    }
    return lines.join("\n");
  }
}
