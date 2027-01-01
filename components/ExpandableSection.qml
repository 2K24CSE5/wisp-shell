import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.components

Item {
  id: root

  property bool expanded: false
  property real targetHeight: contentWrap.implicitHeight
  property int duration: Motion.durationShort
  property bool animateHeight: true
  property bool animateOpacity: true
  property alias spacing: contentWrap.spacing
  default property alias content: contentWrap.data

  Layout.fillWidth: true
  Layout.preferredHeight: root.expanded ? root.targetHeight : 0
  implicitHeight: root.expanded ? root.targetHeight : 0
  clip: true
  opacity: root.expanded ? 1.0 : 0.0
  visible: opacity > 0.01

  Behavior on Layout.preferredHeight {
    enabled: root.animateHeight
    EffectAnimation {
      duration: root.duration
    }
  }

  Behavior on opacity {
    enabled: root.animateOpacity
    EffectAnimation {
      duration: root.duration
    }
  }

  ColumnLayout {
    id: contentWrap
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    spacing: 0
  }
}
