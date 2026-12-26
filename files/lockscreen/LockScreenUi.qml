// Lock screen following the layout of Caelestia Shell's modules/lock (GPL-3.0), rebuilt for kscreenlocker.
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris
import org.kde.plasma.private.battery
import org.kde.plasma.private.keyboardindicator as KeyboardIndicator
import org.kde.ksysguard.sensors as Sensors
import "Location.js" as Loc

Item {
    id: ui
    readonly property color surface: "#0a0709"
    readonly property color box: "#d91a0d12"
    readonly property color boxHigh: "#33151d"
    readonly property color primary: "#ff4060"
    readonly property color secondary: "#e3a6b1"
    readonly property color tertiary: "#dc143c"
    readonly property color fg: "#eee4e6"
    readonly property color dim: "#9a8288"
    readonly property real panelH: height * 0.7
    readonly property real panelW: Math.min(panelH * 16 / 9, width * 0.96)
    readonly property real s: panelH / 756
    property string message: ""
    property bool unlocking: false
    property string pending: ""

    function submit() {
        if (unlocking || input.text === "") return
        pending = input.text
        message = ""
        authenticator.respond(pending)
    }
    Component.onCompleted: { authenticator.startAuthenticating(); input.forceActiveFocus() }
    Connections {
        target: authenticator
        function onSucceeded() { ui.unlocking = true; unlockAnim.start() }
        function onFailed(kind) {
            if (kind !== 0) return
            ui.message = "Incorrect password. Please try again."
            input.text = ""; ui.pending = ""; shake.start(); retry.restart()
        }
        function onErrorMessageChanged() { if (authenticator.errorMessage) ui.message = authenticator.errorMessage }
        function onInfoMessageChanged() { if (authenticator.infoMessage) ui.message = authenticator.infoMessage }
    }
    Connections { target: root; function onClearPassword() { input.text = "" } }
    Timer { id: retry; interval: 3000; onTriggered: authenticator.startAuthenticating() }
    KeyboardIndicator.KeyState { id: caps; key: Qt.Key_CapsLock }

    component Txt: Text { color: ui.fg; textFormat: Text.PlainText; elide: Text.ElideRight; font.pixelSize: 14 * ui.s }
    component Mono: Txt { font.family: "monospace"; font.pixelSize: 15 * ui.s }
    component Box: Rectangle { color: ui.box; radius: 20 * ui.s; Layout.fillWidth: true }
    component Round: Rectangle {
        property string icon
        property bool on: false
        signal clicked()
        implicitWidth: 40 * ui.s; implicitHeight: 40 * ui.s; radius: height / 2
        color: on ? ui.primary : ui.boxHigh
        Kirigami.Icon { anchors.centerIn: parent; width: 20 * ui.s; height: width; source: parent.icon; isMask: true; color: parent.on ? ui.surface : ui.fg }
        MouseArea { anchors.fill: parent; onClicked: parent.clicked() }
    }

    // Blurred wallpaper behind the panel
    MultiEffect {
        id: backdrop
        anchors.fill: parent; source: wallpaper; blurEnabled: true; blur: 1; blurMax: 64; opacity: 0
    }
    MouseArea { anchors.fill: parent; onPressed: input.forceActiveFocus() }

    Item {
        id: panel
        anchors.centerIn: parent
        property real size: 160 * ui.s
        width: size; height: size; scale: 0; rotation: 180
        Rectangle {
            id: bg
            anchors.fill: parent; radius: 40 * ui.s; color: ui.surface; opacity: 0.88
            border.width: 1; border.color: "#55dc143c"
        }
        Kirigami.Icon { id: lockIcon; anchors.centerIn: parent; width: 90 * ui.s; height: width; source: "object-locked-symbolic"; isMask: true; color: ui.primary; rotation: 180 }

        RowLayout {
            id: content
            anchors.centerIn: parent
            width: ui.panelW - 40 * ui.s; height: ui.panelH - 40 * ui.s
            spacing: 32 * ui.s; opacity: 0; scale: 0

            // ---------- left: weather, fetch, media ----------
            ColumnLayout {
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 1; spacing: 12 * ui.s
                Box {
                    id: weather
                    radius: 34 * ui.s; implicitHeight: wcol.implicitHeight + 40 * ui.s
                    property var w: null
                    property string status: "Loading weather…"
                    function sky(c) { return c === 0 ? ["☀","Clear"] : c <= 3 ? ["⛅","Cloudy"] : c <= 48 ? ["🌫","Fog"] : c <= 67 ? ["🌧","Rain"] : c <= 77 ? ["❄","Snow"] : c <= 82 ? ["🌧","Showers"] : c <= 86 ? ["❄","Snow showers"] : ["⛈","Storm"] }
                    function load() {
                        const x = new XMLHttpRequest()
                        x.onreadystatechange = () => {
                            if (x.readyState !== 4) return
                            try { if (x.status !== 200) throw 0; weather.w = JSON.parse(x.responseText); weather.status = "" }
                            catch (e) { weather.status = "Weather unavailable" }
                        }
                        x.open("GET", "https://api.open-meteo.com/v1/forecast?latitude=" + Loc.latitude + "&longitude=" + Loc.longitude
                            + "&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code&hourly=temperature_2m,weather_code&forecast_hours=6&timezone=auto")
                        x.send()
                    }
                    Timer { interval: 900000; running: true; repeat: true; triggeredOnStart: true; onTriggered: weather.load() }
                    ColumnLayout {
                        id: wcol
                        anchors.centerIn: parent; width: parent.width - 40 * ui.s; spacing: 6 * ui.s
                        Txt { Layout.alignment: Qt.AlignHCenter; text: Loc.name; color: ui.dim }
                        RowLayout {
                            Layout.alignment: Qt.AlignHCenter; spacing: 16 * ui.s
                            Txt { font.pixelSize: 52 * ui.s; color: ui.secondary; text: weather.w ? weather.sky(weather.w.current.weather_code)[0] : "☁" }
                            Txt { font.pixelSize: 44 * ui.s; font.bold: true; color: ui.primary; text: weather.w ? Math.round(weather.w.current.temperature_2m) + "°C" : "--" }
                        }
                        Txt { Layout.alignment: Qt.AlignHCenter; text: weather.w ? weather.sky(weather.w.current.weather_code)[1] : weather.status }
                        Txt { Layout.alignment: Qt.AlignHCenter; color: ui.dim; visible: !!weather.w; text: weather.w ? "Feels like " + Math.round(weather.w.current.apparent_temperature) + "°  ·  Humidity " + weather.w.current.relative_humidity_2m + "%" : "" }
                        RowLayout {
                            Layout.fillWidth: true; visible: !!weather.w && content.height >= 940
                            Repeater {
                                model: weather.w ? weather.w.hourly.time.length : 0
                                ColumnLayout {
                                    required property int index
                                    Layout.fillWidth: true
                                    Txt { Layout.alignment: Qt.AlignHCenter; color: ui.dim; text: weather.w.hourly.time[index].slice(11, 16) }
                                    Txt { Layout.alignment: Qt.AlignHCenter; text: weather.sky(weather.w.hourly.weather_code[index])[0] }
                                    Txt { Layout.alignment: Qt.AlignHCenter; text: Math.round(weather.w.hourly.temperature_2m[index]) + "°" }
                                }
                            }
                        }
                    }
                }
                Box {
                    radius: 14 * ui.s; implicitHeight: fcol.implicitHeight + 36 * ui.s
                    Sensors.Sensor { id: osName; sensorId: "os/system/name" }
                    Sensors.Sensor { id: upTime; sensorId: "os/system/uptime" }
                    BatteryControlModel { id: battery }
                    function span(sec) { sec = Number(sec) || 0; const h = Math.floor(sec / 3600), m = Math.floor(sec % 3600 / 60); return (h ? h + " hours, " : "") + m + " minutes" }
                    ColumnLayout {
                        id: fcol
                        anchors.centerIn: parent; width: parent.width - 36 * ui.s; spacing: 9 * ui.s
                        RowLayout {
                            Rectangle { implicitWidth: 30 * ui.s; implicitHeight: 26 * ui.s; radius: 9 * ui.s; color: ui.primary; Mono { anchors.centerIn: parent; text: ">"; color: ui.surface } }
                            Mono { text: "caelestiafetch.sh"; Layout.fillWidth: true }
                        }
                        Mono { Layout.fillWidth: true; text: "OS  : " + (osName.value || "Linux") }
                        Mono { Layout.fillWidth: true; text: "WM  : KWin" }
                        Mono { Layout.fillWidth: true; text: "USER: " + kscreenlocker_userName }
                        Mono { Layout.fillWidth: true; text: "UP  : " + parent.parent.span(upTime.value) }
                        Mono { visible: battery.hasInternalBatteries; text: "BATT: " + (battery.pluggedIn ? "(+) " : "") + battery.percent + "%" }
                        RowLayout {
                            Layout.alignment: Qt.AlignHCenter; spacing: 16 * ui.s; visible: content.height > 540
                            Repeater {
                                model: ["#140c0f","#dc143c","#8fbc8f","#e0a458","#9678c8","#c83c6e","#78aab4","#dccdd0"]
                                Rectangle { required property string modelData; implicitWidth: 24 * ui.s; implicitHeight: 24 * ui.s; radius: 9 * ui.s; color: modelData }
                            }
                        }
                    }
                }
                Box {
                    Layout.fillHeight: true; radius: 28 * ui.s; clip: true
                    Mpris.Mpris2Model { id: mpris }
                    readonly property var player: mpris.currentPlayer
                    Image { anchors.fill: parent; source: parent.player ? parent.player.artUrl : ""; fillMode: Image.PreserveAspectCrop; opacity: 0.3 }
                    ColumnLayout {
                        anchors.centerIn: parent; width: parent.width - 40 * ui.s; spacing: 4 * ui.s
                        readonly property var p: parent.player
                        Txt { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; color: ui.primary; font.pixelSize: 18 * ui.s; text: parent.p && parent.p.track ? parent.p.track : "Nothing playing" }
                        Txt { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; color: ui.dim; text: parent.p ? parent.p.artist : "Try playing some music!" }
                        RowLayout {
                            Layout.alignment: Qt.AlignHCenter; Layout.topMargin: 10 * ui.s; spacing: 5 * ui.s
                            Round { icon: "media-skip-backward-symbolic"; onClicked: parent.parent.p?.Previous() }
                            Round { icon: parent.parent.p?.playbackStatus === Mpris.PlaybackStatus.Playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"
                                on: parent.parent.p?.playbackStatus === Mpris.PlaybackStatus.Playing; implicitWidth: 70 * ui.s; onClicked: parent.parent.p?.PlayPause() }
                            Round { icon: "media-skip-forward-symbolic"; onClicked: parent.parent.p?.Next() }
                        }
                    }
                }
            }

            // ---------- centre: clock, date, avatar, password ----------
            ColumnLayout {
                id: centre
                Layout.preferredWidth: 450 * ui.s; Layout.maximumWidth: 450 * ui.s; Layout.fillHeight: true; spacing: 16 * ui.s
                property date now: new Date()
                Timer { interval: 1000; running: true; repeat: true; onTriggered: centre.now = new Date() }
                Item {
                    Layout.alignment: Qt.AlignHCenter; Layout.topMargin: 12 * ui.s
                    implicitWidth: clock.width * 0.62; implicitHeight: 160 * ui.s
                    Row {
                        id: clock
                        anchors.centerIn: parent; spacing: 20 * ui.s
                        transform: Scale { origin.x: clock.width / 2; xScale: 0.62 }
                        Txt { text: Qt.formatTime(centre.now, "HH"); color: ui.primary; font.pixelSize: 190 * ui.s; font.weight: Font.Black; elide: Text.ElideNone }
                        Txt { text: Qt.formatTime(centre.now, "mm"); color: ui.secondary; font.pixelSize: 190 * ui.s; font.weight: Font.Black; elide: Text.ElideNone }
                    }
                }
                Txt { Layout.alignment: Qt.AlignHCenter; text: Qt.formatDate(centre.now, "dddd • d MMM").toUpperCase(); font.pixelSize: 21 * ui.s; font.weight: Font.DemiBold }
                Item {
                    Layout.alignment: Qt.AlignHCenter; Layout.topMargin: 18 * ui.s; Layout.bottomMargin: 14 * ui.s
                    implicitWidth: 290 * ui.s; implicitHeight: 240 * ui.s
                    Blob { id: avatarShape; anchors.centerIn: parent; width: 290 * ui.s; height: width; kind: "clamshell"; color: ui.boxHigh; layer.enabled: true }
                    Kirigami.Icon { anchors.centerIn: parent; width: 110 * ui.s; height: width; source: "user-symbolic"; isMask: true; color: ui.dim; visible: face.status !== Image.Ready }
                    Image { id: face; anchors.fill: avatarShape; visible: false; layer.enabled: true; fillMode: Image.PreserveAspectCrop
                        source: kscreenlocker_userImage ? "file://" + kscreenlocker_userImage.split("/").map(encodeURIComponent).join("/") : "" }
                    MultiEffect { anchors.fill: avatarShape; source: face; maskEnabled: true; maskSource: avatarShape; visible: face.status === Image.Ready }
                }
                Rectangle {
                    id: pill
                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: input.text ? 360 * ui.s : 290 * ui.s; implicitHeight: 52 * ui.s; radius: height / 2; color: ui.box
                    border.width: 1; border.color: "#66dc143c"
                    Behavior on implicitWidth { NumberAnimation { duration: 450; easing.type: Easing.OutBack } }
                    property real nudge: 0
                    transform: Translate { x: pill.nudge }
                    SequentialAnimation {
                        id: shake
                        NumberAnimation { target: pill; property: "nudge"; to: -18; duration: 60 }
                        NumberAnimation { target: pill; property: "nudge"; to: 18; duration: 90 }
                        NumberAnimation { target: pill; property: "nudge"; to: 0; duration: 60 }
                    }
                    TextInput {
                        id: input
                        opacity: 0; width: 1; height: 1; focus: true; echoMode: TextInput.Password
                        inputMethodHints: Qt.ImhSensitiveData | Qt.ImhHiddenText | Qt.ImhNoPredictiveText
                        onAccepted: ui.submit()
                        Keys.onEscapePressed: text = ""
                        onActiveFocusChanged: if (!activeFocus) forceActiveFocus()
                    }
                    Kirigami.Icon { x: 16 * ui.s; anchors.verticalCenter: parent.verticalCenter; width: 20 * ui.s; height: width; source: "object-locked-symbolic"; isMask: true; color: ui.dim }
                    Txt { anchors.centerIn: parent; visible: !input.text; color: ui.dim; font.pixelSize: 16 * ui.s; text: "Enter your password" }
                    Item {
                        anchors.fill: parent; anchors.leftMargin: 48 * ui.s; anchors.rightMargin: 52 * ui.s; clip: true
                        Row {
                            x: Math.min((parent.width - width) / 2, parent.width - width); anchors.verticalCenter: parent.verticalCenter; spacing: 4 * ui.s
                            Repeater {
                                model: input.text.length
                                Blob {
                                    required property int index
                                    width: 16 * ui.s; height: width; color: ui.fg
                                    kind: ["slanted","triangle","diamond","pentagon","gem","sunny","cookie","clamshell","square","arrow"][index % 10]
                                    scale: 0
                                    Component.onCompleted: { scale = 1; settle.start() }
                                    Behavior on scale { NumberAnimation { duration: 420; easing.type: Easing.OutBack } }
                                    Timer { id: settle; interval: 180; onTriggered: { parent.kind = "circle"; parent.scale = 0.66 } }
                                }
                            }
                        }
                    }
                    Blob {
                        anchors.right: parent.right; anchors.rightMargin: 6 * ui.s; anchors.verticalCenter: parent.verticalCenter
                        width: 40 * ui.s; height: width; rotation: 90
                        kind: input.text ? "arrow" : "circle"; color: input.text ? ui.primary : ui.boxHigh
                        MouseArea { anchors.fill: parent; onClicked: ui.submit() }
                    }
                    Txt { anchors.right: parent.right; anchors.rightMargin: 17 * ui.s; anchors.verticalCenter: parent.verticalCenter; visible: !input.text; text: "→"; font.pixelSize: 20 * ui.s }
                }
                Txt {
                    Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap
                    color: ui.message ? "#ff6b6b" : ui.dim; text: ui.message || (caps.locked ? "Caps lock is ON." : "")
                }
                Item { Layout.fillHeight: true }
            }

            // ---------- right: resources, notifications ----------
            ColumnLayout {
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 1; spacing: 12 * ui.s
                Box {
                    id: res
                    radius: 28 * ui.s; implicitHeight: (width - 56 * ui.s) / 3 + 32 * ui.s
                    Sensors.Sensor { id: cpu; sensorId: "cpu/all/usage" }
                    Sensors.Sensor { id: temp; sensorId: "cpu/all/averageTemperature" }
                    Sensors.Sensor { id: ram; sensorId: "memory/physical/usedPercent" }
                    Sensors.Sensor { id: disk; sensorId: "disk/all/usedPercent" }
                    property real phase: 0
                    NumberAnimation on phase { from: 0; to: Math.PI * 2; duration: 2500; loops: Animation.Infinite }
                    RowLayout {
                        anchors.fill: parent; anchors.margins: 16 * ui.s; spacing: 12 * ui.s
                        Repeater {
                            model: [
                                { kind: "pentagon", sensor: cpu, icon: "applications-system-symbolic", colour: "#ff4060", shape: "#4a1622", fill: "#55e3a6b1" },
                                { kind: "slanted", sensor: ram, icon: "media-flash-memory-stick", colour: "#ffb4bf", shape: "#3a0f19", fill: "#66dc143c" },
                                { kind: "gem", sensor: disk, icon: "drive-harddisk-symbolic", colour: "#e3a6b1", shape: "#33151d", fill: "#66a8485a" }]
                            Item {
                                required property var modelData
                                required property int index
                                readonly property real v: Number(modelData.sensor.value) || 0
                                Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 1
                                Blob { anchors.fill: parent; kind: modelData.kind; color: modelData.shape; fillColor: modelData.fill; level: parent.v / 100; phase: res.phase }
                                Column {
                                    anchors.centerIn: parent
                                    Kirigami.Icon { anchors.horizontalCenter: parent.horizontalCenter; width: 20 * ui.s; height: width; source: modelData.icon; isMask: true; color: ui.secondary }
                                    Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Math.round(parent.parent.v) + "%"; color: modelData.colour; font.pixelSize: 24 * ui.s; font.bold: true }
                                }
                                Rectangle {
                                    visible: index === 0 && temp.value > 0; anchors.right: parent.right; y: -6 * ui.s
                                    width: 38 * ui.s; height: width; radius: width / 2; color: temp.value > 90 ? "#7a0018" : ui.boxHigh
                                    Txt { anchors.centerIn: parent; font.pixelSize: 12 * ui.s; text: Math.round(temp.value) + "°" }
                                }
                            }
                        }
                    }
                }
                Box {
                    Layout.fillHeight: true; radius: 14 * ui.s
                    Mono { x: 16 * ui.s; y: 14 * ui.s; text: "Notifications"; color: ui.dim }
                    Column {
                        anchors.centerIn: parent; spacing: 20 * ui.s
                        Kirigami.Icon { anchors.horizontalCenter: parent.horizontalCenter; width: 90 * ui.s; height: width; source: "notifications-symbolic"; isMask: true; color: "#4a2a31" }
                        Mono { text: "Unlock for notifications"; color: "#7a5a62" }
                    }
                }
            }
        }
    }

    // Spin in as a lock icon, then open into the panel (and the reverse to unlock)
    SequentialAnimation {
        running: true
        ParallelAnimation {
            NumberAnimation { target: backdrop; property: "opacity"; to: 1; duration: 700 }
            NumberAnimation { target: panel; property: "scale"; to: 1; duration: 550; easing.type: Easing.OutBack }
            NumberAnimation { target: panel; property: "rotation"; to: 360; duration: 550 }
        }
        ParallelAnimation {
            NumberAnimation { target: lockIcon; property: "rotation"; to: 360; duration: 600 }
            NumberAnimation { target: lockIcon; property: "opacity"; to: 0; duration: 400 }
            NumberAnimation { target: content; properties: "opacity,scale"; to: 1; duration: 600; easing.type: Easing.OutCubic }
            NumberAnimation { target: panel; property: "width"; to: ui.panelW; duration: 650; easing.type: Easing.OutBack; easing.overshoot: 0.8 }
            NumberAnimation { target: panel; property: "height"; to: ui.panelH; duration: 650; easing.type: Easing.OutBack; easing.overshoot: 0.8 }
        }
    }
    SequentialAnimation {
        id: unlockAnim
        ParallelAnimation {
            NumberAnimation { target: panel; properties: "width,height"; to: panel.size; duration: 500; easing.type: Easing.InOutCubic }
            NumberAnimation { target: content; properties: "opacity,scale"; to: 0; duration: 420 }
            NumberAnimation { target: lockIcon; property: "opacity"; to: 1; duration: 500 }
            NumberAnimation { target: backdrop; property: "opacity"; to: 0; duration: 600 }
        }
        NumberAnimation { target: panel; property: "opacity"; to: 0; duration: 350 }
        ScriptAction { script: Qt.quit() }
    }
}
