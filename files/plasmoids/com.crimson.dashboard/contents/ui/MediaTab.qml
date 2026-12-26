import QtQuick
import QtQuick.Layouts
import org.kde.plasma.private.mpris as Mpris

Item {
    id: m
    required property var d
    function time(us) { const s = Math.max(0, Math.floor((Number(us) || 0) / 1000000)); return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0") }
    // drifting background shapes
    Item {
        anchors.fill: parent; clip: true
        Repeater {
            model: 14
            Blob {
                required property int index
                width: 36 + index * 6; height: width; opacity: 0.16
                x: (index * 173) % 940; y: (index * 97) % 260; rotation: index * 47
                kind: ["circle","cookie","gem","pentagon","sunny","cookie9","clamshell"][index % 7]
                color: ["#7a1028","#a8485a","#dc143c","#6a3a44"][index % 4]
                NumberAnimation on rotation { from: index * 47; to: index * 47 + 360; duration: 40000 + index * 3000; loops: Animation.Infinite; running: m.d.playing }
            }
        }
    }
    RowLayout {
        anchors.fill: parent; anchors.margins: 14; spacing: 26
        // cover in a nine-sided cookie with a ring of bars
        Item {
            Layout.preferredWidth: 290; Layout.fillHeight: true
            Repeater {
                model: 40
                Item {
                    required property int index
                    anchors.centerIn: parent; rotation: index * 9
                    Rectangle { x: -3; y: -height - 112; width: 6; radius: 3; color: "#ff4060"
                        height: m.d.playing ? 8 + 16 * Math.abs(Math.sin(m.d.phase * (1 + index % 3) + index)) : 6 }
                }
            }
            Blob { id: shape; anchors.centerIn: parent; width: 210; height: 210; kind: "cookie9"; color: "#3a1a22"; layer.enabled: true }
            Ico { anchors.centerIn: parent; width: 70; height: 70; source: "media-album-cover-symbolic"; visible: art.status !== Image.Ready }
            Image { id: art; anchors.centerIn: parent; width: 176; height: 176; source: m.d.player?.artUrl ?? ""; fillMode: Image.PreserveAspectCrop }
        }
        ColumnLayout {
            Layout.fillWidth: true; Layout.fillHeight: true; spacing: 6; visible: !!m.d.player
            Item { Layout.fillHeight: true }
            Txt { Layout.fillWidth: true; text: m.d.player?.track ?? ""; font.pixelSize: 24 }
            Txt { Layout.fillWidth: true; text: m.d.player?.album ?? ""; color: "#b39aa0"; font.pixelSize: 16 }
            Txt { Layout.fillWidth: true; text: m.d.player?.artist ?? ""; color: "#e3a6b1"; font.pixelSize: 16 }
            RowLayout {
                Layout.topMargin: 24; spacing: 8
                Txt { text: m.time(m.d.player?.position); color: "#b39aa0" }
                Canvas {
                    Layout.fillWidth: true; implicitHeight: 18
                    property real v: m.d.progress
                    property real ph: m.d.phase
                    onVChanged: requestPaint(); onPhChanged: requestPaint()
                    onPaint: {
                        const c = getContext("2d"); c.reset(); c.lineWidth = 5; c.lineCap = "round"
                        const at = 3 + (width - 6) * Math.max(0, Math.min(1, v || 0))
                        c.strokeStyle = "#3a1a22"; c.beginPath(); c.moveTo(at, 9); c.lineTo(width - 3, 9); c.stroke()
                        c.strokeStyle = "#ff4060"; c.beginPath(); c.moveTo(3, 9)
                        for (let x = 3; x <= at; x += 2) c.lineTo(x, 9 + Math.sin(x / 7 - ph) * 3)
                        c.stroke(); c.fillStyle = "#ff4060"; c.fillRect(at - 2, 1, 4, 16)
                    }
                    MouseArea { anchors.fill: parent; onClicked: e => { if (m.d.player?.canSeek) m.d.player.position = e.x / width * m.d.player.length } }
                }
                Txt { text: m.time(m.d.player?.length); color: "#b39aa0" }
            }
            RowLayout {
                Layout.topMargin: 14; spacing: 5
                Btn { icon: "media-playlist-shuffle-symbolic"; on: m.d.player?.shuffle === Mpris.ShuffleStatus.On; onClicked: m.d.player.shuffle = on ? Mpris.ShuffleStatus.Off : Mpris.ShuffleStatus.On }
                Btn { icon: "media-skip-backward-symbolic"; implicitWidth: 46; onClicked: m.d.player.Previous() }
                Btn { icon: m.d.playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"; on: m.d.playing; Layout.fillWidth: true; onClicked: m.d.player.PlayPause() }
                Btn { icon: "media-skip-forward-symbolic"; implicitWidth: 46; onClicked: m.d.player.Next() }
                Btn { icon: "media-playlist-repeat-symbolic"; on: m.d.player?.loopStatus === Mpris.LoopStatus.Track || m.d.player?.loopStatus === Mpris.LoopStatus.Playlist
                    onClicked: m.d.player.loopStatus = on ? Mpris.LoopStatus.None : Mpris.LoopStatus.Playlist }
            }
            Item { Layout.fillHeight: true }
        }
        ColumnLayout {
            Layout.fillWidth: true; visible: !m.d.player; spacing: 8
            Blob { Layout.alignment: Qt.AlignHCenter; implicitWidth: 110; implicitHeight: 110; kind: "clamshell"; color: "#7a1028"
                Ico { anchors.centerIn: parent; width: 52; height: 52; source: "view-media-playlist-symbolic"; color: "#ffdbe0" } }
            Txt { Layout.alignment: Qt.AlignHCenter; text: "Nothing playing"; font.pixelSize: 26 }
            Txt { Layout.alignment: Qt.AlignHCenter; text: "Play something for it to show up here!"; color: "#b39aa0"; font.pixelSize: 15 }
        }
    }
}
