pragma ComponentBehavior: Bound
import QtQuick
import qs.configs
import qs.components

Item {
  id: root

  property real winW: 0
  property real winH: 0

  default property alias mainContent: mainContainer.data

  property url subViewSource: ""
  property bool activeSubView: false
  property bool initialized: false

  readonly property bool subViewReady: subViewLoader.status === Loader.Ready && subViewLoader.item !== null
  readonly property bool showSubView: activeSubView && subViewReady
  readonly property bool showingSubView: activeSubView
  readonly property int pageShiftPx: Math.max(8, Math.round(UserInterface.space(winW, winH, "section") * 1.25))

  Component.onCompleted: Qt.callLater(() => {
    root.initialized = true;
  })

  function push(source) {
    subViewSource = source;
    activeSubView = true;
  }

  function pop() {
    activeSubView = false;
  }

  Item {
    id: mainContainer
    width: parent.width
    height: parent.height
    visible: opacity > 0.01
    opacity: root.activeSubView ? 0.0 : 1.0
    x: root.activeSubView ? -root.pageShiftPx : 0

    Behavior on opacity {
      enabled: root.initialized
      EffectAnimation {}
    }

    Behavior on x {
      enabled: root.initialized
      SpatialAnimation {}
    }
  }

  Item {
    id: subViewWrapper
    width: parent.width
    height: parent.height
    visible: opacity > 0.01
    opacity: root.showSubView ? 1.0 : 0.0
    x: root.showSubView ? 0 : root.pageShiftPx

    Behavior on opacity {
      enabled: root.initialized
      EffectAnimation {}
    }

    Behavior on x {
      enabled: root.initialized
      SpatialAnimation {}
    }

    Loader {
      id: subViewLoader
      anchors.fill: parent
      active: root.subViewSource.toString().length > 0 && (root.activeSubView || subViewWrapper.opacity > 0.01)
      source: root.subViewSource
    }

    Binding {
      target: subViewLoader.item
      property: "winW"
      value: root.winW
      when: subViewLoader.status === Loader.Ready && subViewLoader.item !== null
      restoreMode: Binding.RestoreNone
    }

    Binding {
      target: subViewLoader.item
      property: "winH"
      value: root.winH
      when: subViewLoader.status === Loader.Ready && subViewLoader.item !== null
      restoreMode: Binding.RestoreNone
    }

    Connections {
      target: subViewLoader.item
      ignoreUnknownSignals: true
      function onBackClicked() {
        root.pop();
      }
    }
  }
}
