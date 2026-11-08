import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import ".."

Row {
    id: root
    spacing: 10

    required property var barWindow
    property bool expanded: false
    readonly property bool hasItems: SystemTray.items.values.length > 0

    // ---------- left click: focus the window, or ask the app to show itself ----------
    function openApp(item) {
        const id = (item.id || "").toLowerCase()
        const title = (item.title || "").toLowerCase()

        const match = ToplevelManager.toplevels.values.find(t => {
            const app = (t.appId || "").toLowerCase()
            if (app === "") return false
            return (id !== "" && (app === id || app.includes(id) || id.includes(app)))
                || (title !== "" && (app.includes(title) || title.includes(app)))
        })

        if (match) match.activate()      // window exists: bring it to the front
        else item.activate()             // no window: the app is hidden in the tray
    }

    // ---------- right click: show the app's own menu ----------
    property var menuStack: []
    readonly property var currentMenu:
        menuStack.length > 0 ? menuStack[menuStack.length - 1] : null

    function showMenu(slot, menuHandle) {
        const p = slot.mapToItem(null, 0, slot.height)
        popup.anchor.rect.x = p.x
        popup.anchor.rect.y = p.y + 6
        popup.anchor.rect.width = slot.width
        popup.anchor.rect.height = 1
        menuStack = [menuHandle]
        popup.visible = true
    }

    function clean(s) { return (s || "").replace(/[_&]/g, "") }

    // ---------- the dot ----------
    Item {
        width: 14
        height: 14
        anchors.verticalCenter: parent.verticalCenter

        Rectangle {
            anchors.centerIn: parent
            width: 10
            height: 10
            radius: 5
            color: root.hasItems ? (dotMouse.containsMouse ? Theme.accent : Theme.text)
                                 : "transparent"
            border.color: dotMouse.containsMouse ? Theme.accent : Theme.text
            border.width: 1
        }

        MouseArea {
            id: dotMouse
            anchors.fill: parent
            anchors.margins: -8
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.expanded = !root.expanded; popup.visible = false }
        }
    }

    // ---------- the icons ----------
    Row {
        visible: root.expanded && root.hasItems
        spacing: 8
        anchors.verticalCenter: parent.verticalCenter

        Repeater {
            model: SystemTray.items

            delegate: MouseArea {
                id: slot
                required property var modelData

                width: 20
                height: 20
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                cursorShape: Qt.PointingHandCursor
                onClicked: event => {
                    const it = slot.modelData
                    console.log("tray click:", it.id, "|", it.title, "| button", event.button,
                                "| hasMenu", it.hasMenu)

                    if (event.button === Qt.LeftButton) {
                        if (it.onlyMenu && it.hasMenu) root.showMenu(slot, it.menu)
                        else root.openApp(it)
                    } else if (event.button === Qt.MiddleButton) {
                        it.secondaryActivate()
                    } else if (it.hasMenu) {
                        root.showMenu(slot, it.menu)
                    }
                }

                IconImage {
                    anchors.fill: parent
                    source: slot.modelData.icon
                }
            }
        }
    }

    // ---------- the menu window ----------
    QsMenuOpener { id: opener; menu: root.currentMenu }

    PopupWindow {
        id: popup
        anchor.window: root.barWindow
        visible: false
        color: "transparent"
        implicitWidth: 240
        implicitHeight: list.implicitHeight + 16

        Timer {
            interval: 1500
            running: popup.visible && !hover.hovered
            onTriggered: popup.visible = false
        }

        Rectangle {
            anchors.fill: parent
            color: Qt.alpha(Theme.bg, 0.95)
            border.color: Theme.text
            border.width: 1

            HoverHandler { id: hover }

            Column {
                id: list
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 8

                Rectangle {
                    visible: root.menuStack.length > 1
                    width: list.width
                    height: 28
                    color: backMouse.containsMouse ? Theme.bgActive : "transparent"
                    Text {
                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: "‹ back"
                        color: Theme.active
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize
                    }
                    MouseArea {
                        id: backMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.menuStack = root.menuStack.slice(0, -1)
                    }
                }

                Repeater {
                    model: opener.children

                    delegate: Item {
                        id: entry
                        required property var modelData
                        width: list.width
                        height: modelData.isSeparator ? 9 : 28

                        Rectangle {
                            visible: entry.modelData.isSeparator
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width
                            height: 1
                            color: Theme.text
                            opacity: 0.35
                        }

                        Rectangle {
                            visible: !entry.modelData.isSeparator
                            anchors.fill: parent
                            color: rowMouse.containsMouse && entry.modelData.enabled
                                   ? Theme.bgActive : "transparent"

                            Text {
                                x: 8
                                width: parent.width - 32
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                text: root.clean(entry.modelData.text)
                                color: Theme.text
                                opacity: entry.modelData.enabled ? 1 : 0.4
                                font.family: Theme.font
                                font.pixelSize: Theme.fontSize
                            }

                            Text {
                                visible: entry.modelData.hasChildren
                                anchors.right: parent.right
                                anchors.rightMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                text: "›"
                                color: Theme.text
                                font.family: Theme.font
                                font.pixelSize: Theme.fontSize
                            }

                            MouseArea {
                                id: rowMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                enabled: entry.modelData.enabled
                                onClicked: {
                                    if (entry.modelData.hasChildren) {
                                        root.menuStack = root.menuStack.concat([entry.modelData])
                                    } else {
                                        entry.modelData.triggered()
                                        popup.visible = false
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}