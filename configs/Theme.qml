pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.configs

Singleton {
  id: root

  readonly property var paletteKeys: Palettes.keys
  readonly property var defaultPalette: Palettes.defaultPalette

  property var colorsData: defaultPalette
  property bool hasInitializedColors: false

  readonly property bool isDarkMode: Config.paletteMode !== "light"
  readonly property bool useDynamicColors: Config.paletteSource === "matugen"

  function schemeFor(mode: string): var {
    const resolvedMode = mode === "light" ? "light" : "dark";
    const fallback = defaultPalette[resolvedMode];
    if (Config.paletteSource === "matugen")
      return colorsData[resolvedMode] || fallback;
    if (Config.paletteSource === "custom") {
      const overrides = (Config.paletteCustom && typeof Config.paletteCustom === "object" && Config.paletteCustom[resolvedMode]) ? Config.paletteCustom[resolvedMode] : {};
      return Object.assign({}, fallback, overrides);
    }
    const preset = Palettes.schemes[Config.palettePreset] || defaultPalette;
    const base = preset[resolvedMode] || fallback;
    if (Config.paletteAccent && /^#[0-9a-fA-F]{6}$/.test(Config.paletteAccent)) {
      return Object.assign({}, base, {
        primary: Config.paletteAccent.toLowerCase()
      });
    }
    return base;
  }

  readonly property var activeScheme: schemeFor(isDarkMode ? "dark" : "light")

  property color background: activeScheme.background
  property color surface: activeScheme.surface
  property color overlay: activeScheme.overlay
  property color muted: activeScheme.muted
  property color subtle: activeScheme.subtle
  property color text: activeScheme.text
  property color primary: activeScheme.primary
  readonly property color primaryTint: Qt.rgba(primary.r, primary.g, primary.b, 0.16)
  readonly property color mutedTint: Qt.rgba(muted.r, muted.g, muted.b, 0.16)
  readonly property color subtleTint: Qt.rgba(text.r, text.g, text.b, 0.06)
  property color warning: activeScheme.warning
  property color info: activeScheme.info
  property color error: activeScheme.error

  Behavior on background {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on surface {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on overlay {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on muted {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on subtle {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on text {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on primary {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on warning {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on info {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on error {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }

  readonly property string colorsFileUrl: (Directory.ready && Directory.colorsFile) ? Directory.toFileUrl(Directory.colorsFile) : ""

  function writeColorsContent(content) {
    if (!Directory.hasValidFileViewPath(colorsFile))
      return;
    colorsFile.setText(content);
  }

  function normalizeScheme(rawScheme, fallbackScheme) {
    const src = (rawScheme && typeof rawScheme === "object") ? rawScheme : {};
    const out = {};
    for (let i = 0; i < paletteKeys.length; i++) {
      const key = paletteKeys[i];
      out[key] = typeof src[key] === "string" ? src[key] : fallbackScheme[key];
    }
    return out;
  }

  function normalizeColors(rawObj) {
    const src = (rawObj && typeof rawObj === "object") ? rawObj : {};
    return {
      dark: normalizeScheme(src.dark, defaultPalette.dark),
      light: normalizeScheme(src.light, defaultPalette.light)
    };
  }

  function saveColors(nextColors) {
    const normalized = normalizeColors(nextColors || colorsData);
    colorsData = normalized;
    hasInitializedColors = true;
    if (Directory.hasValidFileViewPath(colorsFile)) {
      writeColorsContent(JSON.stringify(normalized, null, 2) + "\n");
    }
  }

  function loadColorsFromJson() {
    if (!Directory.hasValidFileViewPath(colorsFile))
      return;
    const raw = colorsFile.text().trim();
    if (!raw) {
      if (!hasInitializedColors) {
        hasInitializedColors = true;
        saveColors(defaultPalette);
      } else {
        colorsData = defaultPalette;
      }
      return;
    }

    hasInitializedColors = true;
    try {
      colorsData = normalizeColors(JSON.parse(raw));
    } catch (e) {
      console.warn("Color: invalid colors.json, using defaults:", e);
      colorsData = defaultPalette;
    }
  }

  function reloadColors() {
    if (!Directory.hasValidFileViewPath(colorsFile))
      return;
    colorsFile.reload();
  }

  function initWhenReady() {
    if (!Directory.hasValidFileViewPath(colorsFile))
      return;
    colorsFile.reload();
  }

  Component.onCompleted: {
    initWhenReady();
  }

  Connections {
    target: Directory
    function onReadyChanged() {
      if (Directory.ready) {
        root.initWhenReady();
      }
    }
  }

  FileView {
    id: colorsFile
    path: root.colorsFileUrl
    watchChanges: true
    onLoaded: root.loadColorsFromJson()
    onFileChanged: root.reloadColors()
  }
}
