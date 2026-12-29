pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Polkit

Singleton {
  id: root

  property bool isSubmitting: false
  property int requestVersion: 0
  property var cancelledFlow: null
  property string cancelledActionId: ""
  property double cancelCooldownUntil: 0

  readonly property AuthFlow flow: polkitAgent.flow
  readonly property bool isOpen: polkitAgent.isActive && polkitAgent.flow !== null && polkitAgent.flow !== cancelledFlow && !polkitAgent.flow.isCancelled && !polkitAgent.flow.isCompleted && !(cancelledActionId.length > 0 && polkitAgent.flow.actionId === cancelledActionId && Date.now() < cancelCooldownUntil)

  property string displayMessage: "Authentication is required to continue."
  property string displayActionId: ""
  property string displayInputPrompt: "Password"
  property bool displayResponseRequired: true
  property bool displayResponseVisible: false

  readonly property string message: (flow && flow.message) ? flow.message : displayMessage
  readonly property string actionId: (flow && flow.actionId) ? flow.actionId : displayActionId
  readonly property string inputPrompt: (flow && flow.inputPrompt) ? cleanPrompt(flow.inputPrompt) : displayInputPrompt
  readonly property bool isResponseRequired: flow ? Boolean(flow.isResponseRequired) : displayResponseRequired
  readonly property bool responseVisible: flow ? Boolean(flow.responseVisible) : displayResponseVisible

  function cleanPrompt(raw: string): string {
    const cleaned = (raw || "").replace(/:\s*$/, "").trim();
    return cleaned.length > 0 ? cleaned : "Password";
  }

  function snapshotFlow(): void {
    if (!flow)
      return;
    if (flow.message)
      displayMessage = flow.message;
    displayActionId = flow.actionId || "";
    displayInputPrompt = cleanPrompt(flow.inputPrompt);
    if (flow.isResponseRequired)
      displayResponseRequired = true;
    displayResponseVisible = Boolean(flow.responseVisible);
  }

  onIsOpenChanged: {
    if (isOpen)
      snapshotFlow();
  }
  readonly property bool supplementaryIsError: Boolean(flow && flow.supplementaryIsError)
  readonly property bool failed: Boolean(flow && flow.failed)

  function submit(value: string): void {
    if (!flow || !isResponseRequired || isSubmitting)
      return;
    root.isSubmitting = true;
    flow.submit(value);
  }

  function cancel(): void {
    root.isSubmitting = false;
    const current = flow;
    if (!current || current === root.cancelledFlow)
      return;
    root.cancelledFlow = current;
    root.cancelledActionId = current.actionId || "";
    root.cancelCooldownUntil = Date.now() + 2000;
    current.cancelAuthenticationRequest();
  }

  PolkitAgent {
    id: polkitAgent
    onAuthenticationRequestStarted: {
      root.isSubmitting = false;
      const incoming = polkitAgent.flow;
      if (incoming && root.cancelledActionId.length > 0 && incoming.actionId === root.cancelledActionId && Date.now() < root.cancelCooldownUntil) {
        root.cancelledFlow = incoming;
        incoming.cancelAuthenticationRequest();
        return;
      }
      root.cancelledFlow = null;
      root.cancelledActionId = "";
      root.cancelCooldownUntil = 0;
      root.requestVersion += 1;
    }
    onFlowChanged: {
      root.isSubmitting = false;
      if (polkitAgent.flow)
        root.snapshotFlow();
      if (polkitAgent.flow !== root.cancelledFlow)
        root.cancelledFlow = null;
    }
  }

  Connections {
    target: root.flow
    ignoreUnknownSignals: true
    function onIsResponseRequiredChanged() {
      root.isSubmitting = false;
      root.snapshotFlow();
    }
    function onFailedChanged() {
      root.isSubmitting = false;
    }
    function onIsCompletedChanged() {
      root.isSubmitting = false;
    }
  }
}
