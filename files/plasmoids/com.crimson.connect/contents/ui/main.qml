import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.battery

PlasmoidItem {
    id: root
    Plasmoid.icon: "network-wireless"
    toolTipMainText: ""
    toolTipSubText: ""
    // Caelestia-style status icons: pointing at one opens its popup, moving away closes it.
    property int page: 0
    property real volume: 0
    property bool muted: false
    property string profile: ""
    property bool overIcons: false
    property bool overPopup: false
    hideOnWindowDeactivate: true
    BatteryControlModel { id: battery }
    readonly property string getVolume: "wpctl get-volume @DEFAULT_AUDIO_SINK@"
    readonly property string getProfile: "powerprofilesctl get"
    function shortcut(component, name) {
        sh.run("gdbus call --session --dest org.kde.kglobalaccel --object-path /component/" + component + " --method org.kde.kglobalaccel.Component.invokeShortcut " + q(name))
    }
    function show(n) { page = n; closer.stop(); opener.restart() }
    function hoverChanged() { if (overIcons || overPopup) closer.stop(); else { opener.stop(); if (expanded) closer.restart() } }
    onOverIconsChanged: hoverChanged()
    onOverPopupChanged: hoverChanged()
    Timer { id: opener; interval: 150; onTriggered: { root.expanded = true; root.refresh() } }
    Timer { id: closer; interval: 500; onTriggered: root.expanded = false }
    property var nets: []
    property var sinks: []
    property string sink: ""
    property string wanted: ""
    readonly property string getSinks: "pactl get-default-sink; LC_ALL=C pactl list sinks | grep -E '^[[:space:]]+(Name|Description):'"
    property var devs: []
    property bool wifiOn: false
    property bool btOn: false
    property string message: ""
    // Network and device names come from outside: always quote them for the shell.
    function q(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'" }
    readonly property string scanWifi: "nmcli radio wifi; nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID device wifi list"
    readonly property string scanBt: "timeout 4 bluetoothctl show | grep Powered; timeout 4 bluetoothctl devices Connected | sed 's/^/C /'; timeout 4 bluetoothctl devices"
    function refresh() { sh.run(scanWifi); sh.run(scanBt); sh.run(getVolume); sh.run(getProfile); sh.run(getSinks) }
    P5.DataSource {
        id: sh
        engine: "executable"
        function run(c) { connectSource(c) }
        onNewData: (cmd, d) => {
            disconnectSource(cmd)
            const lines = d.stdout.split("\n")
            if (cmd === root.scanWifi) {
                root.wifiOn = lines[0] === "enabled"
                const seen = {}
                root.nets = lines.slice(1).map(l => {
                    const m = l.match(/^([^:]*):(\d*):([^:]*):(.*)$/)
                    return m ? { active: m[1] === "*", signal: m[2], secure: m[3] !== "", ssid: m[4].replace(/\\(.)/g, "$1") } : null
                }).filter(n => n && n.ssid && !seen[n.ssid] && (seen[n.ssid] = true))
            } else if (cmd === root.scanBt) {
                root.btOn = d.stdout.indexOf("Powered: yes") >= 0
                const on = {}
                lines.forEach(l => { const m = l.match(/^C Device (\S+)/); if (m) on[m[1]] = true })
                root.devs = lines.map(l => { const m = l.match(/^Device (\S+) (.*)$/); return m ? { mac: m[1], name: m[2], on: !!on[m[1]] } : null }).filter(x => x)
            } else if (cmd === root.getVolume) {
                const m = d.stdout.match(/Volume: ([0-9.]+)/)
                root.volume = m ? Number(m[1]) : 0
                root.muted = d.stdout.indexOf("MUTED") >= 0
            } else if (cmd === root.getSinks) {
                root.sink = lines[0].trim()
                const list = []
                lines.slice(1).forEach(l => {
                    const m = l.trim().match(/^(Name|Description): (.*)$/)
                    if (!m) return
                    if (m[1] === "Name") list.push({ id: m[2], name: m[2] })
                    else if (list.length) list[list.length - 1].name = m[2]
                })
                root.sinks = list
            } else if (cmd === root.getProfile) {
                root.profile = d.stdout.trim()
            } else if (cmd.indexOf("gdbus ") === 0) {
                root.refresh()
            } else {
                root.message = d["exit code"] === 0 ? "" : (d.stderr || d.stdout).trim()
                root.refresh()
            }
        }
    }
    Component.onCompleted: refresh()
    onExpandedChanged: function(open) { if (open) refresh() }
    Timer { interval: 8000; repeat: true; running: root.expanded; onTriggered: root.refresh() }
    preferredRepresentation: compactRepresentation
    compactRepresentation: Item {
        readonly property int full: icons.implicitWidth + 12
        Layout.minimumWidth: full; Layout.preferredWidth: full; Layout.maximumWidth: full
        HoverHandler { onHoveredChanged: root.overIcons = hovered }
        Row {
            id: icons
            anchors.centerIn: parent
            Repeater {
                model: [
                    { n: 0, icon: root.wifiOn ? "network-wireless-symbolic" : "network-wireless-offline-symbolic" },
                    { n: 1, icon: root.btOn ? "network-bluetooth-symbolic" : "network-bluetooth-inactive-symbolic" },
                    { n: 2, icon: root.muted ? "audio-volume-muted-symbolic" : "audio-volume-high-symbolic" },
                    { n: 3, icon: battery.hasInternalBatteries ? "battery-full-symbolic" : "video-display-brightness-symbolic" },
                    { n: 4, icon: "system-shutdown-symbolic" }
                ]
                Item {
                    id: entry
                    required property var modelData
                    width: 32; height: 32
                    Rectangle { anchors.fill: parent; radius: 16; color: "#33dc143c"; visible: area.containsMouse }
                    Kirigami.Icon { anchors.centerIn: parent; width: 18; height: 18; source: entry.modelData.icon; isMask: true; color: entry.modelData.n === 4 ? "#ff4060" : "#eee4e6" }
                    MouseArea {
                        id: area
                        anchors.fill: parent; hoverEnabled: true
                        onEntered: if (entry.modelData.n < 4) root.show(entry.modelData.n); else { opener.stop(); root.expanded = false }
                        onClicked: {
                            if (entry.modelData.n === 4) sh.run("gdbus call --session --dest org.kde.LogoutPrompt --object-path /LogoutPrompt --method org.kde.LogoutPrompt.promptAll")
                            else { root.page = entry.modelData.n; root.expanded = !root.expanded }
                        }
                        onWheel: e => {
                            const up = e.angleDelta.y > 0
                            if (entry.modelData.n === 2) root.shortcut("kmix", up ? "increase_volume" : "decrease_volume")
                            else if (entry.modelData.n === 3) root.shortcut("org_kde_powerdevil", up ? "Increase Screen Brightness" : "Decrease Screen Brightness")
                        }
                    }
                }
            }
        }
    }
    component Pill: Rectangle {
        id: pill
        property string text
        property bool on: false
        signal clicked()
        Layout.fillWidth: true; implicitHeight: 38; implicitWidth: 80; radius: 19
        color: on ? "#dc143c" : hit.containsMouse ? "#4a1c28" : "#2a141a"
        Behavior on color { ColorAnimation { duration: 350 } }
        scale: hit.pressed ? 0.95 : 1
        Behavior on scale { NumberAnimation { duration: 350; easing.type: Easing.OutBack } }
        Text { anchors.centerIn: parent; text: pill.text; color: "#f5e9eb"; font.pixelSize: 13 }
        MouseArea { id: hit; anchors.fill: parent; hoverEnabled: true; onClicked: pill.clicked() }
    }
    component Line: Rectangle {
        id: entry
        property string icon
        property string text
        property string note
        property bool live: false
        signal clicked()
        implicitHeight: 40; radius: 16
        color: live ? "#3ddc143c" : mouse.containsMouse ? "#26ffffff" : "transparent"
        Behavior on color { ColorAnimation { duration: 350 } }
        RowLayout {
            anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 10
            Kirigami.Icon { source: entry.icon; isMask: true; color: entry.live ? "#ff4060" : "#b39aa0"; implicitWidth: 18; implicitHeight: 18 }
            Text { Layout.fillWidth: true; text: entry.text; textFormat: Text.PlainText; elide: Text.ElideRight; color: entry.live ? "#ff8095" : "#f5e9eb"; font.pixelSize: 13 }
            Text { text: entry.note; color: "#b39aa0"; font.pixelSize: 11 }
        }
        MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; onClicked: entry.clicked() }
    }
    fullRepresentation: Item {
        readonly property int wantedHeight: root.page < 2 ? 440 : root.page === 2 ? 190 + Math.min(4, root.sinks.length) * 42 : 210
        Layout.preferredWidth: 340; Layout.preferredHeight: wantedHeight
        Layout.minimumWidth: 340; Layout.maximumWidth: 340
        Layout.minimumHeight: wantedHeight; Layout.maximumHeight: wantedHeight
        HoverHandler { onHoveredChanged: root.overPopup = hovered }
        ColumnLayout {
            id: body
            width: parent.width; height: parent.height; spacing: 8
            // slides up and fades in each time it opens or changes page
            transform: Translate { id: shift }
            ParallelAnimation {
                id: enter
                NumberAnimation { target: shift; property: "y"; from: 28; to: 0; duration: 500; easing.type: Easing.OutBack }
                NumberAnimation { target: body; property: "opacity"; from: 0; to: 1; duration: 400 }
            }
            Connections { target: root; function onPageChanged() { enter.restart() } function onExpandedChanged() { if (root.expanded) enter.restart() } }
            Component.onCompleted: enter.start()
            Text { Layout.leftMargin: 6; text: ["Wi-Fi", "Bluetooth", "Volume", battery.hasInternalBatteries ? "Battery" : "Brightness"][root.page] || ""; font.pixelSize: 18; font.weight: Font.DemiBold; color: "#ff4060" }

            // Wi-Fi and Bluetooth
            Pill {
                visible: root.page < 2
                readonly property bool state: root.page === 0 ? root.wifiOn : root.btOn
                on: state
                text: (root.page === 0 ? "Wi-Fi " : "Bluetooth ") + (state ? "on" : "off")
                onClicked: sh.run(root.page === 0 ? "nmcli radio wifi " + (state ? "off" : "on") : "bluetoothctl power " + (state ? "off" : "on"))
            }
            Text { visible: text !== ""; text: root.message; textFormat: Text.PlainText; color: "#ff5555"; Layout.fillWidth: true; wrapMode: Text.Wrap; maximumLineCount: 3 }
            ListView {
                visible: root.page < 2
                Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 3
                model: root.page === 0 ? root.nets : root.devs
                delegate: Line {
                    required property var modelData
                    readonly property bool wifi: root.page === 0
                    width: ListView.view.width
                    live: wifi ? !!modelData.active : !!modelData.on
                    icon: wifi ? "network-wireless-symbolic" : "network-bluetooth-symbolic"
                    text: (wifi ? modelData.ssid : modelData.name) || ""
                    note: wifi ? (modelData.secure ? "locked  " : "") + modelData.signal + "%" : (live ? "connected" : "")
                    onClicked: {
                        root.message = ""; root.wanted = ""
                        if (!wifi) sh.run("timeout 20 bluetoothctl " + (live ? "disconnect " : "connect ") + root.q(modelData.mac))
                        else if (!live) {
                            if (modelData.secure) root.wanted = modelData.ssid
                            else sh.run("nmcli --wait 60 device wifi connect " + root.q(modelData.ssid))
                        }
                    }
                }
            }
            // password for a locked network; saved networks connect with the box left empty
            TextField {
                id: secret
                visible: root.page === 0 && root.wanted !== ""
                Layout.fillWidth: true; echoMode: TextInput.Password
                placeholderText: "Password for " + root.wanted + ", then Enter"
                onVisibleChanged: { text = ""; if (visible) forceActiveFocus() }
                onAccepted: {
                    sh.run("nmcli --wait 60 device wifi connect " + root.q(root.wanted) + (text ? " password " + root.q(text) : ""))
                    root.wanted = ""
                }
            }

            // volume and output device
            RowLayout {
                visible: root.page === 2; Layout.fillWidth: true
                Slider {
                    Layout.fillWidth: true; from: 0; to: 1; value: root.volume
                    onMoved: { root.volume = value; sh.run("wpctl set-volume @DEFAULT_AUDIO_SINK@ " + value.toFixed(2)) }
                }
                Text { text: Math.round(root.volume * 100) + "%"; color: "#f5e9eb" }
            }
            Pill { visible: root.page === 2; on: root.muted; text: root.muted ? "Muted" : "Mute"; onClicked: { root.muted = !root.muted; sh.run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle") } }
            ListView {
                visible: root.page === 2
                Layout.fillWidth: true; Layout.fillHeight: true; clip: true; spacing: 2
                model: root.sinks
                delegate: Line {
                    required property var modelData
                    width: ListView.view.width
                    icon: "audio-speakers-symbolic"; text: modelData.name; live: modelData.id === root.sink
                    onClicked: { root.sink = modelData.id; sh.run("pactl set-default-sink " + root.q(modelData.id)) }
                }
            }

            // battery, brightness and power profile
            Text { visible: root.page === 3 && battery.hasInternalBatteries; Layout.leftMargin: 6; color: "#f5e9eb"; font.pixelSize: 26; text: battery.percent + "%  " + (battery.pluggedIn ? "plugged in" : "on battery") }
            RowLayout {
                visible: root.page === 3; Layout.fillWidth: true; spacing: 6
                Pill { text: "Dimmer"; onClicked: root.shortcut("org_kde_powerdevil", "Decrease Screen Brightness") }
                Pill { text: "Brighter"; onClicked: root.shortcut("org_kde_powerdevil", "Increase Screen Brightness") }
            }
            RowLayout {
                visible: root.page === 3 && root.profile !== ""; Layout.fillWidth: true; spacing: 6
                Repeater {
                    model: [["power-saver", "Saver"], ["balanced", "Balanced"], ["performance", "Fast"]]
                    Pill {
                        required property var modelData
                        text: modelData[1]; on: root.profile === modelData[0]
                        onClicked: { root.profile = modelData[0]; sh.run("powerprofilesctl set " + modelData[0]) }
                    }
                }
            }
            Item { visible: root.page === 3; Layout.fillHeight: true }
            Pill { visible: root.page < 2; text: "Open settings"; onClicked: sh.run("setsid -f kcmshell6 " + (root.page === 0 ? "kcm_networkmanagement" : "kcm_bluetooth") + " >/dev/null 2>&1") }
        }
    }
}
