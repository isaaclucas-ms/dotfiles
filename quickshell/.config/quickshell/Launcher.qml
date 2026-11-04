import QtQuick

Item {
    id: root
    signal closed()

    implicitWidth: 280
    implicitHeight: input.implicitHeight

    // every time the launcher appears: clear the field and grab focus
    onVisibleChanged: {
        if (visible) {
            input.text = ""
            input.forceActiveFocus()
        }
    }

    TextInput {
        id: input
        anchors.fill: parent
        horizontalAlignment: TextInput.AlignHCenter
        color: Theme.active
        font.family: Theme.font
        font.pixelSize: Theme.fontSize

        Keys.onEscapePressed: root.closed()
    }
}