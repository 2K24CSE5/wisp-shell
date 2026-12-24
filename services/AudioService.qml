pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import QtQuick

Singleton {
  id: root

  readonly property PwNode defaultSink: Pipewire.defaultAudioSink
  readonly property PwNode defaultSource: Pipewire.defaultAudioSource

  property var unavailableNodeNames: ({})

  readonly property real volume: (defaultSink && defaultSink.audio) ? Math.max(0.0, Math.min(1.0, defaultSink.audio.volume)) : 0.0
  readonly property bool muted: (defaultSink && defaultSink.audio) ? Boolean(defaultSink.audio.muted) : false
  readonly property int volumePercent: Math.round(volume * 100)

  readonly property string iconName: {
    if (muted || volumePercent === 0)
      return "volume_off";
    if (volumePercent < 34)
      return "volume_mute";
    if (volumePercent < 67)
      return "volume_down";
    return "volume_up";
  }

  readonly property real sourceVolume: (defaultSource && defaultSource.audio) ? Math.max(0.0, Math.min(1.0, defaultSource.audio.volume)) : 0.0
  readonly property bool sourceMuted: (defaultSource && defaultSource.audio) ? Boolean(defaultSource.audio.muted) : false
  readonly property int sourceVolumePercent: Math.round(sourceVolume * 100)
  readonly property string sourceIconName: (sourceMuted || sourceVolumePercent === 0) ? "mic_off" : "mic"

  readonly property var sinkNodes: {
    const out = [];
    const nodes = Pipewire.nodes.values;
    for (let i = 0; i < nodes.length; i++) {
      const n = nodes[i];
      if (n && n.isSink && !n.isStream)
        out.push(n);
    }
    return out;
  }

  readonly property var sourceNodes: {
    const out = [];
    const nodes = Pipewire.nodes.values;
    for (let i = 0; i < nodes.length; i++) {
      const n = nodes[i];
      if (!n || n.isSink || n.isStream || !n.audio)
        continue;
      if (n.name && n.name.toLowerCase().indexOf("monitor") !== -1)
        continue;
      out.push(n);
    }
    return out;
  }

  onSinkNodesChanged: refreshAvailability()
  onSourceNodesChanged: refreshAvailability()

  readonly property var sinks: {
    const out = [];
    const defId = defaultSink ? defaultSink.id : -1;
    const unavail = root.unavailableNodeNames;

    for (let i = 0; i < sinkNodes.length; i++) {
      const n = sinkNodes[i];
      const isDefault = n.id === defId;
      if (!isDefault && n.name && unavail[n.name] === true)
        continue;

      const displayName = (n.nickname && n.nickname.length > 0) ? n.nickname : ((n.description && n.description.length > 0) ? n.description : (n.name || "Unknown device"));

      out.push({
        id: n.id,
        name: displayName,
        isDefault: isDefault
      });
    }
    return out;
  }

  readonly property var sources: {
    const out = [];
    const defId = defaultSource ? defaultSource.id : -1;
    const unavail = root.unavailableNodeNames;

    for (let i = 0; i < sourceNodes.length; i++) {
      const n = sourceNodes[i];
      const isDefault = n.id === defId;
      if (!isDefault && n.name && unavail[n.name] === true)
        continue;

      const displayName = (n.nickname && n.nickname.length > 0) ? n.nickname : ((n.description && n.description.length > 0) ? n.description : (n.name || "Unknown device"));

      out.push({
        id: n.id,
        name: displayName,
        isDefault: isDefault
      });
    }
    return out;
  }

  PwObjectTracker {
    objects: root.sinkNodes.concat(root.sourceNodes)
  }

  Process {
    id: availProc
    command: ["sh", "-c", "pactl -f json list sinks && echo '---SPLIT---' && pactl -f json list sources"]
    property string buffer: ""

    stdout: SplitParser {
      splitMarker: ""
      onRead: data => availProc.buffer += data
    }

    onExited: (exitCode, exitStatus) => {
      const raw = availProc.buffer;
      availProc.buffer = "";
      if (exitCode !== 0 || !raw)
        return;

      const parts = raw.split("---SPLIT---");
      const next = {};

      for (let p = 0; p < parts.length; p++) {
        try {
          const list = JSON.parse(parts[p].trim());
          for (let i = 0; i < list.length; i++) {
            const dev = list[i];
            if (!dev || !dev.name || !dev.ports || !dev.active_port)
              continue;
            const port = dev.ports.find(pt => pt.name === dev.active_port);
            if (port && port.availability === "not available")
              next[dev.name] = true;
          }
        } catch (e) {}
      }

      root.unavailableNodeNames = next;
    }
  }

  Process {
    id: switchProc
    running: false
  }

  Component.onCompleted: refreshAvailability()

  function refreshAvailability(): void {
    if (!availProc.running)
      availProc.running = true;
  }

  function refresh(): void {
  }
  function refreshSinks(): void {
    refreshAvailability();
  }

  function setVolume(value: real): void {
    if (!defaultSink || !defaultSink.audio)
      return;
    const clamped = Math.max(0.0, Math.min(1.0, value));
    defaultSink.audio.volume = clamped;
    if (defaultSink.audio.muted && clamped > 0)
      defaultSink.audio.muted = false;
  }

  function toggleMute(): void {
    if (!defaultSink || !defaultSink.audio)
      return;
    defaultSink.audio.muted = !defaultSink.audio.muted;
  }

  function setDefaultSink(sinkId: int): void {
    if (switchProc.running)
      return;
    switchProc.command = ["wpctl", "set-default", String(sinkId)];
    switchProc.running = true;
  }

  function setSourceVolume(value: real): void {
    if (!defaultSource || !defaultSource.audio)
      return;
    const clamped = Math.max(0.0, Math.min(1.0, value));
    defaultSource.audio.volume = clamped;
    if (defaultSource.audio.muted && clamped > 0)
      defaultSource.audio.muted = false;
  }

  function toggleSourceMute(): void {
    if (!defaultSource || !defaultSource.audio)
      return;
    defaultSource.audio.muted = !defaultSource.audio.muted;
  }

  function setDefaultSource(sourceId: int): void {
    if (switchProc.running)
      return;
    switchProc.command = ["wpctl", "set-default", String(sourceId)];
    switchProc.running = true;
  }
}
