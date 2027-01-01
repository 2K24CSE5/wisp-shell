pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.configs
import qs.services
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

  Component.onCompleted: SystemInfoService.refresh()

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
          opacity: SystemInfoService.infoReady ? 1.0 : 0.0
          transform: Translate {
            y: SystemInfoService.infoReady ? 0 : 8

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
            model: SystemInfoService.specRows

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
