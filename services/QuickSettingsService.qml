pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.services

Singleton {
  id: root

  property bool isOpen: false
  property rect anchorRect: Qt.rect(0, 0, 0, 0)
  property string activePopup: ""
  property string passwordTargetSsid: ""
  property bool showPassword: false

  readonly property bool popupOpen: activePopup.length > 0

  function resumeActivePopup(): void {
    if (activePopup === "wifi")
      NetworkService.startScan();
    else if (activePopup === "bluetooth")
      BluetoothService.startScan();
    else if (activePopup === "audio")
      AudioService.refreshSinks();
    else if (activePopup === "brightness")
      BrightnessService.refreshAll();
  }

  function open(): void {
    anchorRect = Qt.rect(0, 0, 0, 0);
    isOpen = true;
    resumeActivePopup();
  }

  function close(): void {
    isOpen = false;
    resetPasswordState();
    if (activePopup === "bluetooth")
      BluetoothService.stopScan();
    if (activePopup === "wifi")
      NetworkService.stopScan();
  }

  function toggle(): void {
    isOpen ? close() : open();
  }

  function toggleFromWidget(rect): void {
    if (isOpen) {
      close();
    } else {
      anchorRect = rect;
      isOpen = true;
      resumeActivePopup();
    }
  }

  Connections {
    target: NiriService
    function onOverviewOpenChanged() {
      if (!NiriService.overviewOpen && root.isOpen)
        root.close();
    }
  }

  function resetPasswordState(): void {
    NetworkService.clearConnectError();
    passwordTargetSsid = "";
    showPassword = false;
  }

  function openPopup(name: string): void {
    resetPasswordState();

    if (activePopup === "bluetooth" && name !== "bluetooth")
      BluetoothService.stopScan();
    if (activePopup === "wifi" && name !== "wifi")
      NetworkService.stopScan();

    activePopup = name;

    if (name === "wifi")
      NetworkService.startScan();
    else if (name === "bluetooth")
      BluetoothService.startScan();
    else if (name === "audio")
      AudioService.refreshSinks();
    else if (name === "brightness")
      BrightnessService.refreshAll();
  }

  function closePopups(): void {
    resetPasswordState();
    if (activePopup === "bluetooth")
      BluetoothService.stopScan();
    if (activePopup === "wifi")
      NetworkService.stopScan();
    activePopup = "";
  }

  function togglePasswordRow(ssid: string): void {
    NetworkService.clearConnectError();
    if (passwordTargetSsid === ssid) {
      passwordTargetSsid = "";
    } else {
      passwordTargetSsid = ssid;
      showPassword = false;
    }
  }

  function toggleShowPassword(): void {
    showPassword = !showPassword;
  }

  function submitPassword(ssid: string, password: string): void {
    if (!ssid || password.length === 0)
      return;
    if (password.length < 8) {
      NetworkService.errorSsid = ssid;
      NetworkService.connectError = "Password must be at least 8 characters";
      passwordTargetSsid = ssid;
      return;
    }
    NetworkService.connectWifi(ssid, password);
  }

  function handleNetworkTileClick(): void {
    if (NetworkService.isEthernet)
      NetworkService.scanWifi();
    else
      NetworkService.toggleWifi();
  }

  function handleWifiNetworkClick(networkData: var): void {
    if (!networkData)
      return;
    if (networkData.inUse || (NetworkService.isWifi && NetworkService.ssid === networkData.ssid)) {
      passwordTargetSsid = "";
      NetworkService.disconnectWifi(networkData.ssid);
      return;
    }

    const isKnown = Boolean(networkData.known);
    const hasFailedBefore = NetworkService.errorSsid === networkData.ssid && NetworkService.connectError.length > 0;

    if (!networkData.secure || (isKnown && !hasFailedBefore)) {
      passwordTargetSsid = "";
      NetworkService.connectWifi(networkData.ssid, "");
    } else {
      togglePasswordRow(networkData.ssid);
    }
  }

  Connections {
    target: NetworkService

    function onConnectingSsidChanged(): void {
      if (NetworkService.connectingSsid === "" && NetworkService.errorSsid === "" && root.passwordTargetSsid !== "")
        root.passwordTargetSsid = "";
    }

    function onErrorSsidChanged(): void {
      if (NetworkService.errorSsid.length > 0 && NetworkService.connectError.length > 0) {
        root.passwordTargetSsid = NetworkService.errorSsid;
        root.showPassword = false;
      }
    }
  }

  IpcHandler {
    target: "quickSettings"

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
