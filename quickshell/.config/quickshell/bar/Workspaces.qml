import Quickshell
import Quickshell.Hyprland
import QtQuick
import ".."

Row {
    spacing: 10
    anchors.verticalCenter: parent.verticalCenter

    Repeater {
        // keep real workspaces only, sorted by number
        model: Hyprland.workspaces.values
            .filter(w => w.id > 0)
            .sort((a, b) => a.id - b.id)

        Text {
            required property var modelData

            text: modelData.id
            color: modelData.focused ? Theme.accent : Theme.text
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
        }
    }
}