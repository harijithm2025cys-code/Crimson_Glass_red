// Performance tab, laid out like Caelestia's: CPU and GPU, then Memory, Storage and Network, with a battery column.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.private.battery

RowLayout {
    id: p
    required property var d
    property bool fahrenheit: false
    property bool hasBattery: battery.hasInternalBatteries
    property int batteryPercent: battery.percent
    property bool pluggedIn: battery.pluggedIn
    spacing: 12
    BatteryControlModel { id: battery }

    function num(v) { const n = Number(v); return isNaN(n) ? 0 : n }
    function bytes(v) {
        const u = ["B", "KiB", "MiB", "GiB", "TiB"]
        let n = num(v), i = 0
        while (n >= 1024 && i < 4) { n /= 1024; i++ }
        return (i === 0 || n >= 100 ? Math.round(n) : n.toFixed(1)) + " " + u[i]
    }
    function usage(used, total) {
        if (!(num(total) > 0)) return "–"
        const g = num(total) >= 1099511627776 ? 1099511627776 : 1073741824
        const f = n => n >= 100 ? Math.round(n) : n.toFixed(1).replace(/\.0$/, "")
        return f(num(used) / g) + " / " + f(num(total) / g) + (g > 1073741824 ? " TiB" : " GiB")
    }

    component Card: Box { color: "#801c0e13"; radius: 26 }
    component Head: RowLayout {
        property alias icon: headIcon.source
        property alias title: headText.text
        property color accent: "#ff4060"
        spacing: 9
        Ico { id: headIcon; color: parent.accent; width: 20; height: 20 }
        Txt { id: headText; Layout.fillWidth: true; font.pixelSize: 16; font.weight: Font.Medium }
    }

    component Hero: Card {
        id: hero
        property string icon; property string title; property color accent
        property real use: 0
        property real temperature: 0
        Layout.fillWidth: true; Layout.preferredWidth: 400; implicitHeight: 140
        // the card fills from the left as usage rises
        Item {
            width: parent.width * Math.min(1, hero.use / 100); height: parent.height; clip: true
            Behavior on width { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
            Rectangle { width: hero.width; height: hero.height; radius: hero.radius; color: hero.accent; opacity: 0.16 }
        }
        Head { x: 18; y: 16; width: parent.width - 36; icon: hero.icon; title: hero.title; accent: hero.accent }
        Column {
            x: 18; anchors.bottom: parent.bottom; anchors.bottomMargin: 18; spacing: 8
            Row {
                spacing: 6
                Txt { id: deg; font.pixelSize: 17; font.weight: Font.DemiBold
                    text: hero.temperature > 0 ? Math.round(p.fahrenheit ? hero.temperature * 9 / 5 + 32 : hero.temperature) + (p.fahrenheit ? "°F" : "°C") : "--" }
                Txt { anchors.baseline: deg.baseline; text: "Temp"; color: "#b39aa0"; font.pixelSize: 12 }
            }
            Rectangle { width: hero.width * 0.46; height: 7; radius: 4; color: "#3a1a22"
                Rectangle { width: parent.width * Math.min(1, hero.temperature / 100); height: 7; radius: 4; color: hero.accent } }
        }
        Column {
            anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.rightMargin: 28; anchors.bottomMargin: 14
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: "Usage"; color: "#b39aa0"; font.pixelSize: 13 }
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Math.round(hero.use) + "%"; color: hero.accent; font.pixelSize: 34; font.weight: Font.DemiBold }
        }
    }

    component Dial: Arc {
        id: dial
        property real percent: 0
        width: 120; height: 120; start: -225; sweep: 270; stroke: 9; value: percent / 100
        Behavior on value { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
        Txt { anchors.centerIn: parent; text: Math.round(dial.percent) + "%"; color: dial.colour; font.pixelSize: 28; font.weight: Font.DemiBold }
    }

    ColumnLayout {
        Layout.fillWidth: true; Layout.fillHeight: true; spacing: 12
        RowLayout {
            spacing: 12
            Hero {
                icon: "applications-system-symbolic"; accent: "#ff4060"
                title: "CPU" + ((p.d.cpuModel || p.d.cpuName.value) ? " - " + (p.d.cpuModel || p.d.cpuName.value) : "")
                use: p.num(p.d.cpu.value); temperature: p.num(p.d.cpuTemp.value)
            }
            Hero {
                visible: p.d.gpu.value !== undefined || p.d.gpuModel !== ""
                icon: "computer-symbolic"; accent: "#e3a6b1"
                title: "GPU" + (p.d.gpuModel ? " - " + p.d.gpuModel : "")
                use: p.num(p.d.gpu.value); temperature: p.num(p.d.gpuTemp.value) || p.num(p.d.gpuTemp0.value)
            }
        }
        RowLayout {
            spacing: 12
            Card {
                Layout.fillWidth: true; Layout.preferredWidth: 242; Layout.fillHeight: true; implicitHeight: 220
                Head { x: 16; y: 14; width: parent.width - 32; icon: "media-flash-symbolic"; title: "Memory"; accent: "#dc143c" }
                Dial { anchors.horizontalCenter: parent.horizontalCenter; y: 58; colour: "#ff4060"; percent: p.num(p.d.ram.value) }
                Txt { anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: 14
                    text: p.usage(p.d.ramUsed.value, p.d.ramTotal.value) }
            }
            Card {
                id: storage
                Layout.fillWidth: true; Layout.preferredWidth: 244; Layout.fillHeight: true; implicitHeight: 220
                readonly property var drive: p.d.drive
                Head { x: 16; y: 14; width: parent.width - 54; icon: "drive-harddisk-symbolic"; accent: "#e3a6b1"
                    title: "Storage" + (storage.drive ? " - " + storage.drive.name : "") }
                Column {
                    anchors.right: parent.right; anchors.rightMargin: 14; y: 12; visible: p.d.disks.length > 1
                    Txt { text: "▲"; font.pixelSize: 9; color: "#b39aa0" }
                    Txt { text: "▼"; font.pixelSize: 9; color: "#b39aa0" }
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: p.d.diskIndex += 1
                    onWheel: e => { const n = p.d.disks.length; if (n) p.d.diskIndex = (p.d.diskIndex + (e.angleDelta.y < 0 ? 1 : n - 1)) % n }
                }
                Dial { anchors.horizontalCenter: parent.horizontalCenter; y: 58; colour: "#e3a6b1"
                    percent: storage.drive ? storage.drive.used / storage.drive.size * 100 : 0 }
                Txt { anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: 14
                    text: storage.drive ? p.usage(storage.drive.used, storage.drive.size) : "No disk found" }
            }
            Card {
                Layout.fillWidth: true; Layout.preferredWidth: 302; Layout.fillHeight: true; implicitHeight: 220
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 16; anchors.topMargin: 14; anchors.bottomMargin: 12; spacing: 4
                    Head { icon: "network-connect-symbolic"; title: "Network" }
                    Canvas {
                        Layout.fillWidth: true; Layout.fillHeight: true
                        property var a: p.d.ups
                        property var b: p.d.downs
                        onBChanged: requestPaint()
                        onPaint: {
                            const c = getContext("2d"); c.reset()
                            const max = Math.max(1024, ...a, ...b)
                            const line = (v, stroke, fill) => {
                                if (v.length < 2) return
                                const x = i => width - (v.length - 1 - i) * width / 39, y = i => height - 2 - v[i] / max * (height - 6)
                                c.beginPath(); c.moveTo(x(0), y(0)); for (let i = 1; i < v.length; i++) c.lineTo(x(i), y(i))
                                c.strokeStyle = stroke; c.lineWidth = 2; c.stroke()
                                c.lineTo(width, height); c.lineTo(x(0), height); c.fillStyle = fill; c.fill()
                            }
                            line(a, "#e3a6b1", "#22e3a6b1"); line(b, "#dc143c", "#33dc143c")
                        }
                    }
                    Repeater {
                        model: [["download-symbolic", "Download", "#ff4060"], ["go-up-symbolic", "Upload", "#e3a6b1"], ["view-history-symbolic", "Total", "#b39aa0"]]
                        RowLayout {
                            id: line
                            required property var modelData
                            required property int index
                            spacing: 8
                            Ico { source: line.modelData[0]; color: line.modelData[2]; width: 15; height: 15 }
                            Txt { text: line.modelData[1]; color: "#b39aa0"; font.pixelSize: 12 }
                            Item { Layout.fillWidth: true }
                            Txt {
                                color: line.modelData[2]; font.weight: Font.Medium; font.pixelSize: line.index === 2 ? 12 : 13
                                text: line.index === 0 ? p.bytes(p.d.down.value) + "/s" : line.index === 1 ? p.bytes(p.d.up.value) + "/s"
                                    : "↓" + p.bytes(p.d.downAll.value) + " ↑" + p.bytes(p.d.upAll.value)
                            }
                        }
                    }
                }
            }
        }
    }
    // battery column, laptops only
    Card {
        id: tank
        visible: p.hasBattery; Layout.preferredWidth: 116; Layout.fillHeight: true; color: "#802a1219"
        Item {
            anchors.bottom: parent.bottom; width: parent.width; height: parent.height * p.batteryPercent / 100; clip: true
            Behavior on height { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
            Rectangle { anchors.bottom: parent.bottom; width: tank.width; height: tank.height; radius: tank.radius; color: "#66dc143c" }
        }
        Column { x: 14; y: 16; spacing: 6; Ico { source: "battery-full-symbolic"; color: "#ff8095"; width: 24; height: 24 } Txt { text: "Battery"; font.pixelSize: 15 } }
        Column { x: 14; anchors.bottom: parent.bottom; anchors.bottomMargin: 16
            Txt { text: p.batteryPercent + "%"; font.pixelSize: 32; font.weight: Font.DemiBold }
            Txt { text: p.pluggedIn ? "Charging" : "On battery"; font.pixelSize: 12 } }
    }
}
