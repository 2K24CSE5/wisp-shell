pragma Singleton
import Quickshell
import QtQuick

Singleton {
  id: root

  readonly property var keys: ["background", "surface", "overlay", "muted", "subtle", "text", "primary", "warning", "info", "error"]

  readonly property var presetOptions: [
    {
      value: "default",
      label: "Default"
    },
    {
      value: "catppuccin",
      label: "Catppuccin"
    },
    {
      value: "nord",
      label: "Nord"
    },
    {
      value: "gruvbox",
      label: "Gruvbox"
    },
    {
      value: "tokyonight",
      label: "Tokyo Night"
    },
    {
      value: "rosepine",
      label: "Rosé Pine"
    },
    {
      value: "dracula",
      label: "Dracula"
    },
    {
      value: "everforest",
      label: "Everforest"
    }
  ]

  readonly property var matugenSchemeOptions: [
    {
      value: "scheme-tonal-spot",
      label: "Tonal Spot"
    },
    {
      value: "scheme-content",
      label: "Content"
    },
    {
      value: "scheme-expressive",
      label: "Expressive"
    },
    {
      value: "scheme-fidelity",
      label: "Fidelity"
    },
    {
      value: "scheme-fruit-salad",
      label: "Fruit Salad"
    },
    {
      value: "scheme-monochrome",
      label: "Monochrome"
    },
    {
      value: "scheme-neutral",
      label: "Neutral"
    },
    {
      value: "scheme-rainbow",
      label: "Rainbow"
    },
    {
      value: "scheme-vibrant",
      label: "Vibrant"
    },
    {
      value: "scheme-smart",
      label: "Smart"
    }
  ]

  readonly property var matugenSchemes: [
    "scheme-tonal-spot",
    "scheme-content",
    "scheme-expressive",
    "scheme-fidelity",
    "scheme-fruit-salad",
    "scheme-monochrome",
    "scheme-neutral",
    "scheme-rainbow",
    "scheme-vibrant",
    "scheme-smart"
  ]

  readonly property var defaultPalette: schemes.default

  readonly property var schemes: ({
      default: {
        dark: {
          background: "#0e1513",
          surface: "#1b211f",
          overlay: "#252b29",
          muted: "#89938f",
          subtle: "#3f4946",
          text: "#dee4e0",
          primary: "#84d6c2",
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
          warning: "#436278",
          info: "#4a635d",
          error: "#ba1a1a"
        }
      },
      catppuccin: {
        dark: {
          background: "#1e1e2e",
          surface: "#252538",
          overlay: "#313244",
          muted: "#9399b2",
          subtle: "#45475a",
          text: "#cdd6f4",
          primary: "#cba6f7",
          warning: "#f9e2af",
          info: "#89b4fa",
          error: "#f38ba8"
        },
        light: {
          background: "#eff1f5",
          surface: "#e6e9ef",
          overlay: "#dce0e8",
          muted: "#6c6f85",
          subtle: "#bcc0cc",
          text: "#4c4f69",
          primary: "#8839ef",
          warning: "#df8e1d",
          info: "#1e66f5",
          error: "#d20f39"
        }
      },
      nord: {
        dark: {
          background: "#2e3440",
          surface: "#3b4252",
          overlay: "#434c5e",
          muted: "#9aa5b8",
          subtle: "#4c566a",
          text: "#eceff4",
          primary: "#88c0d0",
          warning: "#ebcb8b",
          info: "#81a1c1",
          error: "#bf616a"
        },
        light: {
          background: "#eceff4",
          surface: "#e5e9f0",
          overlay: "#d8dee9",
          muted: "#5e6a80",
          subtle: "#c4cddb",
          text: "#2e3440",
          primary: "#5e81ac",
          warning: "#b58938",
          info: "#4c6f96",
          error: "#bf616a"
        }
      },
      gruvbox: {
        dark: {
          background: "#282828",
          surface: "#32302f",
          overlay: "#3c3836",
          muted: "#a89984",
          subtle: "#504945",
          text: "#ebdbb2",
          primary: "#fabd2f",
          warning: "#fe8019",
          info: "#83a598",
          error: "#fb4934"
        },
        light: {
          background: "#fbf1c7",
          surface: "#f2e5bc",
          overlay: "#ebdbb2",
          muted: "#665c54",
          subtle: "#d5c4a1",
          text: "#3c3836",
          primary: "#b57614",
          warning: "#af3a03",
          info: "#076678",
          error: "#9d0006"
        }
      },
      tokyonight: {
        dark: {
          background: "#1a1b26",
          surface: "#24283b",
          overlay: "#2f354d",
          muted: "#7982a9",
          subtle: "#414868",
          text: "#c0caf5",
          primary: "#7aa2f7",
          warning: "#e0af68",
          info: "#7dcfff",
          error: "#f7768e"
        },
        light: {
          background: "#e1e2e7",
          surface: "#d5d6db",
          overlay: "#c9cbd2",
          muted: "#6172b0",
          subtle: "#b4b7c2",
          text: "#3760bf",
          primary: "#2e7de9",
          warning: "#8c6c3e",
          info: "#007197",
          error: "#f52a65"
        }
      },
      rosepine: {
        dark: {
          background: "#191724",
          surface: "#1f1d2e",
          overlay: "#26233a",
          muted: "#908caa",
          subtle: "#403d52",
          text: "#e0def4",
          primary: "#ebbcba",
          warning: "#f6c177",
          info: "#9ccfd8",
          error: "#eb6f92"
        },
        light: {
          background: "#faf4ed",
          surface: "#fffaf3",
          overlay: "#f2e9e1",
          muted: "#797593",
          subtle: "#dfdad9",
          text: "#575279",
          primary: "#d7827e",
          warning: "#ea9d34",
          info: "#56949f",
          error: "#b4637a"
        }
      },
      dracula: {
        dark: {
          background: "#282a36",
          surface: "#313341",
          overlay: "#3a3d4e",
          muted: "#9aa0be",
          subtle: "#44475a",
          text: "#f8f8f2",
          primary: "#bd93f9",
          warning: "#f1fa8c",
          info: "#8be9fd",
          error: "#ff5555"
        },
        light: {
          background: "#f8f8f2",
          surface: "#efefe9",
          overlay: "#e6e6de",
          muted: "#6272a4",
          subtle: "#d3d4ce",
          text: "#282a36",
          primary: "#7b4fd9",
          warning: "#a67c00",
          info: "#1d85a0",
          error: "#cc2f2f"
        }
      },
      everforest: {
        dark: {
          background: "#2d353b",
          surface: "#343f44",
          overlay: "#3d484d",
          muted: "#9da9a0",
          subtle: "#4f585e",
          text: "#d3c6aa",
          primary: "#a7c080",
          warning: "#dbbc7f",
          info: "#7fbbb3",
          error: "#e67e80"
        },
        light: {
          background: "#fdf6e3",
          surface: "#f4f0d9",
          overlay: "#efebd4",
          muted: "#708089",
          subtle: "#ddd8be",
          text: "#5c6a72",
          primary: "#8da101",
          warning: "#dfa000",
          info: "#3a94c5",
          error: "#f85552"
        }
      }
    })

  readonly property var presetAccents: ({
      default: ["#84d6c2", "#aacbe4", "#b1ccc4", "#ffb4ab", "#9fd8b5", "#c8b6e2"],
      catppuccin: ["#cba6f7", "#89b4fa", "#94e2d5", "#a6e3a1", "#f9e2af", "#fab387", "#f38ba8"],
      nord: ["#88c0d0", "#81a1c1", "#5e81ac", "#8fbcbb", "#a3be8c", "#ebcb8b", "#bf616a"],
      gruvbox: ["#fabd2f", "#fe8019", "#fb4934", "#b8bb26", "#8ec07c", "#83a598", "#d3869b"],
      tokyonight: ["#7aa2f7", "#7dcfff", "#bb9af7", "#9ece6a", "#e0af68", "#ff9e64", "#f7768e"],
      rosepine: ["#ebbcba", "#c4a7e7", "#9ccfd8", "#31748f", "#f6c177", "#eb6f92"],
      dracula: ["#bd93f9", "#8be9fd", "#50fa7b", "#f1fa8c", "#ffb86c", "#ff79c6", "#ff5555"],
      everforest: ["#a7c080", "#83c092", "#7fbbb3", "#dbbc7f", "#e69875", "#d699b6", "#e67e80"]
    })

  function accentsForPreset(id) {
    return root.presetAccents[id] || root.presetAccents.default;
  }

  function isValidPreset(id) {
    return typeof id === "string" && (id in root.schemes);
  }

  function isValidMatugenScheme(id) {
    return typeof id === "string" && root.matugenSchemes.indexOf(id) !== -1;
  }
}
