import Quickshell
import Quickshell.Services.Mpris
import QtQuick
import ".."

Text {
    id: root

    // prefer a player that's playing, otherwise take the first one
    property var player: Mpris.players.values.find(p => p.isPlaying)
                         || Mpris.players.values[0]
                         || null

    visible: player !== null && player.trackTitle !== ""
    text: player ? player.trackTitle : ""

    // long titles get cut with "..."
    elide: Text.ElideRight
    width: Math.min(implicitWidth, 320)

    color: Theme.active
    font.family: Theme.font
    font.pixelSize: Theme.fontSize
    anchors.verticalCenter: parent.verticalCenter

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            if (root.player && root.player.canTogglePlaying)
                root.player.togglePlaying()
        }

        onWheel: wheel => {
            if (!root.player || scrollCooldown.running) return

            if (wheel.angleDelta.y > 0) {
                // scroll up: restart the song
                if (root.player.canSeek && root.player.positionSupported)
                    root.player.position = 0
            } else if (wheel.angleDelta.y < 0) {
                // scroll down: next song
                if (root.player.canGoNext)
                    root.player.next()
            }
            scrollCooldown.restart()
        }
    }

    // a single scroll gesture fires many wheel events (especially on touchpads),
    // so ignore further events for a moment to avoid skipping several songs
    Timer {
        id: scrollCooldown
        interval: 350
    }
}