// Circular progress with a rounded stroke, optionally wavy.
import QtQuick
Canvas {
    property real value: 0
    property real start: -90
    property real sweep: 360
    property color colour: "#ff4060"
    property color track: "#3a1a22"
    property real stroke: 6
    property bool wavy: false
    property real phase: 0
    onValueChanged: requestPaint(); onPhaseChanged: requestPaint(); onColourChanged: requestPaint()
    onPaint: {
        const c = getContext("2d"); c.reset(); c.lineWidth = stroke; c.lineCap = "round"
        const r = Math.min(width, height) / 2 - stroke, a = start * Math.PI / 180, total = sweep * Math.PI / 180
        const v = Math.max(0, Math.min(1, value || 0))
        function path(from, to, wave) {
            c.beginPath()
            for (let i = 0; i <= 90; i++) {
                const t = from + (to - from) * i / 90, rr = r + (wave ? Math.sin(t * 24 + phase) * 2 : 0)
                const x = width / 2 + rr * Math.cos(t), y = height / 2 + rr * Math.sin(t)
                if (i === 0) c.moveTo(x, y); else c.lineTo(x, y)
            }
            c.stroke()
        }
        c.strokeStyle = track; path(a + total * v, a + total, false)
        if (v > 0.005) { c.strokeStyle = colour; path(a, a + total * v, wavy) }
    }
}
