pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
  id: root

  property bool isOpen: false
  property rect anchorRect: Qt.rect(0, 0, 0, 0)

  property bool micActive: false
  property bool cameraActive: false
  property bool screenActive: false
  property var micApps: []
  property var cameraApps: []
  property var screenApps: []

  readonly property bool anyActive: micActive || cameraActive || screenActive
  readonly property int activeCount: (micActive ? 1 : 0) + (cameraActive ? 1 : 0) + (screenActive ? 1 : 0)

  readonly property var activeEntries: {
    const out = [];
    if (screenActive) {
      out.push({
        key: "screen",
        label: "Screen Sharing",
        icon: "screen_share",
        apps: screenApps
      });
    }
    if (cameraActive) {
      out.push({
        key: "camera",
        label: "Camera",
        icon: "videocam",
        apps: cameraApps
      });
    }
    if (micActive) {
      out.push({
        key: "mic",
        label: "Microphone",
        icon: "mic",
        apps: micApps
      });
    }
    return out;
  }

  function appLabelFor(props): string {
    if (!props)
      return "Unknown App";
    const candidates = [props["application.name"], props["node.nick"], props["node.description"], props["node.name"]];
    for (let i = 0; i < candidates.length; i++) {
      const value = candidates[i];
      if (typeof value === "string" && value.trim().length > 0)
        return value.trim();
    }
    return "Unknown App";
  }

  function pushUnique(list, value): void {
    if (value && list.indexOf(value) === -1)
      list.push(value);
  }

  function isScreenSource(props): bool {
    if (!props)
      return false;
    const combined = (String(props["node.name"] || "") + " " + String(props["media.name"] || "") + " " + String(props["node.description"] || "") + " " + String(props["application.name"] || "")).toLowerCase();
    return combined.indexOf("xdg-desktop-portal") !== -1 || combined.indexOf("screencast") !== -1 || combined.indexOf("screen") !== -1 || combined.indexOf("niri") !== -1 || combined.indexOf("wf-recorder") !== -1 || combined.indexOf("wl-screenrec") !== -1 || combined.indexOf("kooha") !== -1 || combined.indexOf("gpu-screen-recorder") !== -1;
  }

  function isCameraSource(props): bool {
    if (!props)
      return false;
    const api = String(props["device.api"] || "").toLowerCase();
    return api === "v4l2" || api === "libcamera" || Boolean(props["api.v4l2.path"]);
  }

  function arraysEqual(a, b): bool {
    if (a.length !== b.length)
      return false;
    for (let i = 0; i < a.length; i++) {
      if (a[i] !== b[i])
        return false;
    }
    return true;
  }

  function parsePwDump(raw: string): void {
    const trimmed = (raw || "").trim();
    if (trimmed.length === 0) {
      if (root.micApps.length > 0)
        root.micApps = [];
      if (root.cameraApps.length > 0)
        root.cameraApps = [];
      if (root.screenApps.length > 0)
        root.screenApps = [];
      root.micActive = false;
      root.cameraActive = false;
      root.screenActive = false;
      return;
    }

    let objects = [];
    try {
      objects = JSON.parse(trimmed);
    } catch (e) {
      return;
    }

    if (!Array.isArray(objects))
      return;

    const nodesById = {};
    const linksByInput = {};

    for (let i = 0; i < objects.length; i++) {
      const obj = objects[i];
      if (!obj || !obj.type)
        continue;
      if (obj.type === "PipeWire:Interface:Node" && obj.info) {
        nodesById[obj.id] = obj;
      } else if (obj.type === "PipeWire:Interface:Link" && obj.info) {
        const inputId = obj.info["input-node-id"];
        const outputId = obj.info["output-node-id"];
        if (inputId !== undefined && outputId !== undefined) {
          if (!linksByInput[inputId])
            linksByInput[inputId] = [];
          linksByInput[inputId].push(outputId);
        }
      }
    }

    const nextMic = [];
    const nextCam = [];
    const nextScreen = [];

    for (const key in nodesById) {
      const node = nodesById[key];
      const info = node.info;
      if (!info || info.state !== "running")
        continue;
      const props = info.props || {};
      const mediaClass = String(props["media.class"] || "");
      const nodeName = String(props["node.name"] || "").toLowerCase();

      if (mediaClass === "Stream/Input/Audio") {
        if (nodeName.indexOf("monitor") !== -1 || nodeName.indexOf("easyeffects") !== -1 || nodeName.indexOf("cava") !== -1)
          continue;
        const appName = appLabelFor(props);
        if (appName.toLowerCase().indexOf("wisp") !== -1)
          continue;
        pushUnique(nextMic, appName);
      } else if (mediaClass === "Stream/Input/Video") {
        const appName = appLabelFor(props);
        const sources = linksByInput[node.id] || [];
        let matchedScreen = isScreenSource(props);
        let matchedCam = false;

        for (let j = 0; j < sources.length; j++) {
          const srcNode = nodesById[sources[j]];
          const srcProps = (srcNode && srcNode.info) ? srcNode.info.props : null;
          if (isCameraSource(srcProps))
            matchedCam = true;
          else if (isScreenSource(srcProps))
            matchedScreen = true;
        }

        if (matchedScreen && !matchedCam)
          pushUnique(nextScreen, appName);
        else
          pushUnique(nextCam, appName);
      }
    }

    if (!arraysEqual(root.micApps, nextMic))
      root.micApps = nextMic;
    if (!arraysEqual(root.cameraApps, nextCam))
      root.cameraApps = nextCam;
    if (!arraysEqual(root.screenApps, nextScreen))
      root.screenApps = nextScreen;
    root.micActive = nextMic.length > 0;
    root.cameraActive = nextCam.length > 0;
    root.screenActive = nextScreen.length > 0;
  }

  function refresh(): void {
    if (pollProc.running)
      return;
    pollProc.running = true;
  }

  Process {
    id: pollProc
    command: ["pw-dump"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.parsePwDump(text)
    }
  }

  Timer {
    interval: 3000
    repeat: true
    running: true
    triggeredOnStart: true
    onTriggered: root.refresh()
  }

  function open(): void {
    anchorRect = Qt.rect(0, 0, 0, 0);
    refresh();
    isOpen = true;
  }

  function close(): void {
    isOpen = false;
  }

  function toggle(): void {
    isOpen ? close() : open();
  }

  function toggleFromWidget(rect): void {
    if (isOpen) {
      close();
    } else {
      anchorRect = rect;
      refresh();
      isOpen = true;
    }
  }

  IpcHandler {
    target: "privacy"

    function open(): void {
      root.open();
    }

    function close(): void {
      root.close();
    }

    function toggle(): void {
      root.toggle();
    }
  }
}
