pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.services

Singleton {
  id: root

  property bool isOpen: false
  property rect anchorRect: Qt.rect(0, 0, 0, 0)
  property real position: 0
  property string selectedPlayerKey: ""

  readonly property var players: {
    const list = Mpris.players ? Mpris.players.values : [];
    const out = [];
    for (let i = 0; i < list.length; i++) {
      if (list[i])
        out.push(list[i]);
    }
    return out;
  }

  function formatPlayerName(p: var, fallbackIndex: int): string {
    const rawId = (p && p.identity) ? p.identity.trim() : "";
    const dbus = (p && p.dbusName) ? String(p.dbusName).toLowerCase() : "";
    const lower = rawId.toLowerCase();

    if (lower.indexOf("firefox") !== -1 || dbus.indexOf("firefox") !== -1)
      return "Mozilla Firefox";
    if (rawId.length > 0)
      return rawId;
    return "Player " + (fallbackIndex + 1);
  }

  readonly property var playerOptions: {
    const out = [];
    for (let i = 0; i < players.length; i++) {
      const p = players[i];
      out.push({
        value: p.dbusName || String(i),
        label: formatPlayerName(p, i)
      });
    }
    return out;
  }

  function selectPlayer(key: string): void {
    root.selectedPlayerKey = key;
    root.syncPosition();
  }

  readonly property var activePlayer: {
    const list = players;
    if (selectedPlayerKey.length > 0) {
      for (let i = 0; i < list.length; i++) {
        const k = list[i].dbusName || String(i);
        if (k === selectedPlayerKey)
          return list[i];
      }
    }
    for (let i = 0; i < list.length; i++) {
      if (list[i].isPlaying)
        return list[i];
    }
    return list.length > 0 ? list[0] : null;
  }

  readonly property string activePlayerKey: {
    if (!activePlayer)
      return "";
    const idx = players.indexOf(activePlayer);
    return activePlayer.dbusName || (idx >= 0 ? String(idx) : "");
  }

  readonly property bool hasPlayer: activePlayer !== null
  readonly property bool isPlaying: Boolean(activePlayer && activePlayer.isPlaying)
  readonly property string title: {
    if (!activePlayer)
      return "No Media Playing";
    const t = (activePlayer.trackTitle || "").trim();
    return t.length > 0 ? t : "Unknown Track";
  }
  readonly property string artist: {
    if (!activePlayer)
      return "Play something";
    const a = (activePlayer.trackArtist || "").trim();
    if (a.length > 0)
      return a;
    const label = formatPlayerName(activePlayer, 0);
    return label.length > 0 ? label : "Playing";
  }
  readonly property string rawArtUrl: (activePlayer && activePlayer.trackArtUrl) ? activePlayer.trackArtUrl : ""
  property bool useRawArtFallback: false

  onRawArtUrlChanged: useRawArtFallback = false

  readonly property string artUrl: {
    if (!rawArtUrl)
      return "";
    if (!useRawArtFallback && rawArtUrl.indexOf("i.ytimg.com/vi/") !== -1)
      return rawArtUrl.replace(/\/(default|mqdefault|hqdefault)\.jpg(\?.*)?$/, "/maxresdefault.jpg$2");
    return rawArtUrl;
  }
  readonly property real length: (activePlayer && activePlayer.lengthSupported && activePlayer.length > 0) ? activePlayer.length : 0
  readonly property real progress: length > 0 ? Math.max(0.0, Math.min(1.0, position / length)) : 0.0
  readonly property bool canSeek: Boolean(activePlayer && activePlayer.canSeek && length > 0)

  readonly property bool canShuffle: Boolean(activePlayer && activePlayer.shuffleSupported)
  readonly property bool shuffle: Boolean(activePlayer && activePlayer.shuffle)
  readonly property bool canRepeat: Boolean(activePlayer && activePlayer.loopSupported)
  readonly property string loopStatus: {
    if (!activePlayer || !activePlayer.loopSupported)
      return "none";
    const raw = activePlayer.loopState;
    if (raw === MprisLoopState.Track)
      return "track";
    if (raw === MprisLoopState.Playlist)
      return "playlist";
    return "none";
  }

  function toggleShuffle(): void {
    if (!activePlayer || !activePlayer.shuffleSupported)
      return;
    try {
      activePlayer.shuffle = !activePlayer.shuffle;
    } catch (e) {}
  }

  function cycleRepeat(): void {
    if (!activePlayer || !activePlayer.loopSupported)
      return;
    try {
      if (loopStatus === "none")
        activePlayer.loopState = MprisLoopState.Playlist;
      else if (loopStatus === "playlist")
        activePlayer.loopState = MprisLoopState.Track;
      else
        activePlayer.loopState = MprisLoopState.None;
    } catch (e) {}
  }

  function formatTime(secs: real): string {
    const s = Math.max(0, Math.floor(Number(secs) || 0));
    const m = Math.floor(s / 60);
    const r = s % 60;
    return m + ":" + String(r).padStart(2, "0");
  }

  readonly property string positionText: formatTime(position)
  readonly property string lengthText: formatTime(length)

  function syncPosition(): void {
    if (!activePlayer || !activePlayer.positionSupported) {
      root.position = 0;
      return;
    }
    root.position = Math.max(0, Number(activePlayer.position) || 0);
  }

  onActivePlayerChanged: syncPosition()
  onIsOpenChanged: {
    if (isOpen)
      syncPosition();
  }

  Timer {
    interval: 500
    repeat: true
    running: root.isPlaying && root.isOpen
    onTriggered: root.syncPosition()
  }

  function togglePlay(): void {
    if (!activePlayer)
      return;
    if (activePlayer.isPlaying && activePlayer.canPause)
      activePlayer.pause();
    else if (!activePlayer.isPlaying && activePlayer.canPlay)
      activePlayer.play();
    else if (activePlayer.canTogglePlaying)
      activePlayer.togglePlaying();
  }

  function next(): void {
    if (activePlayer && activePlayer.canGoNext)
      activePlayer.next();
  }

  function previous(): void {
    if (activePlayer && activePlayer.canGoPrevious)
      activePlayer.previous();
  }

  function seek(ratio: real): void {
    if (!canSeek || !activePlayer)
      return;
    const clamped = Math.max(0.0, Math.min(1.0, ratio));
    const target = clamped * length;
    activePlayer.position = target;
    root.position = target;
  }

  function open(): void {
    anchorRect = Qt.rect(0, 0, 0, 0);
    isOpen = true;
  }

  function close(): void {
    isOpen = false;
  }

  function toggle(): void {
    isOpen ? close() : open();
  }

  function toggleFromWidget(rect): void {
    if (isOpen) {
      close();
    } else {
      anchorRect = rect;
      isOpen = true;
    }
  }

  Connections {
    target: NiriService
    function onOverviewOpenChanged() {
      if (root.isOpen)
        root.close();
    }
  }

  IpcHandler {
    target: "media"

    function open(): void {
      root.open();
    }

    function close(): void {
      root.close();
    }

    function toggle(): void {
      root.toggle();
    }

    function playPause(): void {
      root.togglePlay();
    }

    function next(): void {
      root.next();
    }

    function previous(): void {
      root.previous();
    }

    function shuffle(): void {
      root.toggleShuffle();
    }

    function repeat(): void {
      root.cycleRepeat();
    }
  }
}
