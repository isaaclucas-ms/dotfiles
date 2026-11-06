import Quickshell
import Quickshell.Io
import QtQuick
import "../.."

Text {
    id: root
    color: Theme.text
    font.family: Theme.font
    font.pixelSize: Theme.fontSize
    anchors.verticalCenter: parent.verticalCenter

    signal clicked()

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    // 1. Where we store the result
    property string ssid: ""

    // 2. The label is built from it (a binding, like in Clock)
    text: ssid === "" ? "[ WIFI: OFFLINE ]" : "[ WIFI: " + ssid + " ]"

    // 3. Run the command and read the result
    Process {
        id: proc
        command: ["nmcli", "-t", "-f", "TYPE,STATE,CONNECTION", "device"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.split("\n")
                const wifi = lines.find(l => l.startsWith("wifi:connected:"))
                root.ssid = wifi ? wifi.substring("wifi:connected:".length) : ""
            }
        }
    }

    // 4. Rerun it every 5 seconds
    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: proc.running = true
    }
}