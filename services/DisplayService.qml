pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.configs

Singleton {
  id: root

  property var outputs: []
  property bool loading: false
  property bool pendingConfirmation: false
  property var previousOverridesSnapshot: null
  property int confirmationSecondsLeft: 0
  readonly property int confirmationDurationSeconds: 15

  readonly property var transformOptions: [
    { value: "normal", label: "0°" },
    { value: "90", label: "90°" },
    { value: "180", label: "180°" },
    { value: "270", label: "270°" }
  ]

  readonly property var vrrOptions: [
    { value: "off", label: "Off" },
    { value: "on-demand", label: "On Demand" },
    { value: "on", label: "On" }
  ]

  readonly property var positionOptions: [
    { value: "left", label: "Left" },
    { value: "right", label: "Right" },
    { value: "above", label: "Above" },
    { value: "below", label: "Below" }
  ]

  function normalizeTransform(raw: string): string {
    const val = String(raw || "").trim().toLowerCase();
    if (val === "90" || val === "180" || val === "270")
      return val;
    if (val === "flipped" || val === "flipped-90" || val === "flipped-180" || val === "flipped-270")
      return val;
    return "normal";
  }

  function formatMode(mode): string {
    if (!mode || !mode.width || !mode.height)
      return "";
    const hz = mode.refresh_rate ? (Math.round(mode.refresh_rate / 100) / 10) : 0;
    return hz > 0 ? (mode.width + "x" + mode.height + "@" + hz.toFixed(hz % 1 === 0 ? 0 : 1)) : (mode.width + "x" + mode.height);
  }

  function displayTitle(output): string {
    if (!output)
      return "Display";
    const name = String(output.name || "");
    if (/^(eDP|LVDS)-/i.test(name))
      return "Built-in Display";
    const makeModel = (String(output.make || "") + " " + String(output.model || "")).trim();
    return makeModel.length > 0 ? makeModel : name;
  }

  function displayModeLabel(mode): string {
    if (!mode || !mode.width || !mode.height)
      return "Unknown";
    const hz = mode.refresh_rate ? Math.round(mode.refresh_rate / 1000) : 0;
    return hz > 0 ? (mode.width + "×" + mode.height + " · " + hz + " Hz") : (mode.width + "×" + mode.height);
  }

  function overrideFor(name: string): var {
    const all = (Config.displayOverrides && typeof Config.displayOverrides === "object") ? Config.displayOverrides : {};
    return (all[name] && typeof all[name] === "object") ? all[name] : null;
  }

  function hasOverride(name: string): bool {
    const o = overrideFor(name);
    return Boolean(o && Object.keys(o).length > 0);
  }

  function effectiveTransform(output): string {
    const o = output ? overrideFor(output.name) : null;
    if (o && typeof o.transform === "string")
      return normalizeTransform(o.transform);
    return normalizeTransform(output ? output.transform : "normal");
  }

  function effectiveVrr(output): string {
    const o = output ? overrideFor(output.name) : null;
    if (o && typeof o.vrr === "string")
      return (o.vrr === "on" || o.vrr === "on-demand") ? o.vrr : "off";
    if (o && typeof o.vrr === "boolean")
      return o.vrr ? "on" : "off";
    return Boolean(output && output.vrrEnabled) ? "on" : "off";
  }

  function effectiveMode(output): string {
    const o = output ? overrideFor(output.name) : null;
    if (o && typeof o.mode === "string")
      return o.mode;
    return output ? output.currentModeKey : "";
  }

  function effectiveEnabled(output): bool {
    const o = output ? overrideFor(output.name) : null;
    if (o && typeof o.enabled === "boolean")
      return o.enabled;
    return true;
  }

  function canDisableOutput(name: string): bool {
    let active = 0;
    for (let i = 0; i < root.outputs.length; i++) {
      const o = root.outputs[i];
      if (o.name !== name && effectiveEnabled(o))
        active++;
    }
    return active > 0;
  }

  function findOutput(name: string): var {
    for (let i = 0; i < root.outputs.length; i++) {
      if (root.outputs[i].name === name)
        return root.outputs[i];
    }
    return null;
  }

  function anchorOutputFor(name: string): var {
    if (root.outputs.length < 2)
      return null;
    if (root.outputs[0].name !== name)
      return root.outputs[0];
    for (let i = 1; i < root.outputs.length; i++) {
      if (root.outputs[i].name !== name)
        return root.outputs[i];
    }
    return null;
  }

  function effectivePosition(output): var {
    const o = output ? overrideFor(output.name) : null;
    if (o && o.position && typeof o.position === "object" && isFinite(o.position.x) && isFinite(o.position.y)) {
      return {
        x: Math.round(o.position.x),
        y: Math.round(o.position.y)
      };
    }
    return {
      x: output && isFinite(output.x) ? Math.round(output.x) : 0,
      y: output && isFinite(output.y) ? Math.round(output.y) : 0
    };
  }

  function outputLogicalSize(output): var {
    if (output && isFinite(output.logicalWidth) && output.logicalWidth > 0 && isFinite(output.logicalHeight) && output.logicalHeight > 0) {
      return {
        width: Math.round(output.logicalWidth),
        height: Math.round(output.logicalHeight)
      };
    }
    const modeKey = effectiveMode(output);
    const match = String(modeKey || "").match(/^(\d+)x(\d+)/);
    if (!match)
      return { width: 0, height: 0 };
    let w = parseInt(match[1], 10);
    let h = parseInt(match[2], 10);
    const t = effectiveTransform(output);
    if (t === "90" || t === "270" || t === "flipped-90" || t === "flipped-270") {
      const tmp = w;
      w = h;
      h = tmp;
    }
    return { width: w, height: h };
  }

  function positionRelativeTo(output): string {
    if (!output)
      return "right";
    const anchor = anchorOutputFor(output.name);
    if (!anchor)
      return "right";
    const pos = effectivePosition(output);
    const anchorPos = effectivePosition(anchor);
    const dx = pos.x - anchorPos.x;
    const dy = pos.y - anchorPos.y;
    if (Math.abs(dy) > Math.abs(dx))
      return dy < 0 ? "above" : "below";
    if (dx < 0)
      return "left";
    return "right";
  }

  function setOutputPosition(name: string, placement: string): void {
    const target = findOutput(name);
    const anchor = anchorOutputFor(name);
    if (!target || !anchor)
      return;
    const targetSize = outputLogicalSize(target);
    const anchorSize = outputLogicalSize(anchor);
    let targetPos = { x: anchorSize.width, y: 0 };
    let anchorPos = { x: 0, y: 0 };
    if (placement === "left") {
      targetPos = { x: 0, y: 0 };
      anchorPos = { x: targetSize.width, y: 0 };
    } else if (placement === "above") {
      targetPos = { x: 0, y: 0 };
      anchorPos = { x: 0, y: targetSize.height };
    } else if (placement === "below") {
      anchorPos = { x: 0, y: 0 };
      targetPos = { x: 0, y: anchorSize.height };
    }

    const prevAll = (Config.displayOverrides && typeof Config.displayOverrides === "object") ? Config.displayOverrides : {};
    if (!root.pendingConfirmation) {
      root.previousOverridesSnapshot = JSON.parse(JSON.stringify(prevAll));
      root.confirmationSecondsLeft = root.confirmationDurationSeconds;
      root.pendingConfirmation = true;
      confirmationTimer.restart();
    } else {
      root.confirmationSecondsLeft = root.confirmationDurationSeconds;
      confirmationTimer.restart();
    }

    const next = Object.assign({}, prevAll);
    const currentTarget = (next[name] && typeof next[name] === "object") ? Object.assign({}, next[name]) : {};
    currentTarget.position = targetPos;
    next[name] = currentTarget;

    const currentAnchor = (next[anchor.name] && typeof next[anchor.name] === "object") ? Object.assign({}, next[anchor.name]) : {};
    currentAnchor.position = anchorPos;
    next[anchor.name] = currentAnchor;

    Qt.callLater(() => {
      Config.saveSettings({
        displayOverrides: next
      });
      refreshTimer.restart();
    });
  }

  function confirmPendingChange(): void {
    confirmationTimer.stop();
    root.pendingConfirmation = false;
    root.previousOverridesSnapshot = null;
    root.confirmationSecondsLeft = 0;
  }

  function revertPendingChange(): void {
    confirmationTimer.stop();
    const snapshot = root.previousOverridesSnapshot;
    root.pendingConfirmation = false;
    root.previousOverridesSnapshot = null;
    root.confirmationSecondsLeft = 0;
    if (snapshot !== null) {
      Qt.callLater(() => {
        Config.saveSettings({
          displayOverrides: snapshot
        });
        refreshTimer.restart();
      });
    }
  }

  function saveOutputOverride(name: string, patch, requireConfirm): void {
    if (!name || !patch || typeof patch !== "object")
      return;
    const prevAll = (Config.displayOverrides && typeof Config.displayOverrides === "object") ? Config.displayOverrides : {};
    if (requireConfirm === true && !root.pendingConfirmation) {
      root.previousOverridesSnapshot = JSON.parse(JSON.stringify(prevAll));
      root.confirmationSecondsLeft = root.confirmationDurationSeconds;
      root.pendingConfirmation = true;
      confirmationTimer.restart();
    } else if (requireConfirm === true && root.pendingConfirmation) {
      root.confirmationSecondsLeft = root.confirmationDurationSeconds;
      confirmationTimer.restart();
    }
    const next = Object.assign({}, prevAll);
    const current = (next[name] && typeof next[name] === "object") ? Object.assign({}, next[name]) : {};
    next[name] = Object.assign(current, patch);
    Qt.callLater(() => {
      Config.saveSettings({
        displayOverrides: next
      });
      refreshTimer.restart();
    });
  }

  function resetOutputOverride(name: string): void {
    if (!name)
      return;
    const next = Object.assign({}, (Config.displayOverrides && typeof Config.displayOverrides === "object") ? Config.displayOverrides : {});
    delete next[name];
    Qt.callLater(() => {
      Config.saveSettings({
        displayOverrides: next
      });
      refreshTimer.restart();
    });
  }

  function kdlLines(): string {
    const all = (Config.displayOverrides && typeof Config.displayOverrides === "object") ? Config.displayOverrides : {};
    const names = Object.keys(all).sort();
    const blocks = [];
    for (let i = 0; i < names.length; i++) {
      const name = names[i];
      const o = all[name];
      if (!o || typeof o !== "object")
        continue;
      if (o.enabled === false) {
        blocks.push('output "' + name + '" {\n  off\n}');
        continue;
      }
      const lines = [];
      if (typeof o.mode === "string" && o.mode.trim().length > 0)
        lines.push('  mode "' + o.mode.trim() + '"');
      if (typeof o.transform === "string" && o.transform.trim().length > 0)
        lines.push('  transform "' + normalizeTransform(o.transform) + '"');
      if (o.position && typeof o.position === "object" && isFinite(o.position.x) && isFinite(o.position.y))
        lines.push("  position x=" + Math.round(o.position.x) + " y=" + Math.round(o.position.y));
      if (o.vrr === "on" || o.vrr === true)
        lines.push("  variable-refresh-rate");
      else if (o.vrr === "on-demand")
        lines.push("  variable-refresh-rate on-demand=true");
      if (lines.length > 0)
        blocks.push('output "' + name + '" {\n' + lines.join("\n") + "\n}");
    }
    return blocks.join("\n\n");
  }

  function refresh(): void {
    if (outputsProc.running)
      return;
    root.loading = true;
    outputsProc.running = true;
  }

  function parseOutputs(raw: string): void {
    root.loading = false;
    const trimmed = String(raw || "").trim();
    if (!trimmed) {
      root.outputs = [];
      return;
    }
    try {
      const data = JSON.parse(trimmed);
      const keys = Object.keys(data).sort();
      const list = [];
      for (let i = 0; i < keys.length; i++) {
        const item = data[keys[i]];
        if (!item)
          continue;
        const modes = Array.isArray(item.modes) ? item.modes : [];
        const currentIdx = (typeof item.current_mode === "number" && item.current_mode >= 0 && item.current_mode < modes.length) ? item.current_mode : 0;
        const currentModeObj = modes[currentIdx] || null;
        const seen = {};
        const modeOptions = [];
        for (let j = 0; j < modes.length; j++) {
          const m = modes[j];
          const key = formatMode(m);
          if (!key || seen[key])
            continue;
          seen[key] = true;
          modeOptions.push({
            value: key,
            label: displayModeLabel(m)
          });
        }
        const logical = item.logical || {};
        list.push({
          name: String(item.name || keys[i]),
          make: String(item.make || ""),
          model: String(item.model || ""),
          currentModeKey: formatMode(currentModeObj),
          currentModeLabel: displayModeLabel(currentModeObj),
          modeOptions: modeOptions,
          transform: normalizeTransform(logical.transform || "normal"),
          x: (typeof logical.x === "number" && isFinite(logical.x)) ? logical.x : 0,
          y: (typeof logical.y === "number" && isFinite(logical.y)) ? logical.y : 0,
          logicalWidth: (typeof logical.width === "number" && isFinite(logical.width) && logical.width > 0) ? logical.width : 0,
          logicalHeight: (typeof logical.height === "number" && isFinite(logical.height) && logical.height > 0) ? logical.height : 0,
          vrrSupported: Boolean(item.vrr_supported),
          vrrEnabled: Boolean(item.vrr_enabled)
        });
      }
      const nextJson = JSON.stringify(list);
      const prevJson = JSON.stringify(root.outputs);
      if (nextJson !== prevJson)
        root.outputs = list;
    } catch (e) {
      console.warn("DisplayService: failed to parse outputs:", e);
    }
  }

  Component.onCompleted: refresh()

  Connections {
    target: Quickshell
    function onScreensChanged() {
      refreshTimer.restart();
    }
  }

  Process {
    id: outputsProc
    command: ["niri", "msg", "--json", "outputs"]
    stdout: StdioCollector {
      onStreamFinished: root.parseOutputs(text)
    }
    onExited: exitCode => {
      if (exitCode !== 0)
        root.loading = false;
    }
  }

  Timer {
    id: refreshTimer
    interval: 900
    repeat: false
    onTriggered: root.refresh()
  }

  Timer {
    id: confirmationTimer
    interval: 1000
    repeat: true
    onTriggered: {
      if (root.confirmationSecondsLeft <= 1) {
        root.revertPendingChange();
      } else {
        root.confirmationSecondsLeft -= 1;
      }
    }
  }
}
