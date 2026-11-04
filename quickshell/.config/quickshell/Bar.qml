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
    
    implicitHeight: 33
    color: "transparent"

    //CENTER
    Shrine {
        anchors.centerIn: parent
    }

    //LEFT
    Row {
        visible: !bar.launcherOpen
        anchors.left: parent.left
        anchors.leftMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        spacing: 16

        //WORKSPACES
        Workspaces {}
        //CURRENT PLAYING
        Playing {}
    }
    //Launcher
    Launcher {
    visible: bar.launcherOpen
    anchors.left: parent.left
    anchors.leftMargin: 20
    anchors.verticalCenter: parent.verticalCenter
    onClosed: bar.launcherOpen = false
    }


    //RIGHT
    Row {
        anchors.right: parent.right
        anchors.rightMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        spacing: 12

        //TRAY

        //VOLUME
        Volume {}
        //WIFI
        Wifi {}
        //CLOCK
        Clock {}
        

    }
}