import Quickshell
import QtQuick

//Centered Text
Rectangle {
    id: root

    property int padX: 15
    property int padY: 4

    width: label.implicitWidth + padX * 2
    height: label.implicitHeight + padY * 2

    color: "transparent"
    border.color: Theme.text
    border.width: 1

    Text {
        id: label
        anchors.centerIn: parent
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        font.bold: true
        text: "shrine"
    }
}