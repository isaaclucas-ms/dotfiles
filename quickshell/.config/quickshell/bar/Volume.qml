import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import ".."

Text {
    id: root
    color: Theme.text
    font.family: Theme.font
    font.pixelSize: Theme.fontSize
    anchors.verticalCenter: parent.verticalCenter

    // the current output device, and values derived from it
    property var sink: Pipewire.defaultAudioSink
    property bool ready: sink !== null && sink.audio !== null
    property bool muted: ready ? sink.audio.muted : false
    property int percent: ready ? Math.round(sink.audio.volume * 100) : 0

    text: muted ? "[ VOLUME MUTED ]" : "[ VOLUME " + percent + "% ]"

    // makes the sink's properties available
    PwObjectTracker { objects: [root.sink] }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        // click: toggle mute
        onClicked: {
            if (root.ready)
                root.sink.audio.muted = !root.sink.audio.muted
        }

        // scroll: change volume
        onWheel: wheel => {
            if (!root.ready) return
            const step = wheel.angleDelta.y > 0 ? 0.05 : -0.05
            const next = root.sink.audio.volume + step
            root.sink.audio.volume = Math.max(0, Math.min(1, Math.round(next * 100) / 100))
        }
    }
}