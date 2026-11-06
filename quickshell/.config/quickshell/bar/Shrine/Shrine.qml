import Quickshell
import QtQuick
import Quickshell.Io
import "../.."

//Centered Text
Rectangle {
    id: root

    function openMenu() {
    const p = root.mapToItem(null, 0, 0)
    root.menuTabX = p.x
    root.menuTabY = p.y
    root.menuOpen = true
    }

    IpcHandler {
        target: "shrine"
        function toggle(): void {
            if (root.menuOpen)
                root.menuOpen = false
            else
                root.openMenu()
        }
    }

    property int padX: 10
    property int padY: 1

    property bool menuOpen: false
    property real menuTabX: 0
    property real menuTabY: 0

    width: label.implicitWidth + padX * 2
    height: label.implicitHeight + padY * 2

    color: "transparent"
    border.color: Theme.text
    border.width: 1
    anchors.verticalCenter: parent.verticalCenter

    Text {
        id: label
        anchors.centerIn: parent
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        font.bold: true
        text: "shrine"
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.openMenu()
    }

    // Created only while open, so it always starts fresh
    LazyLoader {
        active: root.menuOpen

        ShrineMenu {
            screen: QsWindow.window ? QsWindow.window.screen : null
            tabX: root.menuTabX
            tabY: root.menuTabY
            tabW: root.width
            tabH: root.height
            onCloseRequested: root.menuOpen = false
        }
    }
}
