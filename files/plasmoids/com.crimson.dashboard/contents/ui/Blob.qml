// Material-style shapes with an optional wavy fill level.
import QtQuick
Canvas {
    property string kind: "circle"
    property color color: "#2a1218"
    property color fillColor: "transparent"
    property real level: -1
    property real phase: 0
    onColorChanged: requestPaint(); onKindChanged: requestPaint(); onLevelChanged: requestPaint(); onPhaseChanged: requestPaint()
    function outline(c) {
        const s = Math.min(width, height), cx = width / 2, cy = height / 2
        function poly(pts, r) {
            const p = pts.map(q => [cx + q[0] * s / 2, cy + q[1] * s / 2])
            c.moveTo((p[0][0] + p[p.length - 1][0]) / 2, (p[0][1] + p[p.length - 1][1]) / 2)
            for (let i = 0; i < p.length; i++) { const n = p[(i + 1) % p.length]; c.arcTo(p[i][0], p[i][1], n[0], n[1], r * s) }
        }
        function wave(n, depth) {
            for (let i = 0; i <= 180; i++) {
                const a = i / 180 * Math.PI * 2, r = s / 2 * (1 - depth + depth * Math.cos(a * n))
                const x = cx + r * Math.sin(a), y = cy - r * Math.cos(a)
                if (i === 0) c.moveTo(x, y); else c.lineTo(x, y)
            }
        }
        c.beginPath()
        if (kind === "pentagon") poly([[0,-1],[0.98,-0.28],[0.62,0.9],[-0.62,0.9],[-0.98,-0.28]], 0.14)
        else if (kind === "slanted") poly([[-0.6,-0.82],[1,-0.82],[0.6,0.82],[-1,0.82]], 0.2)
        else if (kind === "gem") poly([[0,-1],[0.88,-0.45],[0.72,0.62],[0,1],[-0.72,0.62],[-0.88,-0.45]], 0.12)
        else if (kind === "clamshell") poly([[-0.55,-0.82],[0.55,-0.82],[1,0],[0.55,0.82],[-0.55,0.82],[-1,0]], 0.17)
        else if (kind === "triangle") poly([[0,-0.95],[0.95,0.7],[-0.95,0.7]], 0.14)
        else if (kind === "diamond") poly([[0,-1],[0.75,0],[0,1],[-0.75,0]], 0.12)
        else if (kind === "square") poly([[-0.8,-0.8],[0.8,-0.8],[0.8,0.8],[-0.8,0.8]], 0.2)
        else if (kind === "arrow") poly([[0,-0.9],[0.9,0.75],[0,0.4],[-0.9,0.75]], 0.08)
        else if (kind === "sunny") wave(8, 0.1)
        else if (kind === "cookie") wave(4, 0.1)
        else if (kind === "cookie9") wave(9, 0.06)
        else if (kind === "softburst") wave(10, 0.14)
        else c.arc(cx, cy, s / 2, 0, Math.PI * 2)
        c.closePath()
    }
    onPaint: {
        const c = getContext("2d"); c.reset(); outline(c); c.fillStyle = color; c.fill()
        if (level < 0) return
        c.save(); outline(c); c.clip()
        const top = height * (1 - Math.max(0, Math.min(1, level)))
        c.beginPath(); c.moveTo(0, height)
        for (let x = 0; x <= width; x += 3) c.lineTo(x, top + Math.sin(x / width * Math.PI * 4 + phase) * 4)
        c.lineTo(width, height); c.closePath(); c.fillStyle = fillColor; c.fill(); c.restore()
    }
}
