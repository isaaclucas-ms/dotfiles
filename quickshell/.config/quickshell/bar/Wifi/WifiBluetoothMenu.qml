import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Bluetooth
import "../.."

PopupWindow {
    id: menu

    // ---------- window ----------
    anchor.rect.x: anchor.window ? anchor.window.width - width - 15 : 0
    anchor.rect.y: anchor.window ? anchor.window.height + 6 : 0
    implicitWidth: 420
    implicitHeight: col.implicitHeight + 20
    color: "transparent"
    visible: false

    // ---------- state ----------
    property string tab: "wifi"          // "wifi" or "bluetooth"
    property string status: ""           // last error message, if any
    property var networks: []            // parsed wifi list

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var btDevices: {
        if (!adapter) return []
        return adapter.devices.values
            .filter(d => d.name !== "")
            .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired)
                            || a.name.localeCompare(b.name))
    }

    // ---------- helpers ----------
    function bars(s) {
        return s > 75 ? "▂▄▆█" : s > 50 ? "▂▄▆" : s > 25 ? "▂▄" : "▂"
    }

    function run(args) {
        status = ""
        actionProc.command = args
        actionProc.running = true
    }

    function btAction(d) {
        if (d.connected) d.disconnect()
        else if (d.paired) d.connect()
        else { d.trusted = true; d.pair() }
    }

    component L: Text {
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
    }

    // ---------- wifi: reading the list ----------
    Process {
        id: listProc
        command: ["nmcli", "-t", "-f", "IN-USE,SIGNAL,SECURITY,SSID", "device", "wifi", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const best = {}
                for (const line of this.text.split("\n")) {
                    const m = line.match(/^([^:]*):([^:]*):([^:]*):(.*)$/)
                    if (!m) continue
                    const ssid = m[4].replace(/\\:/g, ":")
                    if (ssid === "") continue
                    const net = { ssid: ssid, signal: parseInt(m[2]) || 0,
                                  secure: m[3] !== "", active: m[1] === "*" }
                    const old = best[ssid]
                    if (!old || net.active || (!old.active && net.signal > old.signal))
                        best[ssid] = net
                }
                menu.networks = Object.values(best)
                    .sort((a, b) => (b.active - a.active) || (b.signal - a.signal))
            }
        }
    }

    Process { id: rescanProc; command: ["nmcli", "device", "wifi", "rescan"] }

    Timer {
        interval: 6000
        running: menu.visible && menu.tab === "wifi"
        repeat: true
        triggeredOnStart: true
        onTriggered: listProc.running = true
    }

    // ---------- wifi: connect / disconnect ----------
    Process {
        id: actionProc
        stderr: StdioCollector {
            onStreamFinished: {
                const t = this.text.trim()
                if (t === "") return
                menu.status = t.indexOf("Secrets were required") >= 0
                    ? "needs a password: connect once with nmtui"
                    : t.split("\n")[0]
            }
        }
        onExited: refreshTimer.restart()
    }
    Timer { id: refreshTimer; interval: 1500; onTriggered: listProc.running = true }

    // ---------- bluetooth: scan only while the tab is open ----------
    Binding {
        target: menu.adapter
        property: "discovering"
        value: menu.visible && menu.tab === "bluetooth"
               && menu.adapter !== null && menu.adapter.enabled
        when: menu.adapter !== null
    }

    onVisibleChanged: {
        if (visible) { status = ""; rescanProc.running = true }
    }

    // ---------- close when clicking elsewhere ----------
    // HyprlandFocusGrab {
    //     windows: menu.anchor.window ? [menu, menu.anchor.window] : [menu]
    //     active: menu.visible
    //     onCleared: menu.visible = false
    // }

    // ---------- the panel ----------
    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(Theme.bg, 0.9)
        border.color: Theme.text
        border.width: 1

        Column {
            id: col
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 10
            spacing: 6

            // header:  [      WIFI      BLUETOOTH      ]
            Rectangle {
                width: parent.width
                height: 30
                color: "transparent"
                border.color: Theme.text
                border.width: 1

                L { x: 6; anchors.verticalCenter: parent.verticalCenter; text: "[" }
                L { anchors.right: parent.right; anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter; text: "]" }

                Row {
                    anchors.centerIn: parent
                    spacing: 50
                    L {
                        text: "WIFI"
                        color: menu.tab === "wifi" ? Theme.active : Theme.text
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: menu.tab = "wifi" }
                    }
                    L {
                        text: "BLUETOOTH"
                        color: menu.tab === "bluetooth" ? Theme.active : Theme.text
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: menu.tab = "bluetooth" }
                    }
                }
            }

            // ----- wifi rows -----
            Repeater {
                model: menu.tab === "wifi" ? menu.networks.slice(0, 4) : []

                delegate: Rectangle {
                    id: wrow
                    required property var modelData
                    width: col.width
                    height: 30
                    color: modelData.active ? Theme.bgActive
                         : wmouse.containsMouse ? Qt.alpha(Theme.bgActive, 0.5)
                         : "transparent"

                    MouseArea {
                        id: wmouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (wrow.modelData.active)
                                menu.run(["nmcli", "connection", "down", "id", wrow.modelData.ssid])
                            else
                                menu.run(["nmcli", "device", "wifi", "connect", wrow.modelData.ssid])
                        }
                    }

                    L { x: 8; width: 50; anchors.verticalCenter: parent.verticalCenter
                        text: menu.bars(wrow.modelData.signal) }
                    L { x: 66; width: parent.width - 66 - 110; elide: Text.ElideRight
                        anchors.verticalCenter: parent.verticalCenter
                        text: wrow.modelData.ssid
                        color: wrow.modelData.active ? Theme.accent : Theme.text }
                    L { anchors.right: parent.right; anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        visible: wrow.modelData.active; text: "[Disconnect]" }
                }
            }

            // ----- bluetooth rows -----
            Repeater {
                model: menu.tab === "bluetooth" ? menu.btDevices.slice(0, 4) : []

                delegate: Rectangle {
                    id: brow
                    required property var modelData
                    width: col.width
                    height: 30
                    color: modelData.connected ? Theme.bgActive
                         : bmouse.containsMouse ? Qt.alpha(Theme.bgActive, 0.5)
                         : "transparent"

                    // once pairing succeeds, connect right away
                    Connections {
                        target: brow.modelData
                        function onPairedChanged() {
                            if (brow.modelData.paired) brow.modelData.connect()
                        }
                    }

                    MouseArea {
                        id: bmouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: menu.btAction(brow.modelData)
                    }

                    L { x: 8; width: parent.width - 8 - 110; elide: Text.ElideRight
                        anchors.verticalCenter: parent.verticalCenter
                        text: (brow.modelData.connected ? "Connected: " : "") + brow.modelData.name
                        color: brow.modelData.connected ? Theme.accent : Theme.text }
                    L { anchors.right: parent.right; anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: brow.modelData.connected ? "[Disconnect]"
                            : brow.modelData.pairing ? "[...]"
                            : !brow.modelData.paired ? "[Pair]" : "[Connect]" }
                }
            }

            // ----- bluetooth messages -----
            L { visible: menu.tab === "bluetooth" && menu.adapter === null
                text: "no bluetooth adapter (is bluetooth.service running?)" }
            L { visible: menu.tab === "bluetooth" && menu.adapter !== null && !menu.adapter.enabled
                text: "[ turn bluetooth on ]"
                color: Theme.accent
                MouseArea { anchors.fill: parent; onClicked: menu.adapter.enabled = true } }
            L { visible: menu.tab === "bluetooth" && menu.adapter !== null && menu.adapter.discovering
                text: "scanning..." }

            // ----- error line -----
            L { visible: menu.status !== ""; width: col.width; elide: Text.ElideRight
                text: menu.status; color: Theme.accent }
        }
    }
}