pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.configs
import qs.services

Singleton {
  id: root

  readonly property string activeWallpaperPath: wallpaperPathFor(Theme.isDarkMode ? "dark" : "light")
  readonly property string currentWallpaper: Directory.toFileUrl(activeWallpaperPath)
  readonly property var fitOptions: [
    { label: "Fill", value: "fill" },
    { label: "Fit", value: "fit" },
    { label: "Center", value: "center" }
  ]
  readonly property int fillMode: {
    if (Config.wallpaperFit === "fit")
      return Image.PreserveAspectFit;
    if (Config.wallpaperFit === "center")
      return Image.Pad;
    return Image.PreserveAspectCrop;
  }

  property string queuedPath: ""
  property string queuedMode: ""
  property string displayedSource: ""
  property string stagedSource: ""
  property bool transitionActive: false
  property real incomingScale: 1.0
  property real incomingOpacity: 0.0

  function wallpaperPathFor(mode: string): string {
    if (!Config.separateModeWallpapers)
      return Config.wallpaper;
    if (mode === "light")
      return Config.wallpaperLight || Config.wallpaper;
    return Config.wallpaperDark || Config.wallpaper;
  }

  function syncSource(url) {
    if (!url) {
      resetTransition();
      displayedSource = "";
      return;
    }

    if (displayedSource === "") {
      displayedSource = url;
      stagedSource = "";
      transitionActive = false;
      incomingOpacity = 0.0;
      incomingScale = 1.0;
      return;
    }

    if (displayedSource === url && !transitionActive) {
      stagedSource = "";
      return;
    }

    stagedSource = url;
    transitionActive = false;
    incomingOpacity = 0.0;
    incomingScale = Motion.wallpaperEnterScale;
  }

  function notifyStagedReady(url) {
    if (!url || url !== stagedSource || transitionActive)
      return;
    incomingOpacity = 0.0;
    incomingScale = Motion.wallpaperEnterScale;
    transitionActive = true;
  }

  function completeTransition() {
    if (stagedSource.length > 0) {
      displayedSource = stagedSource;
    }
    stagedSource = "";
    transitionActive = false;
    incomingOpacity = 0.0;
    incomingScale = 1.0;
  }

  function resetTransition() {
    stagedSource = "";
    transitionActive = false;
    incomingOpacity = 0.0;
    incomingScale = 1.0;
  }

  onCurrentWallpaperChanged: syncSource(currentWallpaper)

  Connections {
    target: Theme
    function onIsDarkModeChanged() {
      if (!Config.separateModeWallpapers)
        return;
      const path = root.activeWallpaperPath;
      if (path)
        MatugenService.generateColors(path);
    }
  }

  Component.onCompleted: {
    if (currentWallpaper)
      syncSource(currentWallpaper);
  }

  function persistWallpaper(destPath, mode) {
    if (!destPath)
      return;
    const patch = {};
    if (!Config.separateModeWallpapers) {
      patch.wallpaper = destPath;
      if (Config.wallpaperDark)
        patch.wallpaperDark = "";
      if (Config.wallpaperLight)
        patch.wallpaperLight = "";
    } else {
      const targetMode = mode === "light" ? "light" : "dark";
      const key = targetMode === "light" ? "wallpaperLight" : "wallpaperDark";
      patch[key] = destPath;
      if (!Config.wallpaper || (targetMode === (Theme.isDarkMode ? "dark" : "light")))
        patch.wallpaper = destPath;
    }
    Config.saveSettings(patch);

    if (Directory.cacheDir) {
      const args = ["find", Directory.cacheDir, "-maxdepth", "1", "-type", "f", "-name", "wallpaper-*", "!", "-path", destPath];
      if (Config.separateModeWallpapers) {
        const keepFallback = Config.wallpaper || "";
        const keepDark = mode === "dark" ? destPath : (Config.wallpaperDark || "");
        const keepLight = mode === "light" ? destPath : (Config.wallpaperLight || "");
        if (keepFallback && keepFallback !== destPath)
          args.push("!", "-path", keepFallback);
        if (keepDark && keepDark !== destPath)
          args.push("!", "-path", keepDark);
        if (keepLight && keepLight !== destPath)
          args.push("!", "-path", keepLight);
      }
      args.push("-delete");
      cleanupProcess.command = args;
      cleanupProcess.running = true;
    }
    if (!Config.separateModeWallpapers || mode === (Theme.isDarkMode ? "dark" : "light"))
      MatugenService.generateColors(destPath);
  }

  function processQueuedWallpaper() {
    if (queuedPath === "")
      return;
    const next = queuedPath;
    const nextMode = queuedMode;
    queuedPath = "";
    queuedMode = "";
    setWallpaperForMode(next, nextMode);
  }

  function setWallpaper(path) {
    setWallpaperForMode(path, Theme.isDarkMode ? "dark" : "light");
  }

  function toggleSeparateModeWallpapers() {
    const nextEnabled = !Config.separateModeWallpapers;
    const patch = {
      separateModeWallpapers: nextEnabled
    };
    if (nextEnabled) {
      if (Config.wallpaper) {
        if (!Config.wallpaperDark)
          patch.wallpaperDark = Config.wallpaper;
        if (!Config.wallpaperLight)
          patch.wallpaperLight = Config.wallpaper;
      }
    } else {
      const activeMode = Theme.isDarkMode ? "dark" : "light";
      const activePath = wallpaperPathFor(activeMode);
      if (activePath)
        patch.wallpaper = activePath;
    }
    Config.saveSettings(patch);
  }

  function setWallpaperForMode(path, mode) {
    const sourcePath = Directory.expand(path);
    const targetMode = mode === "light" ? "light" : "dark";
    if (!sourcePath || !Directory.ready || !Directory.cacheDir)
      return;
    if (copyProcess.running) {
      queuedPath = sourcePath;
      queuedMode = targetMode;
      return;
    }

    const currentForMode = Config.separateModeWallpapers ? (targetMode === "light" ? Config.wallpaperLight : Config.wallpaperDark) : Config.wallpaper;
    if (sourcePath === currentForMode)
      return;

    const fileName = sourcePath.split("/").pop();
    const dotIndex = fileName.lastIndexOf(".");
    const ext = dotIndex !== -1 ? fileName.slice(dotIndex) : "";
    const stamp = Date.now();
    const namePrefix = Config.separateModeWallpapers ? `wallpaper-${targetMode}-${stamp}${ext}` : `wallpaper-${stamp}${ext}`;
    const tempPrefix = Config.separateModeWallpapers ? `.wallpaper.tmp-${targetMode}-${stamp}${ext}` : `.wallpaper.tmp-${stamp}${ext}`;
    const destPath = `${Directory.cacheDir}/${namePrefix}`;
    const tempPath = `${Directory.cacheDir}/${tempPrefix}`;

    copyProcess.destPath = destPath;
    copyProcess.targetMode = targetMode;
    copyProcess.command = ["sh", "-c", 'cp -f "$1" "$2" && mv -f "$2" "$3"', "_", sourcePath, tempPath, destPath];
    copyProcess.running = true;
  }

  Process {
    id: copyProcess
    property string destPath: ""
    property string targetMode: "dark"

    stderr: SplitParser {
      splitMarker: ""
      onRead: data => {
        if (data.trim().length > 0)
          console.warn("WallpaperService copy stderr:", data.trim());
      }
    }

    onRunningChanged: {
      if (!running && destPath !== "") {
        const finishedPath = destPath;
        const finishedMode = targetMode;
        destPath = "";
        root.persistWallpaper(finishedPath, finishedMode);
        root.processQueuedWallpaper();
      }
    }
  }

  Process {
    id: cleanupProcess
    running: false

    stderr: SplitParser {
      splitMarker: ""
      onRead: data => {
        if (data.trim().length > 0)
          console.warn("WallpaperService cleanup stderr:", data.trim());
      }
    }
  }
}
