import Quickshell
import QtQuick
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: bar

    property bool launcherOpen: false

    WlrLayershell.keyboardFocus: launcherOpen
        ? WlrKeyboardFocus.Exclusive
        : WlrKeyboardFocus.None

    IpcHandler {
        target: "launcher"
        function toggle(): void {
            bar.launcherOpen = !bar.launcherOpen
        }
    }

    anchors {
        top: true
        left: true
        right: true
    }
    
    implicitHeight: 36
    color: "transparent"

    //CENTER
    Shrine {
        anchors.centerIn: parent
    }

    //LEFT
    Row {
        visible: !bar.launcherOpen
        anchors.left: parent.left
        anchors.leftMargin: 15
        anchors.verticalCenter: parent.verticalCenter
        spacing: 16

        Divisor {}
        //WORKSPACES
        Workspaces {}
        //CURRENT PLAYING
        Playing {}

        Divisor {}
    }
    //Launcher
    Launcher {
    visible: bar.launcherOpen
    anchors.left: parent.left
    anchors.leftMargin: 15
    anchors.verticalCenter: parent.verticalCenter
    onClosed: bar.launcherOpen = false
    }


    //RIGHT
    Row {
        anchors.right: parent.right
        anchors.rightMargin: 15
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12

        Divisor {}
        //TRAY

        //VOLUME
        Volume {}
        //WIFI
        Wifi {}
        //CLOCK
        Clock {}

        Divisor {}
        

    }
}
