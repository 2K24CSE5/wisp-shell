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
  property string sourceColorsBuf: ""
  property var sourceColors: []
  property bool running: false

  function isMatugenActive() {
    return Config.paletteSource === "matugen";
  }

  function fetchSourceColors(imagePath) {
    if (!isMatugenActive())
      return;
    const cleanPath = Directory.expand(imagePath || Config.wallpaper);
    if (!cleanPath || !Directory.ready || sourceColorsProcess.running)
      return;
    sourceColorsBuf = "";
    sourceColorsProcess.command = ["matugen", "image", cleanPath, "--show-source-colors"];
    sourceColorsProcess.running = true;
  }

  function parseSourceColors(raw) {
    const cleaned = String(raw || "").replace(/\x1b\[[0-9;]*m/g, "");
    const matches = cleaned.match(/#[0-9a-fA-F]{6}/g);
    if (!matches || matches.length === 0)
      return;
    const unique = [];
    for (let i = 0; i < matches.length && unique.length < 5; i++) {
      const hex = matches[i].toLowerCase();
      if (unique.indexOf(hex) === -1)
        unique.push(hex);
    }
    if (unique.length > 0)
      sourceColors = unique;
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

    fetchSourceColors(cleanPath);
    stdoutBuf = "";
    stderrBuf = "";
    running = true;
    matugenProcess.command = ["matugen", "image", cleanPath, "--source-color-index", String(Config.paletteSourceColorIndex), "--type", Config.paletteScheme, "--json", "hex"];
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
        dark: mapPalette(colors, "dark", Theme.defaultPalette.dark),
        light: mapPalette(colors, "light", Theme.defaultPalette.light)
      };

      const newJson = JSON.stringify(palettes, null, 2) + "\n";
      colorsWriter.reload();
      if (newJson !== colorsWriter.text()) {
        colorsWriter.setText(newJson);
      }
      Theme.reloadColors();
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

    function onPaletteSchemeChanged() {
      if (root.isMatugenActive() && Config.wallpaper) {
        root.generateColors(Config.wallpaper);
      }
    }

    function onPaletteSourceColorIndexChanged() {
      if (root.isMatugenActive() && Config.wallpaper) {
        root.generateColors(Config.wallpaper);
      }
    }

    function onWallpaperChanged() {
      if (root.isMatugenActive() && Config.wallpaper) {
        root.generateColors(Config.wallpaper);
      }
    }
  }

  Component.onCompleted: {
    if (Directory.ready && root.isMatugenActive() && Config.wallpaper)
      root.fetchSourceColors(Config.wallpaper);
  }

  Connections {
    target: Directory
    function onReadyChanged() {
      if (Directory.ready && root.isMatugenActive() && Config.wallpaper)
        root.fetchSourceColors(Config.wallpaper);
    }
  }

  Process {
    id: sourceColorsProcess
    running: false

    stdout: SplitParser {
      splitMarker: ""
      onRead: data => {
        root.sourceColorsBuf += data;
      }
    }

    onRunningChanged: {
      if (!running) {
        root.parseSourceColors(root.sourceColorsBuf);
        root.sourceColorsBuf = "";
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
