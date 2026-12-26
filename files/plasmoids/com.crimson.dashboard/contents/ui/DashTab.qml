import QtQuick
import QtQuick.Layouts
import org.kde.plasma.private.mpris as Mpris
import org.kde.coreaddons as KCoreAddons

GridLayout {
    id: g
    required property var d
    rowSpacing: 10; columnSpacing: 10
    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: g.now = new Date() }
    KCoreAddons.KUser { id: kuser }

    // weather
    Box {
        Layout.row: 0; Layout.column: 0; Layout.columnSpan: 2; Layout.preferredWidth: 250; Layout.fillHeight: true; radius: 34
        Row {
            anchors.centerIn: parent; spacing: 18
            Ico { anchors.verticalCenter: parent.verticalCenter; width: 62; height: 62; source: g.d.w ? g.d.icon(g.d.w.current.weather_code) : "weather-none-available-symbolic" }
            Column {
                anchors.verticalCenter: parent.verticalCenter; spacing: 2
                Txt { anchors.horizontalCenter: parent.horizontalCenter; text: g.d.w ? Math.round(g.d.w.current.temperature_2m) + "°C" : "--"; color: "#ff4060"; font.pixelSize: 28; font.weight: Font.DemiBold }
                Txt { anchors.horizontalCenter: parent.horizontalCenter; width: Math.min(implicitWidth, 130); text: g.d.w ? g.d.sky(g.d.w.current.weather_code) : g.d.status; font.pixelSize: 12 }
            }
        }
    }
    // user: OS gem, pill avatar, uptime clamshell, window manager bubble
    Box {
        Layout.row: 0; Layout.column: 2; Layout.columnSpan: 3; Layout.preferredWidth: 340; Layout.preferredHeight: 138; radius: 30
        Item {
            anchors.fill: parent; anchors.margins: 14
            Blob { id: pill; x: 30; width: 110; height: 110; kind: "clamshell"; color: "#3a1a22"; layer.enabled: true }
            Ico { anchors.centerIn: pill; width: 46; height: 46; source: "user-symbolic"; visible: face.status !== Image.Ready }
            Image { id: face; anchors.fill: pill; source: kuser.faceIconUrl; fillMode: Image.PreserveAspectCrop; visible: status === Image.Ready }
            Blob { x: 0; y: 0; width: 44; height: 44; kind: "gem"; color: "#7a1028"
                Ico { anchors.centerIn: parent; width: 24; height: 24; source: "start-here-kde-symbolic"; color: "#ffdbe0" } }
            Blob { id: upShape; x: 118; anchors.bottom: parent.bottom; width: 40; height: 40; kind: "clamshell"; color: "#5a2a36"
                Ico { anchors.centerIn: parent; source: "clock-symbolic"; color: "#ffdbe0" } }
            Txt { anchors.left: upShape.right; anchors.leftMargin: 8; anchors.verticalCenter: upShape.verticalCenter; width: 140; text: g.d.uptimeText() }
            Rectangle { x: 142; y: 52; width: 8; height: 8; radius: 4; color: "#4a2029" }
            Rectangle { x: 154; y: 40; width: 13; height: 13; radius: 7; color: "#4a2029" }
            Rectangle {
                x: 158; y: 2; height: 34; radius: 17; width: wm.implicitWidth + 26; color: "#4a2029"
                Row { id: wm; anchors.centerIn: parent; spacing: 6
                    Ico { width: 15; height: 15; source: "window-symbolic" }
                    Txt { text: "KWin..."; font.italic: true } }
            }
        }
    }
    // stacked clock
    Box {
        Layout.row: 1; Layout.column: 0; Layout.preferredWidth: 110; Layout.fillHeight: true; radius: 24
        Column {
            anchors.centerIn: parent; spacing: -10
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatTime(g.now, "HH"); color: "#e3a6b1"; font.pixelSize: 40; font.weight: Font.DemiBold }
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: "•••"; color: "#ff4060"; font.pixelSize: 36 }
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatTime(g.now, "mm"); color: "#e3a6b1"; font.pixelSize: 40; font.weight: Font.DemiBold }
        }
    }
    // calendar
    Box {
        id: cal
        Layout.row: 1; Layout.column: 1; Layout.columnSpan: 3; Layout.fillWidth: true; Layout.preferredHeight: 260; radius: 30
        property date shown: new Date()
        function move(n) { shown = new Date(shown.getFullYear(), shown.getMonth() + n, 1) }
        WheelHandler { onWheel: e => cal.move(e.angleDelta.y > 0 ? -1 : 1) }
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 12; spacing: 2
            RowLayout {
                Btn { icon: "go-previous-symbolic"; tone: "transparent"; implicitWidth: 28; implicitHeight: 28; onClicked: cal.move(-1) }
                Txt { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: Qt.formatDate(cal.shown, "MMMM yyyy"); color: "#ff4060"; font.pixelSize: 15; font.weight: Font.Medium
                    MouseArea { anchors.fill: parent; onClicked: cal.shown = new Date() } }
                Btn { icon: "go-next-symbolic"; tone: "transparent"; implicitWidth: 28; implicitHeight: 28; onClicked: cal.move(1) }
            }
            GridLayout {
                columns: 7; rowSpacing: 1; columnSpacing: 3; uniformCellWidths: true
                Repeater {
                    model: ["Sun","Mon","Tue","Wed","Thu","Fri","Sat"]
                    Txt { required property string modelData; required property int index; Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: modelData; font.weight: Font.Medium; font.pixelSize: 12; color: index % 6 === 0 ? "#dc143c" : "#eee4e6" }
                }
                Repeater {
                    model: 42
                    Item {
                        required property int index
                        readonly property date day: new Date(cal.shown.getFullYear(), cal.shown.getMonth(), 1 - new Date(cal.shown.getFullYear(), cal.shown.getMonth(), 1).getDay() + index)
                        readonly property bool today: day.toDateString() === g.now.toDateString()
                        Layout.fillWidth: true; implicitHeight: 28
                        Blob { anchors.centerIn: parent; width: 30; height: 30; kind: "sunny"; color: "#ff4060"; visible: parent.today }
                        Txt { anchors.centerIn: parent; text: parent.day.getDate(); font.pixelSize: 12
                            color: parent.today ? "#14090c" : (parent.day.getDay() % 6 === 0 ? "#dc143c" : "#c9b4b9")
                            opacity: parent.today || parent.day.getMonth() === cal.shown.getMonth() ? 1 : 0.4 }
                    }
                }
            }
        }
    }
    // three resource rings
    Box {
        Layout.row: 1; Layout.column: 4; Layout.preferredWidth: 90; Layout.fillHeight: true; radius: 24
        Column {
            anchors.centerIn: parent; spacing: 10
            Repeater {
                model: [[g.d.cpu, "applications-system-symbolic", "#ff4060"], [g.d.ram, "media-flash-memory-stick", "#dc143c"], [g.d.disk, "drive-harddisk-symbolic", "#e3a6b1"]]
                Arc {
                    required property var modelData
                    width: 68; height: 68; value: (Number(modelData[0].value) || 0) / 100; colour: modelData[2]
                    Ico { anchors.centerIn: parent; width: 24; height: 24; source: modelData[1]; color: modelData[2] }
                }
            }
        }
    }
    // media with half-circle wavy progress
    Box {
        Layout.row: 0; Layout.column: 5; Layout.rowSpan: 2; Layout.preferredWidth: 210; Layout.fillHeight: true; radius: 44
        Item {
            anchors.fill: parent; anchors.topMargin: 10
            Arc { id: prog; anchors.centerIn: cover; width: cover.width + 34; height: width; start: -180; sweep: 180; wavy: true; phase: g.d.phase; value: g.d.progress }
            Rectangle {
                id: cover
                anchors.top: parent.top; anchors.topMargin: 22; anchors.horizontalCenter: parent.horizontalCenter
                width: 150; height: 150; radius: 75; color: "#3a1a22"
                Ico { anchors.centerIn: parent; width: 48; height: 48; source: "media-album-cover-symbolic" }
                Image { anchors.fill: parent; source: g.d.player?.artUrl ?? ""; fillMode: Image.PreserveAspectCrop }
            }
            Column {
                anchors.top: cover.bottom; anchors.topMargin: 16; anchors.horizontalCenter: parent.horizontalCenter; spacing: 6
                Txt { width: 180; horizontalAlignment: Text.AlignHCenter; color: "#ff4060"; font.pixelSize: 15; text: g.d.player?.track || "No media" }
                Txt { width: 180; horizontalAlignment: Text.AlignHCenter; color: "#8a6e74"; font.pixelSize: 12; text: g.d.player?.album || "No media" }
                Txt { width: 180; horizontalAlignment: Text.AlignHCenter; color: "#e3a6b1"; text: g.d.player?.artist || "No media" }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter; spacing: 4; topPadding: 8
                    Btn { icon: "media-skip-backward-symbolic"; enabled: !!g.d.player; onClicked: g.d.player.Previous() }
                    Btn { icon: g.d.playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"; on: g.d.playing; implicitWidth: 84; enabled: !!g.d.player; onClicked: g.d.player.PlayPause() }
                    Btn { icon: "media-skip-forward-symbolic"; enabled: !!g.d.player; onClicked: g.d.player.Next() }
                }
            }
        }
    }
}
