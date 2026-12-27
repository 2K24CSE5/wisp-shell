pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import Quickshell.Widgets
import qs.configs
import qs.components
import qs.services

Modal {
  id: picker

  namespace: "wisp-file-picker"
  open: FilePickerService.isOpen
  needsKeyboard: true
  canGoBack: FilePickerService.searchQuery.length > 0
  cardWidthFor: (w, h) => UserInterface.size(w, h, "filePickerWidth")
  cardHeightFor: (w, h) => UserInterface.size(w, h, "filePickerHeight")
  onDismissed: FilePickerService.close()
  onBackRequested: FilePickerService.searchQuery = ""

  Item {
    id: contentRoot

    property real winW: 0
    property real winH: 0

    readonly property int layoutSpace: UserInterface.space(winW, winH, "layout")
    readonly property int sectionSpace: UserInterface.space(winW, winH, "section")
    readonly property int gutterSpace: UserInterface.space(winW, winH, "gutter")
    readonly property int actionSize: UserInterface.size(winW, winH, "titleLarge")
    readonly property int iconSize: UserInterface.size(winW, winH, "bodyLarge")
    readonly property int labelFontSize: UserInterface.size(winW, winH, "bodyCompact")
    readonly property int subLabelFontSize: UserInterface.size(winW, winH, "labelMedium")
    readonly property int rowHeight: UserInterface.size(winW, winH, "headlineSmall")

    property bool searchExpanded: false

    Connections {
      target: FilePickerService
      function onIsOpenChanged() {
        if (!FilePickerService.isOpen)
          contentRoot.searchExpanded = false;
      }
      function onSearchQueryChanged() {
        if (FilePickerService.searchQuery.length === 0 && !searchInput.activeFocus)
          contentRoot.searchExpanded = false;
      }
    }

    FolderListModel {
      id: folderModel
      folder: FilePickerService.currentFolder
      nameFilters: FilePickerService.activeNameFilters
      caseSensitive: false
      showDirs: FilePickerService.searchQuery.trim().length === 0
      showFiles: true
      showDirsFirst: true
      showHidden: FilePickerService.showHidden
      showDotAndDotDot: false
      sortField: FolderListModel.Name
    }

    RowLayout {
      anchors {
        fill: parent
        margins: contentRoot.layoutSpace
      }
      spacing: contentRoot.layoutSpace

      Rectangle {
        Layout.fillWidth: true
        Layout.preferredWidth: 2.6
        Layout.fillHeight: true
        color: "transparent"

        ColumnLayout {
          anchors.fill: parent
          spacing: contentRoot.sectionSpace

          Text {
            Layout.fillWidth: true
            Layout.preferredHeight: contentRoot.actionSize
            verticalAlignment: Text.AlignVCenter
            text: FilePickerService.title
            elide: Text.ElideRight
            font.family: UserInterface.textFont
            font.pixelSize: UserInterface.size(contentRoot.winW, contentRoot.winH, "bodyLarge")
            font.weight: Font.DemiBold
            color: Theme.text
          }

          Repeater {
            model: FilePickerService.bookmarks

            delegate: InteractiveSurface {
              id: bmRow
              required property var modelData
              readonly property bool active: FilePickerService.currentPath === modelData.path
              readonly property color targetFg: bmRow.active ? Theme.background : Theme.text

              Layout.fillWidth: true
              Layout.preferredHeight: UserInterface.size(contentRoot.winW, contentRoot.winH, "headlineMedium")
              radius: UserInterface.baseRadius
              color: "transparent"
              hoverColor: Theme.surface
              showHover: !bmRow.active
              rippleColor: bmRow.active ? Theme.background : Theme.primary
              pressedScale: 0.985
              onClicked: FilePickerService.navigatePath(bmRow.modelData.path)

              Rectangle {
                anchors.fill: parent
                radius: bmRow.radius
                color: Theme.primary
                opacity: bmRow.active ? 1.0 : 0.0

                Behavior on opacity {
                  EffectAnimation {}
                }
              }

              RowLayout {
                anchors {
                  fill: parent
                  leftMargin: contentRoot.layoutSpace
                  rightMargin: contentRoot.layoutSpace
                }
                spacing: contentRoot.sectionSpace

                Text {
                  text: bmRow.modelData.icon
                  font.family: UserInterface.iconFont
                  font.pixelSize: UserInterface.size(contentRoot.winW, contentRoot.winH, "bodyWide")
                  color: bmRow.targetFg
                }

                Text {
                  Layout.fillWidth: true
                  text: bmRow.modelData.label
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: contentRoot.labelFontSize
                  font.weight: Font.DemiBold
                  color: bmRow.targetFg
                }
              }
            }
          }

          Item {
            Layout.fillHeight: true
          }
        }
      }

      ColumnLayout {
        Layout.fillWidth: true
        Layout.preferredWidth: 7.4
        Layout.fillHeight: true
        spacing: contentRoot.sectionSpace

        RowLayout {
          Layout.fillWidth: true
          Layout.fillHeight: false
          Layout.preferredHeight: contentRoot.actionSize
          Layout.maximumHeight: contentRoot.actionSize
          spacing: contentRoot.gutterSpace

          IconButton {
            winW: contentRoot.winW
            winH: contentRoot.winH
            buttonSize: contentRoot.actionSize
            iconSize: contentRoot.iconSize
            topLeftRadius: UserInterface.baseRadius
            bottomLeftRadius: UserInterface.baseRadius
            topRightRadius: UserInterface.innerRadius
            bottomRightRadius: UserInterface.innerRadius
            icon: "arrow_back"
            interactive: FilePickerService.canGoBack
            opacity: interactive ? 1.0 : 0.4
            onClicked: FilePickerService.goBack()
          }

          IconButton {
            winW: contentRoot.winW
            winH: contentRoot.winH
            buttonSize: contentRoot.actionSize
            iconSize: contentRoot.iconSize
            radius: UserInterface.innerRadius
            icon: "arrow_forward"
            interactive: FilePickerService.canGoForward
            opacity: interactive ? 1.0 : 0.4
            onClicked: FilePickerService.goForward()
          }

          IconButton {
            winW: contentRoot.winW
            winH: contentRoot.winH
            buttonSize: contentRoot.actionSize
            iconSize: contentRoot.iconSize
            topLeftRadius: UserInterface.innerRadius
            bottomLeftRadius: UserInterface.innerRadius
            topRightRadius: UserInterface.baseRadius
            bottomRightRadius: UserInterface.baseRadius
            icon: "arrow_upward"
            interactive: !FilePickerService.isAtRoot
            opacity: interactive ? 1.0 : 0.4
            onClicked: FilePickerService.goUp()
          }

          Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: contentRoot.gutterSpace
            Layout.rightMargin: contentRoot.gutterSpace
            Layout.preferredHeight: contentRoot.actionSize
            radius: UserInterface.baseRadius
            color: Theme.surface
            clip: true

            Flickable {
              anchors {
                fill: parent
                leftMargin: contentRoot.sectionSpace
                rightMargin: contentRoot.sectionSpace
              }
              contentWidth: crumbRow.implicitWidth
              contentHeight: height
              clip: true

              Row {
                id: crumbRow
                anchors.verticalCenter: parent.verticalCenter
                spacing: contentRoot.gutterSpace

                Repeater {
                  model: FilePickerService.breadcrumbs

                  delegate: Row {
                    id: crumbItem
                    required property var modelData
                    required property int index
                    spacing: contentRoot.gutterSpace

                    Text {
                      visible: crumbItem.index > 0
                      anchors.verticalCenter: parent.verticalCenter
                      text: "chevron_right"
                      font.family: UserInterface.iconFont
                      font.pixelSize: contentRoot.labelFontSize
                      color: Theme.muted
                    }

                    InteractiveSurface {
                      height: contentRoot.actionSize - (contentRoot.gutterSpace * 2)
                      width: crumbLabel.implicitWidth + (contentRoot.sectionSpace * 1.5)
                      radius: UserInterface.innerRadius
                      color: "transparent"
                      hoverColor: Theme.overlay
                      rippleColor: Theme.primary
                      pressedScale: 0.96
                      onClicked: FilePickerService.navigatePath(crumbItem.modelData.path)

                      Text {
                        id: crumbLabel
                        anchors.centerIn: parent
                        text: crumbItem.modelData.label
                        font.family: UserInterface.textFont
                        font.pixelSize: contentRoot.subLabelFontSize
                        font.weight: crumbItem.index === FilePickerService.breadcrumbs.length - 1 ? Font.DemiBold : Font.Normal
                        color: crumbItem.index === FilePickerService.breadcrumbs.length - 1 ? Theme.text : Theme.muted
                      }
                    }
                  }
                }
              }
            }
          }

          Rectangle {
            id: searchPill
            readonly property real expandedWidth: Math.round(UserInterface.size(contentRoot.winW, contentRoot.winH, "filePickerWidth") * 0.24)
            Layout.preferredWidth: contentRoot.searchExpanded ? expandedWidth : contentRoot.actionSize
            Layout.preferredHeight: contentRoot.actionSize
            topLeftRadius: UserInterface.baseRadius
            bottomLeftRadius: UserInterface.baseRadius
            topRightRadius: UserInterface.innerRadius
            bottomRightRadius: UserInterface.innerRadius
            color: Theme.surface
            clip: true

            Behavior on Layout.preferredWidth {
              SpatialAnimation {}
            }

            RowLayout {
              anchors.fill: parent
              spacing: 0

              IconButton {
                winW: contentRoot.winW
                winH: contentRoot.winH
                buttonSize: contentRoot.actionSize
                iconSize: contentRoot.iconSize
                topLeftRadius: UserInterface.baseRadius
                bottomLeftRadius: UserInterface.baseRadius
                topRightRadius: UserInterface.innerRadius
                bottomRightRadius: UserInterface.innerRadius
                icon: "search"
                backgroundColor: "transparent"
                onClicked: {
                  contentRoot.searchExpanded = true;
                  Qt.callLater(() => searchInput.forceActiveFocus());
                }
              }

              TextInput {
                id: searchInput
                visible: contentRoot.searchExpanded
                Layout.fillWidth: true
                Layout.fillHeight: true
                verticalAlignment: TextInput.AlignVCenter
                text: FilePickerService.searchQuery
                font.family: UserInterface.textFont
                font.pixelSize: contentRoot.subLabelFontSize
                color: Theme.text
                clip: true
                onTextEdited: FilePickerService.searchQuery = text

                Text {
                  anchors.fill: parent
                  verticalAlignment: TextInput.AlignVCenter
                  text: "Filter..."
                  font: searchInput.font
                  color: Theme.muted
                  visible: searchInput.text.length === 0
                }
              }

              IconButton {
                visible: contentRoot.searchExpanded
                winW: contentRoot.winW
                winH: contentRoot.winH
                buttonSize: contentRoot.actionSize - contentRoot.gutterSpace
                iconSize: contentRoot.subLabelFontSize + 2
                radius: UserInterface.innerRadius
                icon: "close"
                backgroundColor: "transparent"
                iconColor: Theme.muted
                hoverIconColor: Theme.text
                onClicked: {
                  FilePickerService.searchQuery = "";
                  contentRoot.searchExpanded = false;
                }
              }
            }
          }

          IconButton {
            winW: contentRoot.winW
            winH: contentRoot.winH
            buttonSize: contentRoot.actionSize
            iconSize: contentRoot.iconSize
            radius: UserInterface.innerRadius
            icon: FilePickerService.showHidden ? "visibility" : "visibility_off"
            active: FilePickerService.showHidden
            onClicked: FilePickerService.toggleHidden()
          }

          IconButton {
            winW: contentRoot.winW
            winH: contentRoot.winH
            buttonSize: contentRoot.actionSize
            iconSize: contentRoot.iconSize
            topLeftRadius: UserInterface.innerRadius
            bottomLeftRadius: UserInterface.innerRadius
            topRightRadius: UserInterface.baseRadius
            bottomRightRadius: UserInterface.baseRadius
            icon: FilePickerService.gridMode ? "view_list" : "grid_view"
            onClicked: FilePickerService.toggleGridMode()
          }
        }

        Rectangle {
          Layout.fillWidth: true
          Layout.fillHeight: true
          radius: UserInterface.baseRadius
          color: Theme.surface
          clip: true

          Text {
            visible: folderModel.count === 0
            anchors.centerIn: parent
            text: FilePickerService.searchQuery.length > 0 ? "No matching files" : "Empty folder"
            font.family: UserInterface.textFont
            font.pixelSize: contentRoot.labelFontSize
            color: Theme.muted
          }

          ListView {
            id: listView
            visible: !FilePickerService.gridMode && folderModel.count > 0
            anchors {
              fill: parent
              margins: contentRoot.sectionSpace
            }
            spacing: contentRoot.gutterSpace
            clip: true
            model: folderModel

            SmoothScroll {}

            delegate: InteractiveSurface {
              id: listRow
              required property string fileName
              required property bool fileIsDir
              required property url fileUrl
              readonly property bool selected: !listRow.fileIsDir && FilePickerService.selectedUrl === listRow.fileUrl.toString()

              width: listView.width
              height: contentRoot.rowHeight
              radius: UserInterface.innerRadius * 2
              color: listRow.selected ? Theme.primaryTint : "transparent"
              showHover: !listRow.selected
              hoverColor: Theme.overlay
              rippleColor: Theme.primary
              pressedScale: 0.99
              onClicked: {
                if (listRow.fileIsDir)
                  FilePickerService.navigateTo(listRow.fileUrl);
                else if (listRow.selected)
                  FilePickerService.selectFile(listRow.fileUrl.toString());
                else
                  FilePickerService.selectedUrl = listRow.fileUrl.toString();
              }

              RowLayout {
                anchors {
                  fill: parent
                  leftMargin: contentRoot.sectionSpace
                  rightMargin: contentRoot.sectionSpace
                }
                spacing: contentRoot.sectionSpace

                Text {
                  text: listRow.fileIsDir ? "folder" : (FilePickerService.isImageName(listRow.fileName) ? "image" : "draft")
                  font.family: UserInterface.iconFont
                  font.pixelSize: contentRoot.iconSize
                  color: (listRow.fileIsDir || listRow.selected) ? Theme.primary : Theme.text
                }

                Text {
                  Layout.fillWidth: true
                  text: listRow.fileName
                  elide: Text.ElideRight
                  font.family: UserInterface.textFont
                  font.pixelSize: contentRoot.labelFontSize
                  font.weight: listRow.fileIsDir ? Font.DemiBold : Font.Normal
                  color: listRow.selected ? Theme.primary : Theme.text
                }
              }
            }
          }

          GridView {
            id: gridView
            visible: FilePickerService.gridMode && folderModel.count > 0
            anchors {
              fill: parent
              margins: contentRoot.sectionSpace
            }
            readonly property int targetCellSize: UserInterface.size(contentRoot.winW, contentRoot.winH, "filePickerCellSize")
            cellWidth: Math.max(targetCellSize, Math.floor(width / Math.max(1, Math.floor(width / targetCellSize))))
            cellHeight: targetCellSize
            clip: true
            model: folderModel

            SmoothScroll {}

            delegate: Item {
              id: gridCell
              required property string fileName
              required property bool fileIsDir
              required property url fileUrl
              readonly property bool selected: !gridCell.fileIsDir && FilePickerService.selectedUrl === gridCell.fileUrl.toString()

              width: gridView.cellWidth
              height: gridView.cellHeight

              InteractiveSurface {
                anchors {
                  fill: parent
                  margins: contentRoot.gutterSpace
                }
                radius: UserInterface.baseRadius
                color: gridCell.selected ? Theme.primaryTint : "transparent"
                showHover: !gridCell.selected
                hoverColor: Theme.overlay
                rippleColor: Theme.primary
                pressedScale: 0.96
                onClicked: {
                  if (gridCell.fileIsDir)
                    FilePickerService.navigateTo(gridCell.fileUrl);
                  else if (gridCell.selected)
                    FilePickerService.selectFile(gridCell.fileUrl.toString());
                  else
                    FilePickerService.selectedUrl = gridCell.fileUrl.toString();
                }

                ColumnLayout {
                  anchors {
                    fill: parent
                    margins: contentRoot.sectionSpace
                  }
                  spacing: contentRoot.gutterSpace

                  ClippingRectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: UserInterface.innerRadius * 2
                    color: gridCell.fileIsDir ? Theme.primaryTint : Theme.overlay

                    Image {
                      visible: !gridCell.fileIsDir && FilePickerService.isImageName(gridCell.fileName)
                      anchors.fill: parent
                      source: (!gridCell.fileIsDir && FilePickerService.isImageName(gridCell.fileName)) ? gridCell.fileUrl : ""
                      fillMode: Image.PreserveAspectCrop
                      asynchronous: true
                      sourceSize.width: gridView.targetCellSize * 2
                      sourceSize.height: gridView.targetCellSize * 2
                    }

                    Text {
                      visible: gridCell.fileIsDir || !FilePickerService.isImageName(gridCell.fileName)
                      anchors.centerIn: parent
                      text: gridCell.fileIsDir ? "folder" : "draft"
                      font.family: UserInterface.iconFont
                      font.pixelSize: UserInterface.size(contentRoot.winW, contentRoot.winH, "headlineLarge")
                      font.variableAxes: gridCell.fileIsDir ? ({
                        FILL: 1
                      }) : ({})
                      color: gridCell.fileIsDir ? Theme.primary : Theme.text
                    }
                  }

                  Text {
                    Layout.fillWidth: true
                    text: gridCell.fileName
                    elide: Text.ElideMiddle
                    horizontalAlignment: Text.AlignHCenter
                    font.family: UserInterface.textFont
                    font.pixelSize: contentRoot.subLabelFontSize
                    font.weight: gridCell.fileIsDir ? Font.DemiBold : Font.Normal
                    color: gridCell.selected ? Theme.primary : Theme.text
                  }
                }
              }
            }
          }
        }

        RowLayout {
          Layout.fillWidth: true
          Layout.fillHeight: false
          Layout.preferredHeight: contentRoot.actionSize
          Layout.maximumHeight: contentRoot.actionSize
          spacing: contentRoot.gutterSpace

          Item {
            Layout.fillWidth: true
          }

          InteractiveSurface {
            Layout.preferredWidth: contentRoot.actionSize * 2.1
            Layout.preferredHeight: contentRoot.actionSize
            radius: UserInterface.baseRadius
            color: Theme.surface
            hoverColor: Theme.overlay
            rippleColor: Theme.primary
            pressedScale: 0.96
            onClicked: FilePickerService.close()

            Text {
              anchors.centerIn: parent
              text: "Cancel"
              font.family: UserInterface.textFont
              font.pixelSize: contentRoot.subLabelFontSize
              font.weight: Font.Medium
              color: Theme.text
            }
          }

          InteractiveSurface {
            id: selectBtn
            readonly property bool canSelect: FilePickerService.selectedUrl.length > 0
            Layout.preferredWidth: contentRoot.actionSize * 2.2
            Layout.preferredHeight: contentRoot.actionSize
            radius: UserInterface.baseRadius
            color: selectBtn.canSelect ? Theme.primary : Theme.subtle
            hoverColor: Qt.lighter(Theme.primary, 1.08)
            rippleColor: Theme.background
            interactive: selectBtn.canSelect
            opacity: selectBtn.canSelect ? 1.0 : 0.6
            pressedScale: 0.96
            onClicked: FilePickerService.selectFile(FilePickerService.selectedUrl)

            Text {
              anchors.centerIn: parent
              text: "Select"
              font.family: UserInterface.textFont
              font.pixelSize: contentRoot.subLabelFontSize
              font.weight: Font.DemiBold
              color: selectBtn.canSelect ? Theme.background : Theme.muted
            }
          }
        }
      }
    }
  }
}
