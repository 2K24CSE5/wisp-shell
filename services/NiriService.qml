pragma ComponentBehavior: Bound
pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  readonly property string socketPath: Quickshell.env("NIRI_SOCKET")
  readonly property bool available: socketPath.length > 0

  property bool overviewOpen: false
  property var workspaces: []
  property var windows: []
  property int activeWorkspaceIndex: -1
  property int focusedWorkspaceId: -1
  property string focusedOutput: ""

  function isFocusedScreen(screenObj): bool {
    if (!screenObj)
      return false;
    if (root.focusedOutput.length > 0 && screenObj.name)
      return screenObj.name === root.focusedOutput;
    return Quickshell.screens.length > 0 && screenObj === Quickshell.screens[0];
  }

  readonly property var workspaceWindows: {
    const list = Array.isArray(windows) ? windows : [];
    if (focusedWorkspaceId < 0)
      return list.slice();
    return list.filter(w => w && w.workspace_id === focusedWorkspaceId);
  }

  readonly property int windowCount: workspaceWindows.length
  readonly property bool hasWindows: windowCount > 0

  readonly property var activeWindow: {
    for (const win of workspaceWindows) {
      if (win && win.is_focused)
        return win;
    }
    return windowCount > 0 ? workspaceWindows[0] : null;
  }

  readonly property string activeTitle: {
    if (!activeWindow)
      return "";
    const title = (activeWindow.title || "").trim();
    const appId = (activeWindow.app_id || "").trim();
    return title.length > 0 ? title : appId;
  }

  function handleWorkspaces(list) {
    if (!Array.isArray(list))
      return;

    const sorted = list.slice().sort((a, b) => {
      if (a.output !== b.output)
        return String(a.output || "").localeCompare(String(b.output || ""));
      return (a.idx || 0) - (b.idx || 0);
    });

    workspaces = sorted;
    const focused = sorted.find(ws => ws && ws.is_focused);
    activeWorkspaceIndex = focused ? focused.idx : (sorted.length > 0 ? sorted[0].idx : -1);
    focusedWorkspaceId = (focused && typeof focused.id === "number") ? focused.id : (sorted.length > 0 && typeof sorted[0].id === "number" ? sorted[0].id : -1);
    focusedOutput = (focused && focused.output) ? String(focused.output) : (sorted.length > 0 && sorted[0].output ? String(sorted[0].output) : "");
  }

  function setFocusedWindow(windowId) {
    windows = (windows || []).map(win => {
      if (!win)
        return win;
      return Object.assign({}, win, {
        is_focused: win.id === windowId
      });
    });
  }

  function findInsertIndex(list, wsId) {
    const focusedIndex = list.findIndex(w => w && w.is_focused && (typeof wsId !== "number" || w.workspace_id === wsId));
    if (focusedIndex >= 0)
      return focusedIndex + 1;

    if (typeof wsId === "number") {
      for (let i = list.length - 1; i >= 0; i--) {
        if (list[i] && list[i].workspace_id === wsId) {
          return i + 1;
        }
      }
    }
    return list.length;
  }

  function upsertWindow(newWin) {
    if (!newWin || typeof newWin.id !== "number")
      return;

    const next = (windows || []).slice();
    const existingIndex = next.findIndex(w => w && w.id === newWin.id);

    if (existingIndex >= 0) {
      next[existingIndex] = newWin;
    } else {
      next.splice(findInsertIndex(next, newWin.workspace_id), 0, newWin);
    }

    windows = next;

    if (newWin.is_focused) {
      setFocusedWindow(newWin.id);
      if (typeof newWin.workspace_id === "number") {
        focusedWorkspaceId = newWin.workspace_id;
      }
    }
  }

  function parseJsonArray(raw) {
    const trimmed = raw.trim();
    if (!trimmed.startsWith("["))
      return null;
    try {
      return JSON.parse(trimmed);
    } catch (e) {
      return null;
    }
  }

  function handleEventLine(line) {
    const trimmed = line.trim();
    if (trimmed.length === 0)
      return;

    try {
      const event = JSON.parse(trimmed);
      if (!event)
        return;

      if (typeof event.OverviewOpenedOrClosed === "object" && event.OverviewOpenedOrClosed !== null) {
        overviewOpen = Boolean(event.OverviewOpenedOrClosed.is_open);
      } else if (typeof event.WorkspacesChanged === "object" && event.WorkspacesChanged !== null) {
        handleWorkspaces(event.WorkspacesChanged.workspaces);
      } else if (typeof event.WorkspaceActivated === "object" && event.WorkspaceActivated !== null) {
        const activatedId = event.WorkspaceActivated.id;
        const activatedFocused = Boolean(event.WorkspaceActivated.focused);
        if (activatedFocused && typeof activatedId === "number") {
          focusedWorkspaceId = activatedId;
        }
        const updated = workspaces.map(ws => {
          const isMatch = ws.id === activatedId;
          return Object.assign({}, ws, {
            is_active: isMatch ? true : (activatedFocused ? false : ws.is_active),
            is_focused: isMatch ? activatedFocused : (activatedFocused ? false : ws.is_focused)
          });
        });
        handleWorkspaces(updated);
      } else if (event.WindowsChanged && Array.isArray(event.WindowsChanged.windows)) {
        windows = event.WindowsChanged.windows;
      } else if (event.WindowFocusChanged) {
        setFocusedWindow(event.WindowFocusChanged.id);
      } else if (event.WindowOpenedOrChanged && event.WindowOpenedOrChanged.window) {
        upsertWindow(event.WindowOpenedOrChanged.window);
      } else if (event.WindowClosed && typeof event.WindowClosed.id === "number") {
        const closedId = event.WindowClosed.id;
        windows = (windows || []).filter(w => w && w.id !== closedId);
      }
    } catch (e) {
      console.warn("NiriService: failed to parse event:", e);
    }
  }

  function refreshAll() {
    if (!available)
      return;
    if (!windowsQuery.running)
      windowsQuery.running = true;
    if (!workspacesQuery.running)
      workspacesQuery.running = true;
  }

  function runAction(proc, args) {
    if (!available)
      return;
    proc.command = ["niri", "msg", "action"].concat(args);
    proc.running = false;
    proc.running = true;
  }

  function closeOverview() {
    if (!overviewOpen)
      return;
    runAction(overviewProc, ["close-overview"]);
  }

  function focusWorkspace(idx) {
    if (idx < 0)
      return;
    runAction(focusProc, ["focus-workspace", String(idx)]);
  }

  function focusWindow(windowId) {
    if (typeof windowId !== "number" || windowId < 0)
      return;
    runAction(focusWindowProc, ["focus-window", "--id", String(windowId)]);
  }

  function closeWindow(windowId) {
    if (typeof windowId !== "number" || windowId < 0)
      return;
    runAction(closeWindowProc, ["close-window", "--id", String(windowId)]);
  }

  Component.onCompleted: refreshAll()

  Process {
    id: workspacesQuery
    command: ["niri", "msg", "--json", "workspaces"]
    stdout: SplitParser {
      splitMarker: ""
      onRead: data => {
        const list = root.parseJsonArray(data);
        if (Array.isArray(list))
          root.handleWorkspaces(list);
      }
    }
  }

  Process {
    id: windowsQuery
    command: ["niri", "msg", "--json", "windows"]
    stdout: SplitParser {
      splitMarker: ""
      onRead: data => {
        const list = root.parseJsonArray(data);
        if (Array.isArray(list))
          root.windows = list;
      }
    }
  }

  Process {
    id: overviewProc
    running: false
  }

  Process {
    id: focusProc
    running: false
  }

  Process {
    id: focusWindowProc
    running: false
  }

  Process {
    id: closeWindowProc
    running: false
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
        root.refreshAll();
        eventStreamProc.running = true;
      }
    }
  }
}
