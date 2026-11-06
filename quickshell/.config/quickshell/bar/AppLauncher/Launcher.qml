import QtQuick
import Quickshell
import "../.."

Item {
    id: root
    signal closed()

    // ---------- settings ----------
    readonly property int visibleCount: 3

    // ---------- state (things that change) ----------
    property string query: ""
    property int selected: 0   // index of the highlighted result in `results`
    property int offset: 0     // index of the first result shown on screen

    // ---------- derived data (recalculated automatically) ----------
    readonly property var allApps: DesktopEntries.applications.values
        .filter(e => !e.noDisplay)
        .sort((a, b) => a.name.localeCompare(b.name))

    readonly property var results: {
        const q = query.trim().toLowerCase()
        if (q === "") return allApps
        const starts = allApps.filter(e => e.name.toLowerCase().startsWith(q))
        const inside = allApps.filter(e => !e.name.toLowerCase().startsWith(q)
                                        && e.name.toLowerCase().includes(q))
        return starts.concat(inside)
    }

    readonly property var visibleResults: results.slice(offset, offset + visibleCount)

    // ---------- functions ----------
    function move(delta) {
        if (results.length === 0) return
        selected = Math.max(0, Math.min(results.length - 1, selected + delta))
        if (selected < offset) offset = selected
        if (selected >= offset + visibleCount) offset = selected - visibleCount + 1
    }

    function launch() {
        if (results.length === 0) return
        results[selected].execute()
        closed()
    }

    function esc(s) {
        return s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
    }

    // wraps the part of the name that matches the query in the orange color
    function highlight(name) {
        const q = query.trim()
        const i = q === "" ? -1 : name.toLowerCase().indexOf(q.toLowerCase())
        if (i < 0) return esc(name)
        return esc(name.slice(0, i))
            + "<font color='" + Theme.accent + "'>" + esc(name.slice(i, i + q.length)) + "</font>"
            + esc(name.slice(i + q.length))
    }

    // ---------- a reusable styled label ----------
    component L: Text {
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
    }

    // ---------- layout ----------
    implicitWidth: field.width + 16 + row.implicitWidth
    implicitHeight: field.height

    // reset every time the launcher opens
    onVisibleChanged: {
        if (visible) {
            input.text = ""
            selected = 0
            offset = 0
            input.forceActiveFocus()
        }
    }

    // the input box:  [      Obs      ]
    Rectangle {
        id: field
        width: 320
        height: input.implicitHeight + 6
        color: "transparent"
        border.color: Theme.text
        border.width: 1

        L { x: 6; anchors.verticalCenter: parent.verticalCenter; text: "[" }
        L { anchors.right: parent.right; anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter; text: "]" }

        TextInput {
            id: input
            anchors.fill: parent
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignHCenter
            color: Theme.active
            font.family: Theme.font
            font.pixelSize: Theme.fontSize

            onTextChanged: {
                root.query = text
                root.selected = 0
                root.offset = 0
            }

            Keys.onEscapePressed: root.closed()
            Keys.onReturnPressed: root.launch()
            Keys.onEnterPressed: root.launch()
            Keys.onRightPressed: root.move(1)
            Keys.onLeftPressed: root.move(-1)
            Keys.onTabPressed: root.move(1)
            Keys.onBacktabPressed: root.move(-1)
        }
    }

    // the results:  ‹ [Obsidian] OBS Zen-Browser ›
    Row {
        id: row
        anchors.left: field.right
        anchors.leftMargin: 12
        anchors.verticalCenter: field.verticalCenter
        spacing: 0

        L { text: "‹"; opacity: root.offset > 0 ? 1 : 0 }

        Repeater {
            model: root.visibleResults

            delegate: Row {
                id: item
                required property var modelData
                required property int index
                readonly property bool isSelected: root.offset + index === root.selected

                L { text: "["; color: Theme.active; opacity: item.isSelected ? 1 : 0 }
                L { text: root.highlight(item.modelData.name); textFormat: Text.StyledText }
                L { text: "]"; color: Theme.active; opacity: item.isSelected ? 1 : 0 }
            }
        }

        L { visible: root.results.length === 0; text: "no match" }

        L { text: "›"; opacity: root.offset + root.visibleCount < root.results.length ? 1 : 0 }
    }
}