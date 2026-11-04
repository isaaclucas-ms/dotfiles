import Quickshell
import Quickshell.Hyprland
import QtQuick

Row {
    spacing: 10

    Repeater {
        // keep real workspaces only, sorted by number
        model: Hyprland.workspaces.values
            .filter(w => w.id > 0)
            .sort((a, b) => a.id - b.id)

        Text {
            required property var modelData

            text: TextUtils.toRomanNumeral(modelData.id)
            color: modelData.focused ? Theme.accent : Theme.text
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
        }
    }
}