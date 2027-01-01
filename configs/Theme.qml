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
      sheer:   { backdrop: 0.30, surface: 0.32, overlay: 0.46, hover: 0.20, accent: 0.94, tint: 0.14, offset: 1.0, noise: 0.0,   saturation: 1.65 },
      crystal: { backdrop: 0.40, surface: 0.30, overlay: 0.44, hover: 0.19, accent: 0.92, tint: 0.15, offset: 1.2, noise: 0.0,   saturation: 1.60 },
      glaze:   { backdrop: 0.52, surface: 0.29, overlay: 0.42, hover: 0.18, accent: 0.90, tint: 0.15, offset: 2.0, noise: 0.008, saturation: 1.45 },
      frosted: { backdrop: 0.64, surface: 0.28, overlay: 0.40, hover: 0.16, accent: 0.88, tint: 0.16, offset: 2.5, noise: 0.015, saturation: 1.35 },
      cloud:   { backdrop: 0.70, surface: 0.26, overlay: 0.38, hover: 0.15, accent: 0.89, tint: 0.16, offset: 4.5, noise: 0.005, saturation: 1.20 },
      mist:    { backdrop: 0.72, surface: 0.23, overlay: 0.35, hover: 0.14, accent: 0.92, tint: 0.17, offset: 2.0, noise: 0.025, saturation: 0.88 },
      soft:    { backdrop: 0.74, surface: 0.24, overlay: 0.36, hover: 0.14, accent: 0.90, tint: 0.16, offset: 4.0, noise: 0.008, saturation: 1.15 },
      velvet:  { backdrop: 0.80, surface: 0.22, overlay: 0.34, hover: 0.13, accent: 0.93, tint: 0.17, offset: 3.0, noise: 0.02,  saturation: 1.00 },
      matte:   { backdrop: 0.86, surface: 0.20, overlay: 0.32, hover: 0.12, accent: 0.95, tint: 0.18, offset: 2.0, noise: 0.03,  saturation: 0.85 },
      dense:   { backdrop: 0.92, surface: 0.18, overlay: 0.30, hover: 0.11, accent: 0.96, tint: 0.18, offset: 1.5, noise: 0.035, saturation: 0.75 }
    })
  readonly property var activeBlur: blurPresets[Config.blurStyle] || blurPresets.frosted

  function withAlpha(col, a) {
    const c = Qt.color(col);
    return Qt.rgba(c.r, c.g, c.b, a);
  }

  readonly property color glassSurfaceBase: isDarkMode ? Qt.lighter(activeScheme.surface, 2.0) : Qt.darker(activeScheme.surface, 1.11)
  property color glassSurface: withAlpha(glassSurfaceBase, Math.min(1, activeBlur.surface + (isDarkMode ? 0.14 : 0.16)))
  readonly property color glassOverlayBase: isDarkMode ? Qt.lighter(activeScheme.overlay, 2.2) : Qt.darker(activeScheme.overlay, 1.15)
  property color glassOverlay: withAlpha(glassOverlayBase, Math.min(1, activeBlur.overlay + (isDarkMode ? 0.0 : 0.08)))
  property color glassPrimary: withAlpha(activeScheme.primary, activeBlur.accent)

  property color background: activeScheme.background
  property color backdrop: Config.blurEnabled ? withAlpha(activeScheme.background, activeBlur.backdrop) : activeScheme.background
  property color surface: activeScheme.surface
  property color surfaceBackdrop: Config.blurEnabled ? withAlpha(glassSurfaceBase, Math.min(1, activeBlur.surface + (isDarkMode ? 0.0 : 0.06))) : activeScheme.surface
  property color overlay: activeScheme.overlay
  property color overlayBackdrop: Config.blurEnabled ? withAlpha(glassOverlayBase, Math.min(1, activeBlur.overlay + (isDarkMode ? 0.0 : 0.08))) : activeScheme.overlay
  property color muted: activeScheme.muted
  property color subtle: activeScheme.subtle
  property color text: activeScheme.text
  property color primary: activeScheme.primary
  property color primaryBackdrop: Config.blurEnabled ? withAlpha(activeScheme.primary, activeBlur.accent) : activeScheme.primary
  readonly property color primaryTint: Qt.rgba(primary.r, primary.g, primary.b, Config.blurEnabled ? activeBlur.tint : 0.16)
  readonly property color mutedTint: Qt.rgba(muted.r, muted.g, muted.b, Config.blurEnabled ? activeBlur.tint : 0.16)
  property color subtleTint: withAlpha(activeScheme.text, Config.blurEnabled ? activeBlur.hover : 0.06)
  property color warning: activeScheme.warning
  property color warningBackdrop: Config.blurEnabled ? withAlpha(activeScheme.warning, activeBlur.accent) : activeScheme.warning
  property color info: activeScheme.info
  property color infoBackdrop: Config.blurEnabled ? withAlpha(activeScheme.info, activeBlur.accent) : activeScheme.info
  property color error: activeScheme.error
  property color errorBackdrop: Config.blurEnabled ? withAlpha(activeScheme.error, activeBlur.accent) : activeScheme.error

  Behavior on background {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on glassSurface {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on glassOverlay {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on glassPrimary {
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
