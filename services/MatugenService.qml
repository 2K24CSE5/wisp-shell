pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.configs

Singleton {
  id: root

  property string queuedPath: ""
  property string stdoutBuf: ""
  property string stderrBuf: ""
  property bool running: false

  function isMatugenActive() {
    return Config.paletteSource === "matugen";
  }

  function generateColors(imagePath) {
    if (!isMatugenActive())
      return;
    const cleanPath = Directory.expand(imagePath || Config.wallpaper);
    if (!cleanPath || !Directory.ready)
      return;
    if (matugenProcess.running) {
      queuedPath = cleanPath;
      return;
    }

    stdoutBuf = "";
    stderrBuf = "";
    running = true;
    matugenProcess.command = ["matugen", "image", cleanPath, "--source-color-index", "0", "--json", "hex"];
    matugenProcess.running = true;
  }

  function pick(colors, token, mode, fallback) {
    const entry = colors ? colors[token] : null;
    if (!entry)
      return fallback;
    if (typeof entry === "string")
      return entry;
    if (entry[mode] && typeof entry[mode].color === "string")
      return entry[mode].color;
    if (entry.default && typeof entry.default.color === "string")
      return entry.default.color;
    return fallback;
  }

  function mapPalette(colors, mode, fb) {
    return {
      background: pick(colors, "background", mode, pick(colors, "surface", mode, fb.background)),
      surface: pick(colors, "surface_container", mode, pick(colors, "surface", mode, fb.surface)),
      overlay: pick(colors, "surface_container_high", mode, pick(colors, "surface_variant", mode, fb.overlay)),
      muted: pick(colors, "outline", mode, pick(colors, "on_surface_variant", mode, fb.muted)),
      subtle: pick(colors, "outline_variant", mode, fb.subtle),
      text: pick(colors, "on_surface", mode, pick(colors, "on_background", mode, fb.text)),
      primary: pick(colors, "primary", mode, fb.primary),
      warning: pick(colors, "tertiary", mode, fb.warning),
      info: pick(colors, "secondary", mode, fb.info),
      error: pick(colors, "error", mode, fb.error)
    };
  }

  function applyJson(raw) {
    if (!isMatugenActive())
      return;
    try {
      const jsonStart = raw.indexOf("{");
      const jsonEnd = raw.lastIndexOf("}");
      if (jsonStart === -1 || jsonEnd < jsonStart) {
        console.warn("MatugenService: no JSON object found in Matugen output");
        return;
      }

      const parsed = JSON.parse(raw.slice(jsonStart, jsonEnd + 1));
      const colors = parsed.colors ? parsed.colors : parsed;
      const palettes = {
        dark: mapPalette(colors, "dark", Color.defaultPalette.dark),
        light: mapPalette(colors, "light", Color.defaultPalette.light)
      };

      const newJson = JSON.stringify(palettes, null, 2) + "\n";
      colorsWriter.reload();
      if (newJson !== colorsWriter.text()) {
        colorsWriter.setText(newJson);
      }
      Color.reloadColors();
    } catch (e) {
      console.warn("MatugenService: JSON parse error:", e);
    }
  }

  function finishRun() {
    if (stdoutBuf.trim() !== "") {
      applyJson(stdoutBuf);
    } else if (stderrBuf.trim() !== "") {
      console.warn("MatugenService: stderr:", stderrBuf.trim());
    }

    stdoutBuf = "";
    stderrBuf = "";
    running = false;

    if (queuedPath !== "") {
      const next = queuedPath;
      queuedPath = "";
      if (isMatugenActive()) {
        generateColors(next);
      }
    }
  }

  Connections {
    target: Config

    function onPaletteSourceChanged() {
      if (!root.isMatugenActive()) {
        root.queuedPath = "";
        return;
      }
      if (Config.wallpaper) {
        root.generateColors(Config.wallpaper);
      }
    }

    function onWallpaperChanged() {
      if (root.isMatugenActive() && Config.wallpaper) {
        root.generateColors(Config.wallpaper);
      }
    }
  }

  FileView {
    id: colorsWriter
    path: Directory.ready ? Qt.resolvedUrl(Directory.colorsFile) : ""
  }

  Process {
    id: matugenProcess
    running: false

    stdout: SplitParser {
      splitMarker: ""
      onRead: data => {
        root.stdoutBuf += data;
      }
    }

    stderr: SplitParser {
      splitMarker: ""
      onRead: data => {
        root.stderrBuf += data;
      }
    }

    onRunningChanged: {
      if (!running && root.running) {
        root.finishRun();
      }
    }
  }
}
