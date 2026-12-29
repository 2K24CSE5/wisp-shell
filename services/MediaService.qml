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
      return "Firefox";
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
  readonly property real playerLength: (activePlayer && activePlayer.lengthSupported && activePlayer.length > 0) ? activePlayer.length : 0
  readonly property real length: playerLength > 0 ? playerLength : fallbackLength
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
    running: root.isPlaying && (root.isOpen || LockscreenService.locked)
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

  property bool lyricsOpen: false
  property bool lyricsLoading: false
  property bool lyricsSynced: false
  property bool lyricsTranslated: false
  property bool lyricsTranslating: false
  property var lyricsLines: []
  property var translatedLines: []
  property var lyricsCache: ({})
  property var translationCache: ({})
  property string lyricsTrackKey: ""
  property real fallbackLength: 0

  readonly property var displayedLyricsLines: (lyricsTranslated && translatedLines.length === lyricsLines.length && lyricsLines.length > 0) ? translatedLines : lyricsLines

  readonly property string currentLyricsKey: hasPlayer ? (artist.toLowerCase() + "::" + title.toLowerCase()) : ""

  readonly property int activeLyricIndex: {
    if (!lyricsSynced || lyricsLines.length === 0)
      return -1;
    let idx = -1;
    for (let i = 0; i < lyricsLines.length; i++) {
      if (lyricsLines[i].time <= position + 0.15)
        idx = i;
      else
        break;
    }
    return idx;
  }

  function parseLrc(raw: string): var {
    const out = [];
    const lines = String(raw || "").split(/\r?\n/);
    const re = /^\[(\d+):(\d+(?:\.\d+)?)\]\s*(.*)$/;
    for (let i = 0; i < lines.length; i++) {
      const m = re.exec(lines[i].trim());
      if (!m)
        continue;
      const mins = Number(m[1]);
      const secs = Number(m[2]);
      const txt = m[3].trim();
      if (txt.length === 0)
        continue;
      out.push({
        time: mins * 60 + secs,
        text: txt
      });
    }
    return out;
  }

  function parsePlainLyrics(raw: string): var {
    const out = [];
    const lines = String(raw || "").split(/\r?\n/);
    for (let i = 0; i < lines.length; i++) {
      const txt = lines[i].trim();
      if (txt.length > 0) {
        out.push({
          time: -1,
          text: txt
        });
      }
    }
    return out;
  }

  function fetchLyrics(): void {
    const key = currentLyricsKey;
    if (!hasPlayer || title === "No Media Playing" || title === "Unknown Track") {
      lyricsLines = [];
      lyricsSynced = false;
      lyricsLoading = false;
      lyricsTrackKey = "";
      fallbackLength = 0;
      return;
    }

    if (key in lyricsCache) {
      const cached = lyricsCache[key];
      lyricsLines = cached.lines;
      lyricsSynced = cached.synced;
      fallbackLength = cached.duration || 0;
      lyricsLoading = false;
      lyricsTrackKey = key;
      return;
    }

    lyricsLines = [];
    lyricsSynced = false;
    fallbackLength = 0;
    lyricsLoading = true;
    lyricsTrackKey = key;

    if (lyricsProc.running)
      lyricsProc.running = false;

    const args = ["curl", "-sS", "--max-time", "8", "-G", "https://lrclib.net/api/get", "--data-urlencode", "track_name=" + title];
    const cleanArtist = (activePlayer && activePlayer.trackArtist) ? activePlayer.trackArtist.trim() : "";
    if (cleanArtist.length > 0)
      args.push("--data-urlencode", "artist_name=" + cleanArtist);
    if (playerLength > 0)
      args.push("--data-urlencode", "duration=" + Math.round(playerLength));

    lyricsProc.command = args;
    lyricsProc.pendingKey = key;
    lyricsProc.running = true;
  }

  function applyLyricsResponse(key: string, raw: string): void {
    let lines = [];
    let synced = false;
    let duration = 0;
    try {
      const data = JSON.parse(raw || "{}");
      if (data && Number(data.duration) > 0)
        duration = Number(data.duration);
      if (data && data.syncedLyrics) {
        lines = parseLrc(data.syncedLyrics);
        synced = lines.length > 0;
      }
      if (lines.length === 0 && data && data.plainLyrics) {
        lines = parsePlainLyrics(data.plainLyrics);
        synced = false;
      }
    } catch (e) {}

    const nextCache = Object.assign({}, root.lyricsCache);
    nextCache[key] = {
      lines: lines,
      synced: synced,
      duration: duration
    };
    root.lyricsCache = nextCache;

    if (key === root.currentLyricsKey) {
      root.lyricsLines = lines;
      root.lyricsSynced = synced;
      root.fallbackLength = duration;
      root.lyricsLoading = false;
    }
  }

  function toggleLyrics(): void {
    lyricsOpen = !lyricsOpen;
    if (lyricsOpen)
      fetchLyrics();
  }

  function seekToTime(secs: real): void {
    if (!canSeek || !activePlayer || secs < 0)
      return;
    const target = Math.max(0, Math.min(length, secs));
    activePlayer.position = target;
    root.position = target;
  }

  function toggleLyricsTranslation(): void {
    if (lyricsLines.length === 0 || lyricsTranslating)
      return;
    if (lyricsTranslated) {
      lyricsTranslated = false;
      return;
    }

    const key = currentLyricsKey;
    if (key in translationCache && translationCache[key].length === lyricsLines.length) {
      translatedLines = translationCache[key];
      lyricsTranslated = true;
      return;
    }

    const joined = lyricsLines.map(l => l.text).join("\n");
    if (joined.trim().length === 0)
      return;

    lyricsTranslating = true;
    if (translateProc.running)
      translateProc.running = false;

    translateProc.pendingKey = key;
    translateProc.pendingSource = lyricsLines;
    translateProc.command = ["curl", "-sS", "--max-time", "10", "-G", "https://translate.googleapis.com/translate_a/single", "--data-urlencode", "client=gtx", "--data-urlencode", "sl=auto", "--data-urlencode", "tl=en", "--data-urlencode", "dt=t", "--data-urlencode", "q=" + joined];
    translateProc.running = true;
  }

  function applyTranslationResponse(key: string, sourceLines: var, raw: string): void {
    let mapped = [];
    try {
      const data = JSON.parse(raw || "[]");
      const chunks = (Array.isArray(data) && Array.isArray(data[0])) ? data[0] : [];
      let fullText = "";
      for (let i = 0; i < chunks.length; i++) {
        if (chunks[i] && typeof chunks[i][0] === "string")
          fullText += chunks[i][0];
      }
      const splitLines = fullText.split(/\r?\n/);
      for (let i = 0; i < sourceLines.length; i++) {
        const txt = (i < splitLines.length && splitLines[i].trim().length > 0) ? splitLines[i].trim() : sourceLines[i].text;
        mapped.push({
          time: sourceLines[i].time,
          text: txt
        });
      }
    } catch (e) {}

    if (mapped.length === sourceLines.length && mapped.length > 0) {
      const nextCache = Object.assign({}, root.translationCache);
      nextCache[key] = mapped;
      root.translationCache = nextCache;

      if (key === root.currentLyricsKey) {
        root.translatedLines = mapped;
        root.lyricsTranslated = true;
      }
    }
    if (key === root.currentLyricsKey)
      root.lyricsTranslating = false;
  }

  onCurrentLyricsKeyChanged: {
    fallbackLength = 0;
    lyricsTranslated = false;
    lyricsTranslating = false;
    translatedLines = [];
    if (lyricsOpen)
      fetchLyrics();
  }

  Process {
    id: translateProc
    property string pendingKey: ""
    property var pendingSource: []
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.applyTranslationResponse(translateProc.pendingKey, translateProc.pendingSource, text)
    }
    onExited: exitCode => {
      if (exitCode !== 0 && pendingKey === root.currentLyricsKey)
        root.lyricsTranslating = false;
    }
  }

  Process {
    id: lyricsProc
    property string pendingKey: ""
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.applyLyricsResponse(lyricsProc.pendingKey, text)
    }
    onExited: exitCode => {
      if (exitCode !== 0 && pendingKey === root.currentLyricsKey)
        root.lyricsLoading = false;
    }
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
