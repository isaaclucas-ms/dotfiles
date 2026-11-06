import QtQuick
import Quickshell
import Quickshell.Hyprland
import ".."

Text {
    id: submapDisplay
    
    // Set a default string for when no submap (or the global map) is active
    text: "" 
    color: Theme.accent
    anchors.verticalCenter: parent.verticalCenter

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            // Check if the incoming event name is 'submap'
            if (event.name === "submap") {
                // event.data contains the name of the submap string sent by Hyprland
                if (event.data === "") {
                    submapDisplay.text = ""
                } else {
                    submapDisplay.text = event.data
                }
            }
        }
    }
}
