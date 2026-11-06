import Quickshell
import QtQuick
import ".."

Text {
    color: Theme.text
    font.family: Theme.font
    font.pixelSize: Theme.fontSize
    anchors.verticalCenter: parent.verticalCenter

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    text: "[ " + Qt.formatDateTime(clock.date, "hh:mm") + " ]"



}