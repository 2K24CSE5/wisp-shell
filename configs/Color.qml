pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.configs

Singleton {
  id: root

  readonly property var paletteKeys: ["background", "surface", "overlay", "muted", "subtle", "text", "primary", "secondary", "tertiary", "warning", "info", "error"]

  readonly property var defaultPalette: ({
      dark: {
        background: "#0e1513",
        surface: "#1b211f",
        overlay: "#252b29",
        muted: "#89938f",
        subtle: "#3f4946",
        text: "#dee4e0",
        primary: "#84d6c2",
        secondary: "#b1ccc4",
        tertiary: "#aacbe4",
        warning: "#aacbe4",
        info: "#b1ccc4",
        error: "#ffb4ab"
      },
      light: {
        background: "#f5fbf7",
        surface: "#e9efec",
        overlay: "#e3eae6",
        muted: "#6f7976",
        subtle: "#bfc9c4",
        text: "#171d1b",
        primary: "#066b5b",
        secondary: "#4a635d",
        tertiary: "#436278",
        warning: "#436278",
        info: "#4a635d",
        error: "#ba1a1a"
      }
    })

  property var colorsData: defaultPalette
  property string queuedScheme: ""
  property bool hasInitializedColors: false

  readonly property var activeScheme: {
    const scheme = Config.isDark ? colorsData.dark : colorsData.light;
    const fallback = Config.isDark ? defaultPalette.dark : defaultPalette.light;
    return scheme || fallback;
  }

  property color background: activeScheme.background
  property color surface: activeScheme.surface
  property color overlay: activeScheme.overlay
  property color muted: activeScheme.muted
  property color subtle: activeScheme.subtle
  property color text: activeScheme.text
  property color primary: activeScheme.primary
  property color secondary: activeScheme.secondary
  property color tertiary: activeScheme.tertiary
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
  Behavior on secondary {
    ColorAnimation {
      duration: Motion.durationMedium
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveEffects
    }
  }
  Behavior on tertiary {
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

  function hasValidFileViewPath(view) {
    return Boolean(Directory.ready && view && view.path && view.path.toString().length > 0);
  }

  function writeColorsContent(content) {
    if (!hasValidFileViewPath(colorsFile))
      return;
    colorsFile.setText(content);
  }

  function runColorSchemeCommand(scheme) {
    colorSchemeProc.command = ["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", scheme];
    colorSchemeProc.running = true;
  }

  function syncSystemColorScheme() {
    const scheme = Config.isDark ? "prefer-dark" : "prefer-light";
    if (colorSchemeProc.running) {
      queuedScheme = scheme;
      return;
    }
    queuedScheme = "";
    runColorSchemeCommand(scheme);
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
    if (hasValidFileViewPath(colorsFile)) {
      writeColorsContent(JSON.stringify(normalized, null, 2) + "\n");
    }
  }

  function loadColorsFromJson() {
    if (!hasValidFileViewPath(colorsFile))
      return;
    const raw = colorsFile.text().trim();
    if (!raw) {
      if (!hasInitializedColors) {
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
    if (!Directory.ready)
      return;
    if (!hasValidFileViewPath(colorsFile))
      return;
    colorsFile.reload();
  }

  function initWhenReady() {
    if (!hasValidFileViewPath(colorsFile))
      return;
    colorsFile.reload();
    if (!hasInitializedColors && !colorsFile.text().trim()) {
      saveColors(defaultPalette);
    }
    syncSystemColorScheme();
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

  Connections {
    target: Config
    function onIsDarkChanged() {
      root.syncSystemColorScheme();
    }
  }

  Process {
    id: colorSchemeProc
    running: false

    stderr: SplitParser {
      splitMarker: ""
      onRead: data => {
        const msg = data.trim();
        if (msg.length > 0)
          console.warn("Color gsettings stderr:", msg);
      }
    }

    onRunningChanged: {
      if (!running && root.queuedScheme !== "") {
        const next = root.queuedScheme;
        root.queuedScheme = "";
        root.runColorSchemeCommand(next);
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
