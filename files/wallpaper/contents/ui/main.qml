// Live poppy wallpaper: slow breathing zoom, drifting petals, and a day, date and time widget.
import QtQuick
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root
    property date now: new Date()
    // Empty means the built-in live poppies.
    readonly property string media: root.configuration.Media || ""
    readonly property url mediaUrl: media ? "file://" + encodeURI(media).replace(/#/g, "%23").replace(/\?/g, "%3F") : ""
    readonly property string kind: !media ? "poppies" : /\.(mp4|webm|mkv|mov)$/i.test(media) ? "video" : /\.gif$/i.test(media) ? "gif" : "picture"
    Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.now = new Date() }
    Rectangle { anchors.fill: parent; color: "#010204"; clip: true
        Image { anchors.fill: parent; visible: root.kind === "picture"; source: visible ? root.mediaUrl : ""; fillMode: Image.PreserveAspectCrop; asynchronous: true }
        AnimatedImage { anchors.fill: parent; visible: root.kind === "gif"; source: visible ? root.mediaUrl : ""; fillMode: Image.PreserveAspectCrop }
        Loader {
            anchors.fill: parent; active: root.kind === "video"
            // loaded on demand so the wallpaper still works without the video module
            source: active ? "Video.qml" : ""
            onLoaded: item.source = Qt.binding(() => root.mediaUrl)
        }
        Image {
            visible: root.kind === "poppies"
            anchors.fill: parent; source: "../images/poppies.jpg"; fillMode: Image.PreserveAspectCrop
            horizontalAlignment: Image.AlignRight; smooth: true
            transformOrigin: Item.BottomRight
            SequentialAnimation on scale {
                loops: Animation.Infinite
                NumberAnimation { from: 1.0; to: 1.045; duration: 9000; easing.type: Easing.InOutSine }
                NumberAnimation { from: 1.045; to: 1.0; duration: 9000; easing.type: Easing.InOutSine }
            }
        }
        Repeater {
            model: root.kind === "poppies" ? 16 : 0
            Rectangle {
                id: petal
                required property int index
                readonly property real start: (index * 0.6180339) % 1
                property real t: 0
                width: 7 + (index % 4) * 3; height: width * 0.7; radius: height / 2
                color: index % 3 ? "#c4141f" : "#ff3b3b"; opacity: 0.25 + (index % 5) * 0.09
                x: root.width * (0.42 + start * 0.62) - t * root.width * 0.22 + Math.sin(t * 9 + index) * 24
                y: -30 + ((t + start) % 1) * (root.height + 60)
                rotation: t * 720 + index * 40
                NumberAnimation on t { from: 0; to: 1; duration: 14000 + (petal.index % 6) * 2600; loops: Animation.Infinite }
            }
        }
    }

    // Letters drawn as strokes on a 10 x 14 grid, in a cut geometric style.
    readonly property var glyphs: ({
        A: "0,14 5,0 10,14", B: "0,0 7,0 10,3 7,7 10,11 7,14 0,14 0,0;0,7 7,7", C: "10,0 3,0 0,3 0,11 3,14 10,14",
        D: "0,0 5,0 10,4 10,10 5,14 0,14", E: "10,0 0,0;3,7 9,7;0,14 10,14", F: "10,0 0,0 0,14;3,7 8,7",
        G: "10,0 3,0 0,3 0,11 3,14 10,14 10,8 6,8", H: "0,0 0,14;10,0 10,14;3,7 7,7", I: "5,0 5,14",
        J: "10,0 10,11 7,14 2,14 0,11", L: "0,0 0,14 10,14", M: "0,14 1,0 5,8 9,0 10,14", N: "0,14 0,0 10,14 10,0",
        O: "3,0 7,0 10,3 10,11 7,14 3,14 0,11 0,3 3,0", P: "0,14 0,0 7,0 10,3 7,8 3,8", R: "0,14 0,0 7,0 10,3 7,7 3,7 10,14",
        S: "10,0 2,0 0,3 2,7 8,7 10,11 8,14 0,14", T: "0,0 10,0;5,3 5,14", U: "0,0 0,11 3,14 7,14 10,11 10,0",
        V: "0,0 5,14 10,0", W: "0,0 2,14 5,6 8,14 10,0", Y: "0,0 5,7 10,0;5,9 5,14"
    })
    component Word: Canvas {
        property string word
        property real size: 40
        property real spacing: size * 0.55
        readonly property real unit: size / 14
        function advance(ch) { return (ch === "I" ? unit : unit * 10) + spacing }
        width: { let w = 0; for (const ch of word) w += advance(ch); return Math.ceil(w + unit * 2) }
        height: Math.ceil(size + unit * 2)
        onWordChanged: requestPaint()
        onSizeChanged: requestPaint()
        onPaint: {
            const c = getContext("2d"); c.reset()
            c.strokeStyle = "#ffffff"; c.lineWidth = Math.max(2, size * 0.085); c.lineJoin = "miter"
            let x = unit
            for (const ch of word) {
                for (const stroke of (root.glyphs[ch] || "").split(";")) {
                    if (!stroke) continue
                    c.beginPath()
                    stroke.split(" ").forEach((p, i) => {
                        const [a, b] = p.split(",").map(Number)
                        const px = x + (ch === "I" ? 0 : a * unit), py = unit + b * unit
                        if (i) c.lineTo(px, py); else c.moveTo(px, py)
                    })
                    c.stroke()
                }
                x += advance(ch)
            }
        }
    }
    Column {
        id: clock
        readonly property real k: root.height / 1080
        readonly property var en: Qt.locale("en_US")
        x: 80 * k; anchors.bottom: parent.bottom; anchors.bottomMargin: 110 * k
        spacing: 22 * k
        Word { word: clock.en.toString(root.now, "dddd").toUpperCase(); size: 72 * clock.k }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; spacing: 14 * clock.k
            Word { word: clock.en.toString(root.now, "MMMM").toUpperCase(); size: 30 * clock.k; spacing: 7 * clock.k; anchors.verticalCenter: parent.verticalCenter }
            Text { text: clock.en.toString(root.now, "d, yyyy"); color: "#ffffff"; font.pixelSize: 38 * clock.k; anchors.verticalCenter: parent.verticalCenter }
        }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "- " + clock.en.toString(root.now, "hh:mm AP") + " -"; color: "#ff2b2b"; font.pixelSize: 30 * clock.k }
    }
}
