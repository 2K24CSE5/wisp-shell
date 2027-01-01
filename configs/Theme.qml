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

  readonly property var blurPresets: ({
      frosted: { backdrop: 0.64, surface: 0.28, overlay: 0.40, hover: 0.16, accent: 0.88, tint: 0.16, offset: 2.5, noise: 0.015, saturation: 1.35 },
      crystal: { backdrop: 0.40, surface: 0.30, overlay: 0.44, hover: 0.19, accent: 0.92, tint: 0.15, offset: 1.2, noise: 0.0,   saturation: 1.60 },
      soft:    { backdrop: 0.74, surface: 0.24, overlay: 0.36, hover: 0.14, accent: 0.90, tint: 0.16, offset: 4.0, noise: 0.008, saturation: 1.15 },
      matte:   { backdrop: 0.86, surface: 0.20, overlay: 0.32, hover: 0.12, accent: 0.95, tint: 0.18, offset: 2.0, noise: 0.03,  saturation: 0.85 }
    })
  readonly property var activeBlur: blurPresets[Config.blurStyle] || blurPresets.frosted

  readonly property color glassSurfaceBase: isDarkMode ? Qt.lighter(surface, 2.0) : Qt.darker(surface, 1.06)
  readonly property color glassSurface: Qt.rgba(glassSurfaceBase.r, glassSurfaceBase.g, glassSurfaceBase.b, Math.min(1, activeBlur.surface + 0.14))
  readonly property color glassOverlayBase: isDarkMode ? Qt.lighter(overlay, 2.2) : Qt.darker(overlay, 1.08)
  readonly property color glassOverlay: Qt.rgba(glassOverlayBase.r, glassOverlayBase.g, glassOverlayBase.b, activeBlur.overlay)
  readonly property color glassPrimary: Qt.rgba(primary.r, primary.g, primary.b, activeBlur.accent)

  property color background: activeScheme.background
  property color backdrop: Config.blurEnabled ? Qt.rgba(background.r, background.g, background.b, activeBlur.backdrop) : background
  property color surface: activeScheme.surface
  property color surfaceBackdrop: Config.blurEnabled ? Qt.rgba(glassSurfaceBase.r, glassSurfaceBase.g, glassSurfaceBase.b, activeBlur.surface) : surface
  property color overlay: activeScheme.overlay
  property color overlayBackdrop: Config.blurEnabled ? Qt.rgba(glassOverlayBase.r, glassOverlayBase.g, glassOverlayBase.b, activeBlur.overlay) : overlay
  property color muted: activeScheme.muted
  property color subtle: activeScheme.subtle
  property color text: activeScheme.text
  property color primary: activeScheme.primary
  property color primaryBackdrop: Config.blurEnabled ? Qt.rgba(primary.r, primary.g, primary.b, activeBlur.accent) : primary
  readonly property color primaryTint: Qt.rgba(primary.r, primary.g, primary.b, Config.blurEnabled ? activeBlur.tint : 0.16)
  readonly property color mutedTint: Qt.rgba(muted.r, muted.g, muted.b, Config.blurEnabled ? activeBlur.tint : 0.16)
  property color subtleTint: Qt.rgba(text.r, text.g, text.b, Config.blurEnabled ? activeBlur.hover : 0.06)
  property color warning: activeScheme.warning
  property color warningBackdrop: Config.blurEnabled ? Qt.rgba(warning.r, warning.g, warning.b, activeBlur.accent) : warning
  property color info: activeScheme.info
  property color infoBackdrop: Config.blurEnabled ? Qt.rgba(info.r, info.g, info.b, activeBlur.accent) : info
  property color error: activeScheme.error
  property color errorBackdrop: Config.blurEnabled ? Qt.rgba(error.r, error.g, error.b, activeBlur.accent) : error

  Behavior on background {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on backdrop {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on surfaceBackdrop {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on overlayBackdrop {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on primaryBackdrop {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on subtleTint {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on warningBackdrop {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on infoBackdrop {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on errorBackdrop {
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
