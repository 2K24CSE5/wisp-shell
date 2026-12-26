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

  function formatDevices(nodes, defaultNode) {
    const out = [];
    const defId = defaultNode ? defaultNode.id : -1;
    const unavail = root.unavailableNodeNames;

    for (let i = 0; i < nodes.length; i++) {
      const n = nodes[i];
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

  readonly property var sinks: formatDevices(sinkNodes, defaultSink)
  readonly property var sources: formatDevices(sourceNodes, defaultSource)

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

  Component.onCompleted: refreshAvailability()

  function refreshAvailability(): void {
    if (!availProc.running)
      availProc.running = true;
  }

  function refreshSinks(): void {
    refreshAvailability();
  }

  function setNodeVolume(node, value: real): void {
    if (!node || !node.audio)
      return;
    const clamped = Math.max(0.0, Math.min(1.0, value));
    node.audio.volume = clamped;
    if (node.audio.muted && clamped > 0)
      node.audio.muted = false;
  }

  function toggleNodeMute(node): void {
    if (!node || !node.audio)
      return;
    node.audio.muted = !node.audio.muted;
  }

  function findNodeById(nodes, nodeId: int) {
    for (let i = 0; i < nodes.length; i++) {
      if (nodes[i] && nodes[i].id === nodeId)
        return nodes[i];
    }
    return null;
  }

  function setVolume(value: real): void {
    setNodeVolume(defaultSink, value);
  }

  function toggleMute(): void {
    toggleNodeMute(defaultSink);
  }

  function setDefaultSink(sinkId: int): void {
    const node = findNodeById(sinkNodes, sinkId);
    if (node)
      Pipewire.preferredDefaultAudioSink = node;
  }

  function setSourceVolume(value: real): void {
    setNodeVolume(defaultSource, value);
  }

  function toggleSourceMute(): void {
    toggleNodeMute(defaultSource);
  }

  function setDefaultSource(sourceId: int): void {
    const node = findNodeById(sourceNodes, sourceId);
    if (node)
      Pipewire.preferredDefaultAudioSource = node;
  }
}
