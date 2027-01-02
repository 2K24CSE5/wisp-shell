pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.configs

Singleton {
  id: root

  readonly property string colorScheme: Theme.isDarkMode ? "prefer-dark" : "prefer-light"
  readonly property string gtkThemeName: Theme.isDarkMode ? "adw-gtk3-dark" : "adw-gtk3"
  readonly property int preferDarkInt: Theme.isDarkMode ? 1 : 0

  readonly property var activeScheme: Theme.activeScheme
  readonly property var lightScheme: Theme.schemeFor("light")
  readonly property var darkScheme: Theme.schemeFor("dark")

  readonly property string templatesDir: Directory.shellDir + "/templates"
  readonly property bool templatesLoaded: firefoxTpl.text().length > 0 && firefoxContentTpl.text().length > 0 && ghosttyTpl.text().length > 0 && gtk3Tpl.text().length > 0 && gtk4Tpl.text().length > 0 && neovimTpl.text().length > 0 && qtTpl.text().length > 0 && starshipTpl.text().length > 0 && vesktopTpl.text().length > 0 && vscodeTpl.text().length > 0

  property string lastSignature: ""
  property string lastVscodeThemeContentSig: ""
  property string lastVscodeActiveTheme: ""
  property bool pendingSync: false

  property bool firefoxAvailable: true
  property bool ghosttyAvailable: true
  property bool gtkAvailable: true
  property bool neovimAvailable: true
  property bool qtAvailable: true
  property bool starshipAvailable: true
  property bool vesktopAvailable: true
  property bool vscodeAvailable: true
  property bool lastWantGtkFont: false
  property bool lastWantQtFont: false
  property string lastCursorSig: ""
  property string lastCursorThemeSig: ""
  property string pendingCursorThemeSig: ""
  property bool pendingCursorSync: false
  property int cursorRevision: 0
  property int cursorPreviewRevision: 0
  property var installedCursors: []
  readonly property string activeCursorXTheme: Config.cursorTheme === "wisp-cursor"
    ? ("wisp-cursor-" + (String(Config.cursorStyle || "minimal").trim() || "minimal"))
    : (String(Config.cursorTheme || "wisp-cursor").trim() || "wisp-cursor")

  function mixHex(a: string, b: string, t: real): string {
    const parse = hex => {
      const h = String(hex || "").replace(/^#/, "");
      if (h.length !== 6)
        return [0, 0, 0];
      return [
        parseInt(h.slice(0, 2), 16),
        parseInt(h.slice(2, 4), 16),
        parseInt(h.slice(4, 6), 16)
      ];
    };
    const c1 = parse(a);
    const c2 = parse(b);
    const ch = i => Math.max(0, Math.min(255, Math.round(c1[i] + (c2[i] - c1[i]) * t))).toString(16).padStart(2, "0");
    return "#" + ch(0) + ch(1) + ch(2);
  }

  function withDerivedTokens(scheme) {
    if (!scheme)
      return scheme;
    return Object.assign({}, scheme, {
      orange: mixHex(scheme.error, scheme.warning, 0.5),
      cyan: mixHex(scheme.primary, scheme.info, 0.5),
      violet: mixHex(scheme.info, scheme.error, 0.5),
      sage: mixHex(scheme.primary, scheme.warning, 0.45)
    });
  }

  function renderTemplate(tpl: string, active, light, dark): string {
    if (!tpl)
      return "";
    const a = withDerivedTokens(active);
    const l = withDerivedTokens(light);
    const d = withDerivedTokens(dark);
    return tpl.replace(/\{\{([a-zA-Z0-9_.]+)\}\}/g, (match, key) => {
      if (key.startsWith("hex.")) {
        const token = key.slice(4);
        return (a && a[token] !== undefined) ? String(a[token]).replace(/^#/, "") : match;
      }
      if (key.startsWith("light.")) {
        const token = key.slice(6);
        return (l && l[token] !== undefined) ? String(l[token]) : match;
      }
      if (key.startsWith("dark.")) {
        const token = key.slice(5);
        return (d && d[token] !== undefined) ? String(d[token]) : match;
      }
      return (a && a[key] !== undefined) ? String(a[key]) : match;
    });
  }

  function syncAll(): void {
    if (!Directory.ready || !root.templatesLoaded || !root.activeScheme || !root.lightScheme || !root.darkScheme)
      return;

    const wantAll = Config.themeAppsEnabled;
    const wantFirefox = wantAll && root.firefoxAvailable && Config.themeFirefox;
    const wantGhostty = wantAll && root.ghosttyAvailable && Config.themeGhostty;
    const wantGtk = wantAll && root.gtkAvailable && Config.themeGtk;
    const wantNeovim = wantAll && root.neovimAvailable && Config.themeNeovim;
    const wantQt = wantAll && root.qtAvailable && Config.themeQt;
    const wantStarship = wantAll && root.starshipAvailable && Config.themeStarship;
    const wantVesktop = wantAll && root.vesktopAvailable && Config.themeVesktop;
    const wantVscode = wantAll && root.vscodeAvailable && Config.themeVscode;

    const firefoxOut = wantFirefox ? renderTemplate(firefoxTpl.text(), root.activeScheme, root.lightScheme, root.darkScheme) : "";
    const firefoxContentOut = wantFirefox ? renderTemplate(firefoxContentTpl.text(), root.activeScheme, root.lightScheme, root.darkScheme) : "";
    const ghosttyOut = wantGhostty ? renderTemplate(ghosttyTpl.text(), root.activeScheme, root.lightScheme, root.darkScheme) : "";
    const gtk3Out = wantGtk ? renderTemplate(gtk3Tpl.text(), root.activeScheme, root.lightScheme, root.darkScheme) : "";
    const gtk4Out = wantGtk ? renderTemplate(gtk4Tpl.text(), root.activeScheme, root.lightScheme, root.darkScheme) : "";
    const neovimOut = wantNeovim ? renderTemplate(neovimTpl.text(), root.activeScheme, root.lightScheme, root.darkScheme) : "";
    const qtOut = wantQt ? renderTemplate(qtTpl.text(), root.activeScheme, root.lightScheme, root.darkScheme) : "";
    const starshipOut = wantStarship ? renderTemplate(starshipTpl.text(), root.activeScheme, root.lightScheme, root.darkScheme) : "";
    const vesktopOut = wantVesktop ? renderTemplate(vesktopTpl.text(), root.activeScheme, root.lightScheme, root.darkScheme) : "";
    const vscodeActiveTheme = Theme.isDarkMode ? "Wisp Dark" : "Wisp Light";
    const vscodeDarkOut = wantVscode ? renderTemplate(vscodeTpl.text(), root.darkScheme, root.lightScheme, root.darkScheme).replace('"name": "Wisp"', '"name": "Wisp Dark"') : "";
    const vscodeLightOut = wantVscode ? renderTemplate(vscodeTpl.text(), root.lightScheme, root.lightScheme, root.darkScheme).replace('"name": "Wisp"', '"name": "Wisp Light"') : "";
    const vscodeThemeContentSig = wantVscode ? (vscodeDarkOut + "|" + vscodeLightOut) : "";
    const flags = [
      wantFirefox ? "1" : "0",
      wantGhostty ? "1" : "0",
      wantGtk ? "1" : "0",
      wantNeovim ? "1" : "0",
      wantQt ? "1" : "0",
      wantStarship ? "1" : "0",
      wantVesktop ? "1" : "0",
      wantVscode ? "1" : "0"
    ].join("");
    const signature = flags + "|" + root.colorScheme + "|" + firefoxOut + "|" + firefoxContentOut + "|" + ghosttyOut + "|" + gtk3Out + "|" + gtk4Out + "|" + neovimOut + "|" + qtOut + "|" + starshipOut + "|" + vesktopOut + "|" + vscodeThemeContentSig;

    if (signature === root.lastSignature)
      return;

    if (syncProc.running) {
      root.pendingSync = true;
      return;
    }

    const writeVscodeFiles = wantVscode && (vscodeThemeContentSig !== root.lastVscodeThemeContentSig);
    const updateVscodeMode = wantVscode && (vscodeActiveTheme !== root.lastVscodeActiveTheme);
    root.pendingSync = false;
    root.lastSignature = signature;
    root.lastVscodeThemeContentSig = vscodeThemeContentSig;
    root.lastVscodeActiveTheme = wantVscode ? vscodeActiveTheme : "";
    if (wantGtk && !root.lastWantGtkFont)
      SettingsService.syncGtkFont(Config.textFont);
    if (wantQt && !root.lastWantQtFont)
      SettingsService.syncQtFont(Config.textFont);
    root.lastWantGtkFont = wantGtk;
    root.lastWantQtFont = wantQt;
    root.syncCursor();

    const ghosttyThemesDir = Directory.expand(Directory.ghosttyDir + "/themes");
    const ghosttyThemePath = Directory.expand(Directory.ghosttyThemeFile);
    const ghosttyConfigPath = Directory.expand(Directory.ghosttyConfigFile);
    const gtk3Dir = Directory.expand(Directory.gtk3Dir);
    const gtk4Dir = Directory.expand(Directory.gtk4Dir);
    const nvimColorsDir = Directory.expand(Directory.nvimColorsDir);
    const nvimPluginDir = Directory.expand(Directory.nvimPluginDir);
    const nvimThemePath = Directory.expand(Directory.nvimThemeFile);
    const nvimLoaderPath = Directory.expand(Directory.nvimLoaderFile);
    const nvimLegacyThemePath = Directory.expand(Directory.nvimLegacyThemeFile);
    const nvimLoaderLua = [
      'local colors_dir = vim.fn.stdpath("config") .. "/colors"',
      'local theme_file = colors_dir .. "/wisp.lua"',
      'local uv = vim.uv or vim.loop',
      'local applying = false',
      'local function apply_wisp()',
      '  if applying or not uv.fs_stat(theme_file) then return end',
      '  applying = true',
      '  pcall(dofile, theme_file)',
      '  applying = false',
      'end',
      'apply_wisp()',
      'vim.schedule(apply_wisp)',
      'local augroup = vim.api.nvim_create_augroup("WispTheme", { clear = true })',
      'vim.api.nvim_create_autocmd("ColorScheme", { group = augroup, callback = apply_wisp })',
      'if not _G._wisp_theme_watcher then',
      '  local watcher = uv.new_fs_event()',
      '  if watcher then',
      '    watcher:start(colors_dir, {}, vim.schedule_wrap(function(_, filename)',
      '      if filename == "wisp.lua" then apply_wisp() end',
      '    end))',
      '    _G._wisp_theme_watcher = watcher',
      '  end',
      'end'
    ].join("\n") + "\n";
    const qt5ColorsDir = Directory.expand(Directory.qt5ColorsDir);
    const qt6ColorsDir = Directory.expand(Directory.qt6ColorsDir);
    const qt5ConfigPath = Directory.expand(Directory.qt5ConfigFile);
    const qt6ConfigPath = Directory.expand(Directory.qt6ConfigFile);
    const starshipConfigPath = Directory.expand(Directory.starshipConfigFile);
    const vesktopThemesDir = Directory.expand(Directory.vesktopThemesDir);
    const vesktopNativeThemesDir = Directory.expand(Directory.vesktopNativeThemesDir);
    const vencordThemesDir = Directory.expand(Directory.vencordThemesDir);
    const vscodeExtPaths = Directory.vscodeExtensionDirs.map(p => Directory.expand(p)).join("\n");
    const vscodeSettingsPaths = Directory.vscodeSettingsFiles.map(p => Directory.expand(p)).join("\n");
    const vscodePkgJson = JSON.stringify({
      name: "wisp-theme",
      displayName: "Wisp",
      description: "Dynamic Wisp shell color theme",
      version: "1.0.0",
      publisher: "wisp",
      engines: { vscode: "^1.70.0" },
      categories: ["Themes"],
      contributes: {
        themes: [
          {
            label: "Wisp Dark",
            uiTheme: "vs-dark",
            path: "./themes/wisp-dark.json"
          },
          {
            label: "Wisp Light",
            uiTheme: "vs",
            path: "./themes/wisp-light.json"
          }
        ]
      }
    }, null, 2) + "\n";
    const gtk3Ini = "[Settings]\ngtk-theme-name = " + root.gtkThemeName + "\ngtk-application-prefer-dark-theme = " + root.preferDarkInt + "\n";
    const gtk4Ini = "[Settings]\ngtk-application-prefer-dark-theme = " + root.preferDarkInt + "\n";

    const cmds = [];
    const args = [];
    const arg = value => {
      args.push(value);
      return '"${' + args.length + '}"';
    };

    if (root.firefoxAvailable) {
      const ffRoots = Directory.firefoxProfileRoots.map(p => Directory.expand(p)).join("\n");
      const ffRootsArg = arg(ffRoots);
      if (wantFirefox) {
        const ffOutArg = arg(firefoxOut);
        const ffContentOutArg = arg(firefoxContentOut);
        cmds.push(
          "printf \"%s\\n\" " + ffRootsArg + " | while IFS= read -r r; do [ -d \"$r\" ] || continue; if [ -f \"$r/profiles.ini\" ]; then paths=\"$(sed -n 's/^Path=//p' \"$r/profiles.ini\")\"; else paths=\"\"; fi; (if [ -n \"$paths\" ]; then printf \"%s\\n\" \"$paths\" | while IFS= read -r p; do case \"$p\" in /*) printf \"%s\\n\" \"$p\" ;; *) printf \"%s/%s\\n\" \"$r\" \"$p\" ;; esac; done; else for d in \"$r\"/*.default*; do printf \"%s\\n\" \"$d\"; done; fi) | while IFS= read -r prof; do [ -d \"$prof\" ] || continue; mkdir -p \"$prof/chrome\" && printf \"%s\" " + ffOutArg + " > \"$prof/chrome/wisp.css.tmp\" && mv -f \"$prof/chrome/wisp.css.tmp\" \"$prof/chrome/wisp.css\" && printf \"%s\" " + ffContentOutArg + " > \"$prof/chrome/wisp-content.css.tmp\" && mv -f \"$prof/chrome/wisp-content.css.tmp\" \"$prof/chrome/wisp-content.css\" && (grep -q \"wisp\\.css\" \"$prof/chrome/userChrome.css\" 2>/dev/null || printf \"\\n@import url(\\\"wisp.css\\\");\\n\" >> \"$prof/chrome/userChrome.css\") && (grep -q \"wisp-content\\.css\" \"$prof/chrome/userContent.css\" 2>/dev/null || printf \"\\n@import url(\\\"wisp-content.css\\\");\\n\" >> \"$prof/chrome/userContent.css\") && (grep -q \"toolkit\\.legacyUserProfileCustomizations\\.stylesheets\" \"$prof/user.js\" 2>/dev/null || printf \"\\nuser_pref(\\\"toolkit.legacyUserProfileCustomizations.stylesheets\\\", true);\\n\" >> \"$prof/user.js\"); done; done"
        );
      } else {
        cmds.push(
          "printf \"%s\\n\" " + ffRootsArg + " | while IFS= read -r r; do [ -d \"$r\" ] || continue; if [ -f \"$r/profiles.ini\" ]; then paths=\"$(sed -n 's/^Path=//p' \"$r/profiles.ini\")\"; else paths=\"\"; fi; (if [ -n \"$paths\" ]; then printf \"%s\\n\" \"$paths\" | while IFS= read -r p; do case \"$p\" in /*) printf \"%s\\n\" \"$p\" ;; *) printf \"%s/%s\\n\" \"$r\" \"$p\" ;; esac; done; else for d in \"$r\"/*.default*; do printf \"%s\\n\" \"$d\"; done; fi) | while IFS= read -r prof; do [ -d \"$prof\" ] || continue; rm -f \"$prof/chrome/wisp.css\" \"$prof/chrome/wisp-content.css\"; for f in userChrome.css userContent.css; do if [ -f \"$prof/chrome/$f\" ]; then sed -i \"/wisp\\(-content\\)\\?\\.css/d\" \"$prof/chrome/$f\"; [ -s \"$prof/chrome/$f\" ] || rm -f \"$prof/chrome/$f\"; fi; done; done; done"
        );
      }
    }

    if (root.ghosttyAvailable) {
      const ghosttyThemeArg = arg(ghosttyThemePath);
      const ghosttyConfigArg = arg(ghosttyConfigPath);
      if (wantGhostty) {
        const ghosttyThemesDirArg = arg(ghosttyThemesDir);
        const ghosttyOutArg = arg(ghosttyOut);
        cmds.push(
          "mkdir -p " + ghosttyThemesDirArg,
          "(if [ -f " + ghosttyConfigArg + " ] && [ ! -f " + ghosttyConfigArg + ".wisp-backup ] && ! grep -q \"^theme[[:space:]]*=[[:space:]]*wisp\" " + ghosttyConfigArg + "; then cp -p " + ghosttyConfigArg + " " + ghosttyConfigArg + ".wisp-backup; fi)",
          "printf \"%s\" " + ghosttyOutArg + " > " + ghosttyThemeArg + ".tmp && mv -f " + ghosttyThemeArg + ".tmp " + ghosttyThemeArg,
          "(test -f " + ghosttyConfigArg + " || printf \"theme = wisp\\n\" > " + ghosttyConfigArg + ")",
          "(grep -q \"^theme[[:space:]]*=\" " + ghosttyConfigArg + " && sed -i \"s/^theme[[:space:]]*=.*/theme = wisp/\" " + ghosttyConfigArg + " || printf \"\\ntheme = wisp\\n\" >> " + ghosttyConfigArg + ")",
          "pkill -SIGUSR2 ghostty 2>/dev/null || true"
        );
      } else {
        cmds.push(
          "rm -f " + ghosttyThemeArg,
          "(if [ -f " + ghosttyConfigArg + ".wisp-backup ]; then mv -f " + ghosttyConfigArg + ".wisp-backup " + ghosttyConfigArg + "; elif [ -f " + ghosttyConfigArg + " ]; then sed -i \"/^theme[[:space:]]*=[[:space:]]*wisp$/d\" " + ghosttyConfigArg + "; fi)",
          "pkill -SIGUSR2 ghostty 2>/dev/null || true"
        );
      }
    }

    if (root.gtkAvailable) {
      const gtk3DirArg = arg(gtk3Dir);
      const gtk4DirArg = arg(gtk4Dir);
      const gtk3IniArg = arg(gtk3Ini);
      const gtk4IniArg = arg(gtk4Ini);
      const gtkThemeNameArg = arg(root.gtkThemeName);
      const colorSchemeArg = arg(root.colorScheme);
      cmds.push("mkdir -p " + gtk3DirArg + " " + gtk4DirArg);
      if (wantGtk) {
        const gtk3OutArg = arg(gtk3Out);
        const gtk4OutArg = arg(gtk4Out);
        cmds.push(
          "printf \"%s\" " + gtk3OutArg + " > " + gtk3DirArg + "/wisp-colors.css.tmp && mv -f " + gtk3DirArg + "/wisp-colors.css.tmp " + gtk3DirArg + "/wisp-colors.css",
          "printf \"%s\" " + gtk4OutArg + " > " + gtk4DirArg + "/wisp-colors.css.tmp && mv -f " + gtk4DirArg + "/wisp-colors.css.tmp " + gtk4DirArg + "/wisp-colors.css",
          "for d in " + gtk3DirArg + " " + gtk4DirArg + "; do if ! grep -q \"wisp-colors\\.css\" \"$d/gtk.css\" 2>/dev/null; then printf \"@import url(\\\"wisp-colors.css\\\");\\n\" >> \"$d/gtk.css\"; fi; done"
        );
      } else {
        cmds.push(
          "for d in " + gtk3DirArg + " " + gtk4DirArg + "; do rm -f \"$d/wisp-colors.css\"; if [ -f \"$d/gtk.css\" ]; then sed -i \"/wisp-colors\\.css/d\" \"$d/gtk.css\"; [ -s \"$d/gtk.css\" ] || rm -f \"$d/gtk.css\"; fi; done"
        );
      }
      cmds.push(
        "printf \"%s\" " + gtk3IniArg + " > " + gtk3DirArg + "/settings.ini",
        "printf \"%s\" " + gtk4IniArg + " > " + gtk4DirArg + "/settings.ini",
        "gsettings set org.gnome.desktop.interface gtk-theme " + gtkThemeNameArg,
        "gsettings set org.gnome.desktop.interface color-scheme " + colorSchemeArg
      );
    }

    if (root.neovimAvailable) {
      const nvimThemeArg = arg(nvimThemePath);
      const nvimLoaderArg = arg(nvimLoaderPath);
      const nvimLegacyArg = arg(nvimLegacyThemePath);
      if (wantNeovim) {
        const nvimColorsDirArg = arg(nvimColorsDir);
        const nvimPluginDirArg = arg(nvimPluginDir);
        const nvimOutArg = arg(neovimOut);
        const nvimLoaderLuaArg = arg(nvimLoaderLua);
        cmds.push(
          "mkdir -p " + nvimColorsDirArg + " " + nvimPluginDirArg,
          "printf \"%s\" " + nvimOutArg + " > " + nvimThemeArg + ".tmp && mv -f " + nvimThemeArg + ".tmp " + nvimThemeArg,
          "printf \"%s\" " + nvimLoaderLuaArg + " > " + nvimLoaderArg + ".tmp && mv -f " + nvimLoaderArg + ".tmp " + nvimLoaderArg,
          "rm -f " + nvimLegacyArg
        );
      } else {
        cmds.push("rm -f " + nvimThemeArg + " " + nvimLoaderArg + " " + nvimLegacyArg);
      }
    }

    if (root.qtAvailable) {
      const qt5DirArg = arg(qt5ColorsDir);
      const qt6DirArg = arg(qt6ColorsDir);
      const qt5CfgArg = arg(qt5ConfigPath);
      const qt6CfgArg = arg(qt6ConfigPath);
      if (wantQt) {
        const qtOutArg = arg(qtOut);
        cmds.push(
          "mkdir -p " + qt5DirArg + " " + qt6DirArg,
          "printf \"%s\" " + qtOutArg + " > " + qt5DirArg + "/wisp.conf.tmp && mv -f " + qt5DirArg + "/wisp.conf.tmp " + qt5DirArg + "/wisp.conf",
          "printf \"%s\" " + qtOutArg + " > " + qt6DirArg + "/wisp.conf.tmp && mv -f " + qt6DirArg + "/wisp.conf.tmp " + qt6DirArg + "/wisp.conf",
          "python3 -c 'import os, re, shutil, sys\npairs = [(sys.argv[1], sys.argv[2]), (sys.argv[3], sys.argv[4])]\nfor cfg, cdir in pairs:\n  if not os.path.isfile(cfg): continue\n  scheme = cdir + \"/wisp.conf\"\n  bak = cfg + \".wisp-backup\"\n  with open(cfg, \"r\", encoding=\"utf-8\") as f: text = f.read()\n  if not os.path.exists(bak) and \"wisp.conf\" not in text:\n    shutil.copy2(cfg, bak)\n  lines = text.splitlines(True)\n  out, in_app, saw_app, saw_cs, saw_cp = [], False, False, False, False\n  for line in lines:\n    s = line.strip()\n    if s.startswith(\"[\") and s.endswith(\"]\"):\n      if in_app:\n        if not saw_cs: out.append(\"color_scheme_path=\" + scheme + \"\\n\")\n        if not saw_cp: out.append(\"custom_palette=true\\n\")\n      in_app = (s == \"[Appearance]\")\n      if in_app: saw_app = True\n      out.append(line)\n      continue\n    if in_app and re.match(r\"^color_scheme_path\\s*=\", line):\n      out.append(\"color_scheme_path=\" + scheme + \"\\n\"); saw_cs = True; continue\n    if in_app and re.match(r\"^custom_palette\\s*=\", line):\n      out.append(\"custom_palette=true\\n\"); saw_cp = True; continue\n    out.append(line)\n  if in_app:\n    if not saw_cs: out.append(\"color_scheme_path=\" + scheme + \"\\n\")\n    if not saw_cp: out.append(\"custom_palette=true\\n\")\n  if not saw_app:\n    if out and not out[-1].endswith(\"\\n\"): out.append(\"\\n\")\n    out.extend([\"[Appearance]\\n\", \"color_scheme_path=\" + scheme + \"\\n\", \"custom_palette=true\\n\"])\n  new_text = \"\".join(out)\n  if new_text != text:\n    tmp = cfg + \".tmp\"\n    with open(tmp, \"w\", encoding=\"utf-8\") as f: f.write(new_text)\n    os.replace(tmp, cfg)' " + qt5CfgArg + " " + qt5DirArg + " " + qt6CfgArg + " " + qt6DirArg
        );
      } else {
        cmds.push(
          "rm -f " + qt5DirArg + "/wisp.conf " + qt6DirArg + "/wisp.conf",
          "python3 -c 'import os, re, sys\nfor cfg in sys.argv[1:]:\n  bak = cfg + \".wisp-backup\"\n  if os.path.isfile(bak):\n    os.replace(bak, cfg); continue\n  if not os.path.isfile(cfg): continue\n  with open(cfg, \"r\", encoding=\"utf-8\") as f: text = f.read()\n  if \"wisp.conf\" not in text: continue\n  out, in_app = [], False\n  for line in text.splitlines(True):\n    s = line.strip()\n    if s.startswith(\"[\") and s.endswith(\"]\"): in_app = (s == \"[Appearance]\"); out.append(line); continue\n    if in_app and re.match(r\"^color_scheme_path\\s*=.*wisp\\.conf\", line):\n      out.append(\"color_scheme_path=\\n\"); continue\n    if in_app and re.match(r\"^custom_palette\\s*=\", line):\n      out.append(\"custom_palette=false\\n\"); continue\n    out.append(line)\n  tmp = cfg + \".tmp\"\n  with open(tmp, \"w\", encoding=\"utf-8\") as f: f.write(\"\".join(out))\n  os.replace(tmp, cfg)' " + qt5CfgArg + " " + qt6CfgArg
        );
      }
    }

    if (root.starshipAvailable) {
      const starshipConfigArg = arg(starshipConfigPath);
      if (wantStarship) {
        const starshipOutArg = arg(starshipOut);
        cmds.push(
          "(if [ -f " + starshipConfigArg + " ] && [ ! -f " + starshipConfigArg + ".wisp-backup ] && ! grep -q '^palette = \"wisp\"' " + starshipConfigArg + "; then cp -p " + starshipConfigArg + " " + starshipConfigArg + ".wisp-backup; fi)",
          "printf \"%s\" " + starshipOutArg + " > " + starshipConfigArg + ".tmp && mv -f " + starshipConfigArg + ".tmp " + starshipConfigArg
        );
      } else {
        cmds.push(
          "(if [ -f " + starshipConfigArg + ".wisp-backup ]; then mv -f " + starshipConfigArg + ".wisp-backup " + starshipConfigArg + "; elif [ -f " + starshipConfigArg + " ] && grep -q '^palette = \"wisp\"' " + starshipConfigArg + "; then rm -f " + starshipConfigArg + "; fi)"
        );
      }
    }

    if (root.vesktopAvailable) {
      const vesktopDirArg = arg(vesktopThemesDir);
      const vesktopNativeDirArg = arg(vesktopNativeThemesDir);
      const vencordDirArg = arg(vencordThemesDir);
      if (wantVesktop) {
        const vesktopOutArg = arg(vesktopOut);
        cmds.push(
          "for d in " + vesktopDirArg + " " + vesktopNativeDirArg + " " + vencordDirArg + "; do parent=\"$(dirname \"$d\")\"; if [ -d \"$parent\" ]; then mkdir -p \"$d\" && printf \"%s\" " + vesktopOutArg + " > \"$d/wisp.theme.css.tmp\" && mv -f \"$d/wisp.theme.css.tmp\" \"$d/wisp.theme.css\"; fi; done"
        );
      } else {
        cmds.push(
          "for d in " + vesktopDirArg + " " + vesktopNativeDirArg + " " + vencordDirArg + "; do rm -f \"$d/wisp.theme.css\"; done"
        );
      }
    }

    if (writeVscodeFiles) {
      const vscodeExtPathsArg = arg(vscodeExtPaths);
      const vscodePkgJsonArg = arg(vscodePkgJson);
      const vscodeDarkOutArg = arg(vscodeDarkOut);
      const vscodeLightOutArg = arg(vscodeLightOut);
      cmds.push(
        "printf \"%s\\n\" " + vscodeExtPathsArg + " | while IFS= read -r ext; do parent=\"$(dirname \"$ext\")\"; if [ -d \"$parent\" ]; then mkdir -p \"$ext/themes\" && printf \"%s\" " + vscodePkgJsonArg + " > \"$ext/package.json.tmp\" && mv -f \"$ext/package.json.tmp\" \"$ext/package.json\" && printf \"%s\" " + vscodeDarkOutArg + " > \"$ext/themes/wisp-dark.json.tmp\" && mv -f \"$ext/themes/wisp-dark.json.tmp\" \"$ext/themes/wisp-dark.json\" && printf \"%s\" " + vscodeLightOutArg + " > \"$ext/themes/wisp-light.json.tmp\" && mv -f \"$ext/themes/wisp-light.json.tmp\" \"$ext/themes/wisp-light.json\"; fi; done"
      );
    }

    if (updateVscodeMode) {
      const vscodeSettingsPathsArg = arg(vscodeSettingsPaths);
      const vscodeActiveThemeArg = arg(vscodeActiveTheme);
      cmds.push(
        "python3 -c 'import json, os, sys; paths = sys.argv[1].splitlines(); theme = sys.argv[2]; allowed = {\"Wisp\", \"Wisp Dark\", \"Wisp Light\", None};\nfor p in paths:\n  if not os.path.isfile(p): continue\n  try:\n    with open(p, \"r\", encoding=\"utf-8\") as f: data = json.load(f)\n  except Exception: continue\n  if data.get(\"workbench.colorTheme\") in allowed and data.get(\"workbench.colorTheme\") != theme:\n    data[\"workbench.colorTheme\"] = theme\n    tmp = p + \".tmp\"\n    with open(tmp, \"w\", encoding=\"utf-8\") as f: json.dump(data, f, indent=2); f.write(\"\\n\")\n    os.replace(tmp, p)' " + vscodeSettingsPathsArg + " " + vscodeActiveThemeArg
      );
    }

    if (cmds.length === 0)
      return;

    syncProc.command = ["sh", "-c", cmds.join(" && "), "sh"].concat(args);
    syncProc.running = true;
  }

  function detectApps(): void {
    if (!Directory.ready || detectProc.running)
      return;
    const vesktopParents = [
      Directory.expand(Directory.vesktopThemesDir),
      Directory.expand(Directory.vesktopNativeThemesDir),
      Directory.expand(Directory.vencordThemesDir)
    ].join("\n");
    const vscodeParents = Directory.vscodeExtensionDirs.map(p => Directory.expand(p)).join("\n");
    const firefoxRoots = Directory.firefoxProfileRoots.map(p => Directory.expand(p)).join("\n");
    detectProc.command = [
      "sh",
      "-c",
      [
        '(printf "%s\\n" "$7" | while IFS= read -r r; do [ -d "$r" ] && echo "firefox=1" && exit 0; done | grep -q firefox=1 && echo "firefox=1" || echo "firefox=0")',
        '((command -v ghostty >/dev/null 2>&1 || [ -d "$1" ]) && echo "ghostty=1" || echo "ghostty=0")',
        '(command -v gsettings >/dev/null 2>&1 && echo "gtk=1" || echo "gtk=0")',
        '((command -v nvim >/dev/null 2>&1 || [ -d "$6" ]) && echo "neovim=1" || echo "neovim=0")',
        '((command -v qt5ct >/dev/null 2>&1 || command -v qt6ct >/dev/null 2>&1 || [ -d "$2" ] || [ -d "$3" ]) && echo "qt=1" || echo "qt=0")',
        '(command -v starship >/dev/null 2>&1 && echo "starship=1" || echo "starship=0")',
        '(printf "%s\\n" "$4" | while IFS= read -r d; do [ -d "$(dirname "$d")" ] && echo "vesktop=1" && exit 0; done | grep -q vesktop=1 && echo "vesktop=1" || echo "vesktop=0")',
        '(printf "%s\\n" "$5" | while IFS= read -r d; do [ -d "$(dirname "$d")" ] && echo "vscode=1" && exit 0; done | grep -q vscode=1 && echo "vscode=1" || echo "vscode=0")'
      ].join("; "),
      "sh",
      Directory.expand(Directory.ghosttyDir),
      Directory.expand(Directory.qt5ColorsDir),
      Directory.expand(Directory.qt6ColorsDir),
      vesktopParents,
      vscodeParents,
      Directory.expand(Directory.nvimDir),
      firefoxRoots
    ];
    detectProc.running = true;
  }

  onActiveSchemeChanged: {
    if (Directory.ready)
      syncTimer.restart();
  }

  onLightSchemeChanged: {
    if (Directory.ready)
      syncTimer.restart();
  }

  onDarkSchemeChanged: {
    if (Directory.ready)
      syncTimer.restart();
  }

  onColorSchemeChanged: {
    if (Directory.ready)
      syncTimer.restart();
  }

  Component.onCompleted: {
    if (Directory.ready) {
      detectApps();
      syncTimer.restart();
    }
  }

  Process {
    id: detectProc
    stdout: StdioCollector {
      onStreamFinished: {
        const lines = text.trim().split("\n");
        for (let i = 0; i < lines.length; i++) {
          const parts = lines[i].split("=");
          if (parts.length !== 2)
            continue;
          const enabled = parts[1].trim() === "1";
          if (parts[0] === "firefox")
            root.firefoxAvailable = enabled;
          else if (parts[0] === "ghostty")
            root.ghosttyAvailable = enabled;
          else if (parts[0] === "gtk")
            root.gtkAvailable = enabled;
          else if (parts[0] === "neovim")
            root.neovimAvailable = enabled;
          else if (parts[0] === "qt")
            root.qtAvailable = enabled;
          else if (parts[0] === "starship")
            root.starshipAvailable = enabled;
          else if (parts[0] === "vesktop")
            root.vesktopAvailable = enabled;
          else if (parts[0] === "vscode")
            root.vscodeAvailable = enabled;
        }
      }
    }
  }

  Process {
    id: syncProc
    onExited: {
      if (root.pendingSync)
        syncTimer.restart();
    }
  }

  FileView {
    id: firefoxTpl
    path: Directory.ready ? Directory.toFileUrl(root.templatesDir + "/firefox.css") : ""
    onLoaded: syncTimer.restart()
  }

  FileView {
    id: firefoxContentTpl
    path: Directory.ready ? Directory.toFileUrl(root.templatesDir + "/firefox-content.css") : ""
    onLoaded: syncTimer.restart()
  }

  FileView {
    id: ghosttyTpl
    path: Directory.ready ? Directory.toFileUrl(root.templatesDir + "/ghostty.conf") : ""
    onLoaded: syncTimer.restart()
  }

  FileView {
    id: gtk3Tpl
    path: Directory.ready ? Directory.toFileUrl(root.templatesDir + "/gtk3.css") : ""
    onLoaded: syncTimer.restart()
  }

  FileView {
    id: gtk4Tpl
    path: Directory.ready ? Directory.toFileUrl(root.templatesDir + "/gtk4.css") : ""
    onLoaded: syncTimer.restart()
  }

  FileView {
    id: neovimTpl
    path: Directory.ready ? Directory.toFileUrl(root.templatesDir + "/neovim.lua") : ""
    onLoaded: syncTimer.restart()
  }

  FileView {
    id: qtTpl
    path: Directory.ready ? Directory.toFileUrl(root.templatesDir + "/qt.conf") : ""
    onLoaded: syncTimer.restart()
  }

  FileView {
    id: starshipTpl
    path: Directory.ready ? Directory.toFileUrl(root.templatesDir + "/starship.toml") : ""
    onLoaded: syncTimer.restart()
  }

  FileView {
    id: vesktopTpl
    path: Directory.ready ? Directory.toFileUrl(root.templatesDir + "/vesktop.css") : ""
    onLoaded: syncTimer.restart()
  }

  FileView {
    id: vscodeTpl
    path: Directory.ready ? Directory.toFileUrl(root.templatesDir + "/vscode.json") : ""
    onLoaded: syncTimer.restart()
  }

  Timer {
    id: syncTimer
    interval: 120
    repeat: false
    onTriggered: root.syncAll()
  }

  Connections {
    target: Directory
    function onReadyChanged() {
      if (Directory.ready) {
        root.detectApps();
        syncTimer.restart();
      }
    }
  }

  function scanInstalledCursors(): void {
    if (!Directory.ready || cursorScanProc.running)
      return;
    cursorScanProc.command = [
      "sh",
      "-c",
      'for root in "$HOME/.icons" "$HOME/.local/share/icons" /usr/share/icons; do [ -d "$root" ] || continue; for d in "$root"/*; do [ -d "$d/cursors" ] || continue; name=$(basename "$d"); [ "$name" = "default" ] && continue; printf "%s\n" "$name"; done; done | sort -u'
    ];
    cursorScanProc.running = true;
  }

  function syncCursor(): void {
    if (!Directory.ready || !root.activeScheme)
      return;
    const themeName = String(Config.cursorTheme || "wisp-cursor").trim() || "wisp-cursor";
    const isWisp = themeName === "wisp-cursor";
    const xTheme = root.activeCursorXTheme;
    const fill = String(root.activeScheme.surface || root.activeScheme.background || "#1b211f");
    const bg = String(root.activeScheme.background || "#0e1513");
    const stroke = String(root.activeScheme.text || "#dee4e0");
    const accent = String(root.activeScheme.primary || "#84d6c2");
    const style = String(Config.cursorStyle || "minimal");
    const size = Math.max(16, Math.min(64, Number(Config.cursorSize) || 28));
    const sig = xTheme + "|" + (isWisp ? (style + "|" + bg + "|" + fill + "|" + stroke + "|" + accent + "|") : "") + size;
    if (sig === root.lastCursorSig)
      return;
    if (cursorSyncProc.running) {
      root.pendingCursorSync = true;
      return;
    }
    root.pendingCursorSync = false;
    root.lastCursorSig = sig;
    const script = Directory.shellDir + "/scripts/generate-cursor.py";
    const gset = root.gtkAvailable
      ? 'gsettings set org.gnome.desktop.interface cursor-theme "$1" && gsettings set org.gnome.desktop.interface cursor-size "$2"'
      : "";
    if (isWisp) {
      const paletteSig = bg + "|" + fill + "|" + stroke + "|" + accent;
      if (paletteSig === root.lastCursorThemeSig) {
        if (!gset)
          return;
        root.pendingCursorThemeSig = "";
        cursorSyncProc.command = ["sh", "-c", gset, "_", xTheme, String(size)];
      } else {
        root.pendingCursorThemeSig = paletteSig;
        const iconsRoot = Directory.homeDir + "/.icons";
        const cmd = gset
          ? 'python3 "$3" --all-styles --fill "$4" --stroke "$5" --accent "$6" --bg "$7" --out "$8" && ' + gset
          : 'python3 "$3" --all-styles --fill "$4" --stroke "$5" --accent "$6" --bg "$7" --out "$8"';
        cursorSyncProc.command = ["sh", "-c", cmd, "_", xTheme, String(size), script, fill, stroke, accent, bg, iconsRoot];
      }
    } else {
      root.pendingCursorThemeSig = "";
      const prevDir = Directory.cacheDir + "/cursor-preview";
      const cmd = gset
        ? 'python3 "$3" --extract-theme "$1" --out "$4" && ' + gset
        : 'python3 "$3" --extract-theme "$1" --out "$4"';
      cursorSyncProc.command = ["sh", "-c", cmd, "_", xTheme, String(size), script, prevDir];
    }
    cursorSyncProc.running = true;
  }

  Process {
    id: cursorScanProc
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        const lines = text.split("\n").map(s => s.trim()).filter(s => s.length > 0 && !s.startsWith("wisp-cursor"));
        const out = [{ id: "wisp-cursor", label: "Wisp Cursor" }];
        for (let i = 0; i < lines.length; i++) {
          out.push({ id: lines[i], label: lines[i] });
        }
        root.installedCursors = out;
      }
    }
  }

  Process {
    id: cursorSyncProc
    running: false

    stderr: SplitParser {
      splitMarker: ""
      onRead: data => {
        const msg = data.trim();
        if (msg.length > 0)
          console.warn("ThemeService cursor sync stderr:", msg);
      }
    }

    onExited: exitCode => {
      if (exitCode === 0) {
        if (root.pendingCursorThemeSig) {
          root.lastCursorThemeSig = root.pendingCursorThemeSig;
          root.cursorRevision += 1;
        } else {
          root.cursorPreviewRevision += 1;
        }
      } else {
        root.lastCursorSig = "";
      }
      root.pendingCursorThemeSig = "";
    }

    onRunningChanged: {
      if (!running && root.pendingCursorSync) {
        root.pendingCursorSync = false;
        Qt.callLater(() => root.syncCursor());
      }
    }
  }

  Connections {
    target: Config
    function onCursorThemeChanged() {
      if (Directory.ready)
        root.syncCursor();
    }
    function onCursorStyleChanged() {
      if (Directory.ready && Config.cursorTheme === "wisp-cursor")
        root.syncCursor();
    }
    function onCursorSizeChanged() {
      if (Directory.ready)
        root.syncCursor();
    }
    function onThemeAppsEnabledChanged() {
      if (Directory.ready)
        syncTimer.restart();
    }
    function onThemeFirefoxChanged() {
      if (Directory.ready)
        syncTimer.restart();
    }
    function onThemeGhosttyChanged() {
      if (Directory.ready)
        syncTimer.restart();
    }
    function onThemeGtkChanged() {
      if (Directory.ready)
        syncTimer.restart();
    }
    function onThemeNeovimChanged() {
      if (Directory.ready)
        syncTimer.restart();
    }
    function onThemeQtChanged() {
      if (Directory.ready)
        syncTimer.restart();
    }
    function onThemeStarshipChanged() {
      if (Directory.ready)
        syncTimer.restart();
    }
    function onThemeVesktopChanged() {
      if (Directory.ready)
        syncTimer.restart();
    }
    function onThemeVscodeChanged() {
      if (Directory.ready)
        syncTimer.restart();
    }
  }
}
