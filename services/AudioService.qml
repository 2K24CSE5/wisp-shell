pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import QtQuick
import qs.configs

Singleton {
  id: root
  readonly property PwNode defaultSink: Pipewire.defaultAudioSink
  readonly property PwNode defaultSource: Pipewire.defaultAudioSource
  property var unavailableNodeNames: ({})
  property var pendingVolumes: null
  property var knownBluetoothSinks: ({})
  property string pendingRestoreName: ""
  property real pendingRestoreVolume: -1
  readonly property real maxVolume: Config.volumeBoost ? 1.5 : 1.0
  readonly property real volume: (defaultSink && defaultSink.audio) ? Math.max(0.0, Math.min(root.maxVolume, defaultSink.audio.volume)) : 0.0
  readonly property bool muted: (defaultSink && defaultSink.audio) ? Boolean(defaultSink.audio.muted) : false
  readonly property int volumePercent: Math.round(volume * 100)

  readonly property bool isHeadsetSink: {
    if (!defaultSink)
      return false;
    return isHeadsetText((defaultSink.name || "") + " " + (defaultSink.nickname || "") + " " + (defaultSink.description || ""));
  }

  readonly property string iconName: {
    if (isHeadsetSink)
      return (muted || volumePercent === 0) ? "headset_off" : "headphones";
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

  onSinkNodesChanged: {
    refreshAvailability();
    handleBluetoothSinksChanged();
  }

  onSourceNodesChanged: refreshAvailability()

  readonly property var streamNodes: {
    const out = [];
    const nodes = Pipewire.nodes.values;
    for (let i = 0; i < nodes.length; i++) {
      const n = nodes[i];
      if (!n || !n.isStream || n.type !== PwNodeType.AudioOutStream)
        continue;
      out.push(n);
    }
    return out;
  }

  readonly property var appStreams: {
    const out = [];
    for (let i = 0; i < streamNodes.length; i++) {
      const n = streamNodes[i];
      const props = n.properties || ({});
      const label = (props["application.name"] || n.nickname || n.description || n.name || "App").toString();
      const lower = label.toLowerCase();
      if (lower.indexOf("canberra") !== -1 || lower === "pw-play" || lower === "paplay")
        continue;
      const vol = n.audio ? Math.max(0.0, Math.min(1.0, n.audio.volume)) : 0.0;
      const isMuted = n.audio ? Boolean(n.audio.muted) : false;
      out.push({
        id: n.id,
        name: label,
        volume: vol,
        volumePercent: Math.round(vol * 100),
        muted: isMuted
      });
    }
    return out;
  }

  readonly property var sinks: formatDevices(sinkNodes, defaultSink)
  readonly property var sources: formatDevices(sourceNodes, defaultSource)

  PwObjectTracker {
    objects: root.sinkNodes.concat(root.sourceNodes).concat(root.streamNodes)
  }

  Component.onCompleted: refreshAvailability()

  function isHeadsetText(text: string): bool {
    const info = (text || "").toLowerCase();
    return info.indexOf("bluez") !== -1 || info.indexOf("bluetooth") !== -1 || info.indexOf("headset") !== -1 || info.indexOf("headphone") !== -1 || info.indexOf("buds") !== -1 || info.indexOf("airpods") !== -1;
  }

  function sinkIconFor(name: string): string {
    const info = (name || "").toLowerCase();
    if (isHeadsetText(info))
      return "headphones";
    if (info.indexOf("hdmi") !== -1 || info.indexOf("displayport") !== -1)
      return "monitor";
    return "speaker";
  }

  function sourceIconFor(name: string): string {
    return isHeadsetText(name) ? "headset_mic" : "mic";
  }

  function isBluetoothNode(node): bool {
    if (!node || !node.name)
      return false;
    const lower = node.name.toLowerCase();
    return lower.indexOf("bluez") !== -1 || lower.indexOf("bluetooth") !== -1;
  }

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
      const fullInfo = (n.name || "") + " " + (n.nickname || "") + " " + (n.description || "");

      out.push({
        id: n.id,
        name: displayName,
        icon: n.isSink ? sinkIconFor(fullInfo) : sourceIconFor(fullInfo),
        isDefault: isDefault
      });
    }
    return out;
  }

  function refreshAvailability(): void {
    if (!availProc.running)
      availProc.running = true;
  }

  function refreshSinks(): void {
    refreshAvailability();
  }

  function handleBluetoothSinksChanged(): void {
    const saved = Config.deviceAudioVolumes || {};
    const current = {};
    for (let i = 0; i < root.sinkNodes.length; i++) {
      const n = root.sinkNodes[i];
      if (!isBluetoothNode(n))
        continue;
      current[n.name] = true;
      if (!root.knownBluetoothSinks[n.name] && saved[n.name] !== undefined) {
        root.pendingRestoreName = n.name;
        root.pendingRestoreVolume = Number(saved[n.name]);
        restoreTimer.restart();
      }
    }
    root.knownBluetoothSinks = current;
  }

  function toggleVolumeBoost(): void {
    const next = !Config.volumeBoost;
    Config.saveSettings({ volumeBoost: next });
    if (!next && defaultSink && defaultSink.audio && defaultSink.audio.volume > 1.0)
      setNodeVolume(defaultSink, 1.0);
  }

  function setNodeVolume(node, value: real): void {
    if (!node || !node.audio)
      return;
    const cap = node.isSink ? root.maxVolume : 1.0;
    const clamped = Math.max(0.0, Math.min(cap, value));
    node.audio.volume = clamped;
    if (node.audio.muted && clamped > 0)
      node.audio.muted = false;
    if (node.isSink && node.name) {
      const next = Object.assign({}, root.pendingVolumes !== null ? root.pendingVolumes : (Config.deviceAudioVolumes || {}));
      next[node.name] = clamped;
      root.pendingVolumes = next;
      saveTimer.restart();
    }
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

  function setStreamVolume(streamId: int, value: real): void {
    const node = findNodeById(streamNodes, streamId);
    setNodeVolume(node, value);
  }

  function toggleStreamMute(streamId: int): void {
    const node = findNodeById(streamNodes, streamId);
    toggleNodeMute(node);
  }

  function setDefaultSource(sourceId: int): void {
    const node = findNodeById(sourceNodes, sourceId);
    if (node)
      Pipewire.preferredDefaultAudioSource = node;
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

  Timer {
    id: saveTimer
    interval: 250
    repeat: false
    onTriggered: {
      if (root.pendingVolumes === null)
        return;
      const toSave = root.pendingVolumes;
      root.pendingVolumes = null;
      Config.saveSettings({
        deviceAudioVolumes: toSave
      });
    }
  }

  Timer {
    id: restoreTimer
    interval: 800
    repeat: false
    onTriggered: {
      if (!root.pendingRestoreName || root.pendingRestoreVolume < 0)
        return;
      const targetName = root.pendingRestoreName;
      const targetVol = Math.max(0.0, Math.min(root.maxVolume, root.pendingRestoreVolume));
      root.pendingRestoreName = "";
      root.pendingRestoreVolume = -1;
      for (let i = 0; i < root.sinkNodes.length; i++) {
        const n = root.sinkNodes[i];
        if (n && n.name === targetName && n.audio) {
          n.audio.volume = targetVol;
          break;
        }
      }
    }
  }
}
