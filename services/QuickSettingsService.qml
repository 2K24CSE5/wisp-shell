pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  property bool isOpen: false
  property string activePopup: "" // "", "wifi", "bluetooth", or "audio"
  property string passwordTargetSsid: ""
  property bool showPassword: false

  readonly property bool popupOpen: activePopup.length > 0

  function open(): void {
    isOpen = true;
  }

  function close(): void {
    isOpen = false;
    closePopups();
  }

  function toggle(): void {
    if (isOpen)
      close();
    else
      open();
  }

  function openPopup(name: string): void {
    NetworkService.clearConnectError();
    passwordTargetSsid = "";
    showPassword = false;

    if (activePopup === "bluetooth" && name !== "bluetooth")
      BluetoothService.stopScan();

    activePopup = name;

    if (name === "wifi")
      NetworkService.scanWifi();
    else if (name === "bluetooth")
      BluetoothService.startScan();
    else if (name === "audio")
      AudioService.refreshSinks();
  }

  function closePopups(): void {
    NetworkService.clearConnectError();
    passwordTargetSsid = "";
    showPassword = false;
    if (activePopup === "bluetooth")
      BluetoothService.stopScan();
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
      return;
    }
    NetworkService.connectWifi(ssid, password);
  }

  function handleNetworkTileClick(): void {
    if (NetworkService.isEthernet)
      NetworkService.refresh();
    else
      NetworkService.toggleWifi();
  }

  function handleWifiNetworkClick(networkData: var): void {
    if (!networkData || networkData.inUse)
      return;
    if (networkData.secure)
      togglePasswordRow(networkData.ssid);
    else
      NetworkService.connectWifi(networkData.ssid, "");
  }

  Connections {
    target: NetworkService
    function onConnectingSsidChanged() {
      if (NetworkService.connectingSsid === "" && NetworkService.errorSsid === "" && root.passwordTargetSsid !== "")
        root.passwordTargetSsid = "";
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
