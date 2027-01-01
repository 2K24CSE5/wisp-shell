import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.configs
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  signal backClicked

  readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
  readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
  readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
  readonly property int heroTitleSize: UserInterface.size(winW, winH, "titleLarge")
  readonly property int specFontSize: UserInterface.size(winW, winH, "bodyCompact")
  readonly property int labelWidth: Math.max(96, Math.round(aboutCol.width * 0.26))

  property string osName: ""
  property string kernelVersion: ""
  property string hostName: ""
  property string uptimeText: ""
  property string cpuName: ""
  property string memoryText: ""
  property string gpuName: ""
  property string niriVersion: ""
  property string quickshellVersion: ""
  property bool infoReady: false

  readonly property var specRows: {
    const rows = [];
    if (osName.length > 0)
      rows.push({ label: "OS", value: osName });
    if (niriVersion.length > 0)
      rows.push({ label: "Compositor", value: niriVersion });
    if (quickshellVersion.length > 0)
      rows.push({ label: "Shell", value: quickshellVersion });
    if (kernelVersion.length > 0)
      rows.push({ label: "Kernel", value: kernelVersion });
    if (hostName.length > 0)
      rows.push({ label: "Hostname", value: hostName });
    if (uptimeText.length > 0)
      rows.push({ label: "Uptime", value: uptimeText });
    if (cpuName.length > 0)
      rows.push({ label: "Processor", value: cpuName });
    if (gpuName.length > 0)
      rows.push({ label: "Graphics", value: gpuName });
    if (memoryText.length > 0)
      rows.push({ label: "Memory", value: memoryText });
    return rows;
  }

  Process {
    id: infoProc
    running: true
    command: ["sh", "-c", [
      "os=$(grep -m1 '^PRETTY_NAME=' /etc/os-release 2>/dev/null | cut -d= -f2- | tr -d '\"')",
      "kernel=$(uname -r 2>/dev/null)",
      "host=$(uname -n 2>/dev/null)",
      "up=$(awk '{ s=int($1); d=int(s/86400); h=int((s%86400)/3600); m=int((s%3600)/60); if (d>0) printf \"%dd %dh %dm\", d, h, m; else if (h>0) printf \"%dh %dm\", h, m; else printf \"%dm\", m }' /proc/uptime 2>/dev/null)",
      "cpu=$(grep -m1 'model name' /proc/cpuinfo 2>/dev/null | cut -d: -f2- | sed 's/^ *//')",
      "mem=$(awk '/MemTotal:/ { printf \"%.1f GiB\", $2 / 1048576 }' /proc/meminfo 2>/dev/null)",
      "gpu=$(command -v lspci >/dev/null && lspci 2>/dev/null | grep -iE 'vga|3d|display' | head -n1 | sed 's/^[^:]*:[^:]*: *//' || true)",
      "niri=$(command -v niri >/dev/null && niri --version 2>/dev/null | head -n1 || true)",
      "qs=$(command -v qs >/dev/null && qs --version 2>/dev/null | head -n1 | sed 's/ (.*//' || true)",
      "printf 'OS=%s\\nKERNEL=%s\\nHOST=%s\\nUP=%s\\nCPU=%s\\nMEM=%s\\nGPU=%s\\nNIRI=%s\\nQS=%s\\n' \"$os\" \"$kernel\" \"$host\" \"$up\" \"$cpu\" \"$mem\" \"$gpu\" \"$niri\" \"$qs\""
    ].join("; ")]

    stdout: StdioCollector {
      onStreamFinished: {
        const lines = text.split("\n");
        for (let i = 0; i < lines.length; i++) {
          const idx = lines[i].indexOf("=");
          if (idx <= 0)
            continue;
          const key = lines[i].slice(0, idx);
          const val = lines[i].slice(idx + 1).trim();
          if (key === "OS")
            root.osName = val;
          else if (key === "KERNEL")
            root.kernelVersion = val;
          else if (key === "HOST")
            root.hostName = val;
          else if (key === "UP")
            root.uptimeText = val;
          else if (key === "CPU")
            root.cpuName = val;
          else if (key === "MEM")
            root.memoryText = val;
          else if (key === "GPU")
            root.gpuName = val;
          else if (key === "NIRI")
            root.niriVersion = val;
          else if (key === "QS")
            root.quickshellVersion = val;
        }
        root.infoReady = true;
      }
    }
  }

  ColumnLayout {
    anchors.fill: parent
    spacing: root.layoutSpace

    Header {
      winW: root.winW
      winH: root.winH
      title: "About"
      onBackClicked: root.backClicked()
    }

  Flickable {
    id: aboutFlick
    Layout.fillWidth: true
    Layout.fillHeight: true
    contentWidth: width
    contentHeight: aboutCol.implicitHeight
    clip: true

    SmoothScroll {
      view: aboutFlick
    }

    ColumnLayout {
      id: aboutCol
      width: aboutFlick.width
      spacing: root.layoutSpace

      Item {
        Layout.fillWidth: true
        implicitHeight: heroCol.implicitHeight + (root.sectionSpace * 2)

        Column {
          id: heroCol
          anchors.centerIn: parent
          spacing: root.gutterSpace * 2

          WispLogo {
            anchors.horizontalCenter: parent.horizontalCenter
            screenWidth: root.winW > 0 ? root.winW : 1920
            screenHeight: root.winH > 0 ? root.winH : 1080
            iconRole: "displayMedium"
            iconColor: Theme.text
          }

          Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Wisp Shell"
            font.family: UserInterface.textFont
            font.pixelSize: root.heroTitleSize
            font.weight: Font.Bold
            color: Theme.text
          }
        }
      }

      Surface {
        card: true
        winW: root.winW
        winH: root.winH
        padX: root.layoutSpace
        padY: root.layoutSpace
        contentSpacing: root.layoutSpace
        opacity: root.infoReady ? 1.0 : 0.0
        transform: Translate {
          y: root.infoReady ? 0 : 8

          Behavior on y {
            SpatialAnimation {
              duration: Motion.durationMedium
            }
          }
        }

        Behavior on opacity {
          EffectAnimation {
            duration: Motion.durationMedium
          }
        }

        Repeater {
          model: root.specRows

          delegate: RowLayout {
            id: rowDelegate
            required property var modelData

            Layout.fillWidth: true
            spacing: root.sectionSpace

            Text {
              Layout.preferredWidth: root.labelWidth
              Layout.alignment: Qt.AlignTop
              text: rowDelegate.modelData.label
              font.family: UserInterface.textFont
              font.pixelSize: root.specFontSize
              font.weight: Font.Medium
              color: Theme.muted
            }

            Text {
              Layout.fillWidth: true
              text: rowDelegate.modelData.value
              font.family: UserInterface.textFont
              font.pixelSize: root.specFontSize
              font.weight: Font.Medium
              color: Theme.text
              wrapMode: Text.WordWrap
            }
          }
        }
      }
    }
  }
  }
}
