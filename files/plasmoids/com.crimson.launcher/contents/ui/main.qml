// Caelestia-style launcher: applications with search at the bottom, and / for commands.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5

PlasmoidItem {
    id: root
    Plasmoid.icon: "start-here-kde-symbolic"
    toolTipMainText: ""
    toolTipSubText: ""
    hideOnWindowDeactivate: true
    preferredRepresentation: compactRepresentation
    property var apps: []
    property var walls: []
    readonly property string wallTool: "python3 " + q(decodeURIComponent(Qt.resolvedUrl("../code/walls.py").toString().replace("file://", "")))
    function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'" }
    readonly property string listApps: "python3 " + q(decodeURIComponent(Qt.resolvedUrl("../code/apps.py").toString().replace("file://", "")))
    P5.DataSource {
        id: sh
        engine: "executable"
        onNewData: (cmd, d) => {
            disconnectSource(cmd)
            try {
                if (cmd === root.listApps) root.apps = JSON.parse(d.stdout)
                else if (cmd === root.wallTool + " list") root.walls = JSON.parse(d.stdout)
            } catch (e) { }
        }
    }
    // Detached with its own output, so the app is not tied to the launcher's pipes.
    function run(c) { expanded = false; sh.connectSource("setsid -f " + c + " >/dev/null 2>&1") }
    function prompt(m) { return "gdbus call --session --dest org.kde.LogoutPrompt --object-path /LogoutPrompt --method org.kde.LogoutPrompt." + m }
    readonly property var commands: [
        { name: "/lock", note: "Lock the screen", icon: "system-lock-screen", cmd: "loginctl lock-session" },
        { name: "/sleep", note: "Suspend the computer", icon: "system-suspend", cmd: "systemctl suspend" },
        { name: "/logout", note: "Log out", icon: "system-log-out", cmd: prompt("promptLogout") },
        { name: "/restart", note: "Restart the computer", icon: "system-reboot", cmd: prompt("promptReboot") },
        { name: "/shutdown", note: "Shut down", icon: "system-shutdown", cmd: prompt("promptShutDown") },
        { name: "/terminal", note: "Open Kitty", icon: "kitty", cmd: "kitty" },
        { name: "/files", note: "Open the file manager", icon: "system-file-manager", cmd: "dolphin" },
        { name: "/settings", note: "System Settings", icon: "preferences-system", cmd: "systemsettings" },
        { name: "/wifi", note: "Wi-Fi settings", icon: "network-wireless", cmd: "kcmshell6 kcm_networkmanagement" },
        { name: "/bluetooth", note: "Bluetooth settings", icon: "preferences-system-bluetooth", cmd: "kcmshell6 kcm_bluetooth" },
        { name: "/wallpaper", note: "Change the wallpaper (from Pictures and Videos)", icon: "preferences-desktop-wallpaper", fill: "/wallpaper " },
        { name: "/live", note: "Set a live wallpaper (video or GIF)", icon: "video-x-generic", fill: "/live " },
        { name: "/tile", note: "Turn automatic window tiling on or off", icon: "view-grid", cmd: "gdbus call --session --dest org.kde.kglobalaccel --object-path /component/kwin --method org.kde.kglobalaccel.Component.invokeShortcut CrimsonTile" },
        { name: "/web", note: "Search the web: /web words", icon: "internet-web-browser", cmd: "" }
    ]
    function results(text) {
        const s = text.trim().toLowerCase()
        if (s.startsWith("/")) {
            const m = s.match(/^\/(wallpaper|live)(?: (.*))?$/)
            if (m) {
                const live = m[1] === "live"
                const list = walls.filter(w => (!live || w.live) && w.name.toLowerCase().includes(m[2] || ""))
                const poppies = { name: "Crimson Poppies", note: "Built-in live wallpaper", icon: "preferences-desktop-wallpaper", wall: "" }
                return (m[2] ? [] : [poppies]).concat(list)
            }
            if (s.startsWith("/web ")) return [{ name: "Search the web", note: text.trim().slice(5), icon: "internet-web-browser",
                cmd: "xdg-open " + q("https://duckduckgo.com/?q=" + encodeURIComponent(text.trim().slice(5))) }]
            return commands.filter(c => c.name.startsWith(s))
        }
        if (!s) return apps
        const score = a => { const n = a.name.toLowerCase(); return n.startsWith(s) ? 0 : n.includes(s) ? 1 : (a.note + " " + a.words).toLowerCase().includes(s) ? 2 : 9 }
        return apps.filter(a => score(a) < 9).sort((a, b) => score(a) - score(b))
    }
    function open(item) {
        if (!item) return
        if (item.fill) { searchText = item.fill; return }
        if (item.wall !== undefined) run(wallTool + " set " + q(item.wall))
        else if (item.path) run("kioclient exec " + q(item.path))
        else if (item.cmd) run(item.cmd)
    }
    property string searchText: ""
    function reload() { sh.connectSource(listApps); sh.connectSource(wallTool + " list") }
    Component.onCompleted: reload()
    onExpandedChanged: function(open) { if (open) { searchText = ""; reload() } }

    compactRepresentation: MouseArea {
        Layout.minimumWidth: 40; Layout.preferredWidth: 40
        onClicked: root.expanded = !root.expanded
        Kirigami.Icon { anchors.centerIn: parent; width: 24; height: 24; source: Plasmoid.icon; isMask: true; color: "#ff4060" }
    }
    fullRepresentation: Item {
        id: view
        Layout.preferredWidth: 520; Layout.preferredHeight: 540
        Layout.minimumWidth: 520; Layout.minimumHeight: 540
        ColumnLayout {
            id: body
            width: parent.width; height: parent.height; spacing: 10
            transform: Translate { id: shift }
            ParallelAnimation {
                id: enter
                NumberAnimation { target: shift; property: "y"; from: 40; to: 0; duration: 500; easing.type: Easing.OutBack }
                NumberAnimation { target: body; property: "opacity"; from: 0; to: 1; duration: 400 }
            }
            Connections {
                target: root
                function onExpandedChanged() { if (root.expanded) { list.currentIndex = 0; search.forceActiveFocus(); enter.restart() } }
            }
            ListView {
                id: list
                Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 3
                model: root.results(search.text)
                onModelChanged: currentIndex = 0
                highlightMoveDuration: 350
                highlight: Rectangle { radius: 18; color: "#40dc143c" }
                delegate: Item {
                    id: row
                    required property var modelData
                    required property int index
                    width: ListView.view.width; height: 52
                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 12
                        Kirigami.Icon { source: row.modelData.icon; implicitWidth: 30; implicitHeight: 30 }
                        ColumnLayout {
                            spacing: 0; Layout.fillWidth: true
                            Text { Layout.fillWidth: true; text: row.modelData.name; textFormat: Text.PlainText; elide: Text.ElideRight; color: "#f5e9eb"; font.pixelSize: 14 }
                            Text { Layout.fillWidth: true; text: row.modelData.note; textFormat: Text.PlainText; elide: Text.ElideRight; color: "#b39aa0"; font.pixelSize: 11 }
                        }
                    }
                    MouseArea { anchors.fill: parent; hoverEnabled: true; onPositionChanged: list.currentIndex = row.index; onClicked: root.open(row.modelData) }
                }
                Text { anchors.centerIn: parent; visible: list.count === 0; text: "Nothing found"; color: "#b39aa0" }
            }
            Rectangle {
                Layout.fillWidth: true; implicitHeight: 46; radius: 23; color: "#b3200e14"; border.color: "#66dc143c"
                Kirigami.Icon { x: 16; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18; source: "search-symbolic"; isMask: true; color: "#ff4060" }
                TextInput {
                    id: search
                    text: root.searchText
                    onTextEdited: root.searchText = text
                    anchors.fill: parent; anchors.leftMargin: 46; anchors.rightMargin: 16; verticalAlignment: TextInput.AlignVCenter
                    color: "#f5e9eb"; font.pixelSize: 15; focus: true; clip: true
                    Text { anchors.fill: parent; verticalAlignment: Text.AlignVCenter; visible: !search.text; text: "Type to search, or / for commands"; color: "#8a6e75"; font.pixelSize: 14 }
                    Keys.onUpPressed: list.decrementCurrentIndex()
                    Keys.onDownPressed: list.incrementCurrentIndex()
                    Keys.onEscapePressed: root.expanded = false
                    onAccepted: root.open(list.model[list.currentIndex])
                }
            }
        }
    }
}
