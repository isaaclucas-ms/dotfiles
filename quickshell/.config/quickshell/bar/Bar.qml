import Quickshell
import QtQuick
import Quickshell.Io
import Quickshell.Wayland
import "./AppLauncher/" as AppLauncher
import "./Shrine/" as ShrineMenu
import "./Wifi/" as Wifi
import ".."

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

    Wifi.WifiBluetoothMenu {
    id: netMenu
    anchor.window: bar
    }

    anchors {
        top: true
        left: true
        right: true
    }
    
    implicitHeight: 30
    color: "#CC242A30"
    //color: "transparent"
    //CENTER
    Row {
        anchors.centerIn: parent
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        Divisor {}
        ShrineMenu.Shrine {}

        Divisor {}
    }

    //LEFT
    Row {
        visible: !bar.launcherOpen
        anchors.left: parent.left
        anchors.leftMargin: 15
        anchors.verticalCenter: parent.verticalCenter
        spacing: 20

        Divisor {}
        //WORKSPACES
        Workspaces {}
        //CURRENT PLAYING
        Playing {}

        Submap {anchors.verticalCenter: parent.verticalCenter}
    }
    //Launcher
    AppLauncher.Launcher {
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
        spacing: 20

        //TRAY
        Tray {
            anchors.verticalCenter: parent.verticalCenter
            barWindow: bar
        }
        //VOLUME
        Volume {}
        //WIFI
        Wifi.Wifi { onClicked: netMenu.visible = !netMenu.visible }
        //CLOCK
        Clock {}

        Divisor {}
        

    }
}
