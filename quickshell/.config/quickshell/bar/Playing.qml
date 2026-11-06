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
    }
}