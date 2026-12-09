pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.configs
import qs.services

Singleton {
  id: root

  readonly property string currentWallpaper: Directory.toFileUrl(Config.wallpaper)

  property string queuedPath: ""
  property string displayedSource: ""
  property string stagedSource: ""
  property bool transitionActive: false
  property real incomingScale: 1.0
  property real incomingOpacity: 0.0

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

  Component.onCompleted: {
    if (currentWallpaper)
      syncSource(currentWallpaper);
  }

  function persistWallpaper(destPath) {
    if (!destPath)
      return;
    if (Config.wallpaper !== destPath) {
      Config.saveSettings({
        wallpaper: destPath
      });
    }
    if (Directory.cacheDir) {
      cleanupProcess.command = ["find", Directory.cacheDir, "-maxdepth", "1", "-type", "f", "-name", "wallpaper-*", "!", "-path", destPath, "-delete"];
      cleanupProcess.running = true;
    }
    MatugenService.generateColors(destPath);
  }

  function processQueuedWallpaper() {
    if (queuedPath === "")
      return;
    const next = queuedPath;
    queuedPath = "";
    setWallpaper(next);
  }

  function setWallpaper(path) {
    const sourcePath = Directory.expand(path);
    if (!sourcePath || !Directory.ready || !Directory.cacheDir)
      return;
    if (copyProcess.running) {
      queuedPath = sourcePath;
      return;
    }

    if (sourcePath === Config.wallpaper)
      return;

    const fileName = sourcePath.split("/").pop();
    const dotIndex = fileName.lastIndexOf(".");
    const ext = dotIndex !== -1 ? fileName.slice(dotIndex) : "";
    const stamp = Date.now();
    const destPath = `${Directory.cacheDir}/wallpaper-${stamp}${ext}`;
    const tempPath = `${Directory.cacheDir}/.wallpaper.tmp-${stamp}${ext}`;

    copyProcess.destPath = destPath;
    copyProcess.command = ["sh", "-c", 'cp -f "$1" "$2" && mv -f "$2" "$3"', "_", sourcePath, tempPath, destPath];
    copyProcess.running = true;
  }

  Process {
    id: copyProcess
    property string destPath: ""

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
        destPath = "";
        root.persistWallpaper(finishedPath);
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
