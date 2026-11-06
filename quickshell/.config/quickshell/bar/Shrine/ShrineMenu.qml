import Quickshell
import Quickshell.Wayland
import QtQuick
import "../.."

// Full-screen transparent overlay. It does NOT reserve space (exclusionMode Ignore),
// so the bar height never changes and it floats above any open window.
PanelWindow {
    id: win

    // Geometry of the "shrine" label in the bar, given by Shrine.qml
    property real tabX: 0
    property real tabY: 0
    property real tabW: 0
    property real tabH: 0

    // Background used to "cut" the outline where tab and box connect.
    // Swap for your own Theme color if you have one (e.g. Theme.background).
    property color bg: Theme.bg

    property int currentIndex: 1   // starts on Logout, like your mockup

    signal closeRequested()

    readonly property var entries: [
        { label: "ShutDown", cmd: ["systemctl", "poweroff"] },
        { label: "Logout",   cmd: ["hyprctl", "dispatch", "exit"] },   // with uwsm: ["uwsm", "stop"]
        { label: "Restart",  cmd: ["systemctl", "reboot"] }
    ]

    function run(i) {
        Quickshell.execDetached(entries[i].cmd)
        win.closeRequested()
    }

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "shrine-menu"
    color: "transparent"

    // Click anywhere outside the menu to close it
    MouseArea {
        anchors.fill: parent
        onClicked: win.closeRequested()
    }

    FocusScope {
        id: scope
        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()

        Keys.onPressed: event => {
            const n = win.entries.length
            if (event.key === Qt.Key_Left || event.key === Qt.Key_Up) {
                win.currentIndex = (win.currentIndex - 1 + n) % n
            } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Down) {
                win.currentIndex = (win.currentIndex + 1) % n
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                win.run(win.currentIndex)
            } else if (event.key === Qt.Key_Escape) {
                win.closeRequested()
            } else {
                return
            }
            event.accepted = true
        }

        // ---- Box with the options ----
        Rectangle {
            id: box

            property int padX: 14
            property int padY: 26

            width: row.implicitWidth + padX * 2
            height: row.implicitHeight + padY * 2
            x: win.tabX + win.tabW / 2 - width / 2
            y: win.tabY + win.tabH - 1      // top line overlaps the tab's bottom line

            color: win.bg
            border.color: Theme.text
            border.width: 1

            // swallow clicks on the empty part of the box
            MouseArea { anchors.fill: parent }

            Row {
                id: row
                anchors.centerIn: parent
                spacing: 12

                Repeater {
                    model: win.entries

                    Text {
                        required property int index
                        required property var modelData

                        text: "[" + modelData.label + "]"
                        color: index === win.currentIndex ? Theme.accent : Theme.text
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: win.currentIndex = index
                            onClicked: win.run(index)
                        }
                    }
                }
            }
        }

        // ---- "shrine" tab, drawn over the bar's own label ----
        Rectangle {
            id: tab
            x: win.tabX
            y: win.tabY
            width: win.tabW
            height: win.tabH
            color: win.bg
            border.color: Theme.text
            border.width: 1

            Text {
                anchors.centerIn: parent
                text: "shrine"
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
                font.bold: true
            }

            // click the tab again to close
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: win.closeRequested()
            }
        }

        // Erases the box's top line under the tab so both outlines join
        Rectangle {
            x: tab.x + 1
            y: box.y
            width: tab.width - 2
            height: 1
            color: win.bg
        }
    }
}
