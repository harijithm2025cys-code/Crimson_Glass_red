// Weather (Open-Meteo), media (MPRIS) and hardware sensors shared by all tabs.
import QtQuick
import org.kde.plasma.private.mpris as Mpris
import org.kde.plasma.plasma5support as P5
import org.kde.ksysguard.sensors as Sensors
import "Location.js" as Loc
Item {
    id: d
    readonly property string city: Loc.name
    property var w: null
    property string status: "Loading…"
    function icon(c) { return c === 0 ? "weather-clear-symbolic" : c <= 2 ? "weather-few-clouds-symbolic" : c === 3 ? "weather-overcast-symbolic" : c <= 48 ? "weather-fog-symbolic" : c <= 67 ? "weather-showers-symbolic" : c <= 77 ? "weather-snow-symbolic" : c <= 82 ? "weather-showers-scattered-symbolic" : c <= 86 ? "weather-snow-symbolic" : "weather-storm-symbolic" }
    function sky(c) { return c === 0 ? "Clear" : c <= 2 ? "Partly cloudy" : c === 3 ? "Overcast" : c <= 48 ? "Fog" : c <= 67 ? "Rain" : c <= 77 ? "Snow" : c <= 82 ? "Showers" : c <= 86 ? "Snow showers" : "Thunderstorm" }
    function load() {
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== 4) return
            try { if (x.status !== 200) throw 0; d.w = JSON.parse(x.responseText); d.status = "" }
            catch (e) { d.status = "Weather unavailable" }
        }
        x.open("GET", "https://api.open-meteo.com/v1/forecast?latitude=" + Loc.latitude + "&longitude=" + Loc.longitude
            + "&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset&timezone=auto")
        x.send()
    }
    Timer { interval: 900000; running: true; repeat: true; triggeredOnStart: true; onTriggered: d.load() }

    Mpris.Mpris2Model { id: mpris }
    readonly property var player: mpris.currentPlayer
    readonly property bool playing: player?.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property real progress: player && player.length > 0 ? player.position / player.length : 0
    Timer { interval: 1000; repeat: true; running: d.playing; onTriggered: d.player.updatePosition() }
    property real phase: 0
    NumberAnimation on phase { from: 0; to: Math.PI * 2; duration: 2000; loops: Animation.Infinite; running: d.playing }

    component S: Sensors.Sensor { updateRateLimit: 1000 }
    readonly property alias cpu: cpu; readonly property alias cpuTemp: cpuTemp; readonly property alias cpuName: cpuName
    readonly property alias gpu: gpu; readonly property alias gpuTemp: gpuTemp; readonly property alias gpuTemp0: gpuTemp0
    readonly property alias ram: ram; readonly property alias ramUsed: ramUsed; readonly property alias ramTotal: ramTotal
    readonly property alias disk: disk; readonly property alias diskUsed: diskUsed; readonly property alias diskTotal: diskTotal
    readonly property alias down: down; readonly property alias up: up; readonly property alias downAll: downAll; readonly property alias upAll: upAll
    readonly property alias osName: osName; readonly property alias upTime: upTime
    S { id: cpu; sensorId: "cpu/all/usage" }
    S { id: cpuTemp; sensorId: "cpu/all/averageTemperature" }
    S { id: cpuName; sensorId: "cpu/cpu0/name" }
    S { id: gpu; sensorId: "gpu/all/usage" }
    S { id: gpuTemp; sensorId: "gpu/gpu1/temperature" }
    S { id: gpuTemp0; sensorId: "gpu/gpu0/temperature" }
    S { id: ram; sensorId: "memory/physical/usedPercent" }
    S { id: ramUsed; sensorId: "memory/physical/used" }
    S { id: ramTotal; sensorId: "memory/physical/total" }
    S { id: disk; sensorId: "disk/all/usedPercent" }
    S { id: diskUsed; sensorId: "disk/all/used" }
    S { id: diskTotal; sensorId: "disk/all/total" }
    S { id: down; sensorId: "network/all/download" }
    S { id: up; sensorId: "network/all/upload" }
    S { id: downAll; sensorId: "network/all/totalDownload" }
    S { id: upAll; sensorId: "network/all/totalUpload" }
    S { id: osName; sensorId: "os/system/name" }
    S { id: upTime; sensorId: "os/system/uptime" }
    // Hardware names and disks, which have no convenient sensor.
    property string cpuModel: ""
    property string gpuModel: ""
    property var disks: []
    property int diskIndex: 0
    readonly property var drive: disks.length ? disks[diskIndex % disks.length] : null
    readonly property string cpuCmd: "LC_ALL=C lscpu | sed -n 's/^Model name: *//p' | head -n1"
    readonly property string gpuCmd: "LC_ALL=C lspci 2>/dev/null | grep -E 'VGA|3D controller|Display controller'"
    readonly property string diskCmd: "lsblk -J -b -o NAME,TYPE,MOUNTPOINT,FSSIZE,FSUSED"
    function readGpu(out) {
        const lines = out.trim().split("\n").filter(l => l)
        if (!lines.length) return ""
        const line = lines.find(l => /NVIDIA/i.test(l)) || lines.find(l => /3D controller/.test(l)) || lines[0]
        const names = line.match(/\[[^\]]+\]/g)
        return names ? names[names.length - 1].slice(1, -1) : line.replace(/^.*?: /, "").replace(/ \(rev.*$/, "")
    }
    function readDisks(out) {
        const list = []
        for (const dev of JSON.parse(out).blockdevices) {
            if (dev.type !== "disk") continue
            let used = 0, size = 0
            const walk = n => {
                if (n.fssize && n.mountpoint && n.mountpoint !== "[SWAP]") { size += Number(n.fssize); used += Number(n.fsused) }
                (n.children || []).forEach(walk)
            }
            walk(dev)
            if (size > 0) list.push({ name: dev.name, used: used, size: size })
        }
        return list
    }
    P5.DataSource {
        engine: "executable"
        onNewData: (source, result) => {
            disconnectSource(source)
            const out = result.stdout || ""
            if (source === d.cpuCmd) d.cpuModel = out.trim()
            else if (source === d.gpuCmd) d.gpuModel = d.readGpu(out)
            else try { d.disks = d.readDisks(out) } catch (e) { d.disks = [] }
        }
        Component.onCompleted: { connectSource(d.cpuCmd); connectSource(d.gpuCmd) }
        property Timer poll: Timer { interval: 30000; running: true; repeat: true; triggeredOnStart: true; onTriggered: parent.connectSource(d.diskCmd) }
    }
    property var downs: []
    property var ups: []
    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: { d.downs = d.downs.concat([Number(down.value) || 0]).slice(-40); d.ups = d.ups.concat([Number(up.value) || 0]).slice(-40) }
    }
    function uptimeText() { const s = Number(upTime.value) || 0, h = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60); return "up " + (h ? h + "h " : "") + m + "m" }
}
