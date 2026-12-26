// Arranges up to four windows per desktop and screen, like Hyprland. Meta+Shift+T turns it off and on.
"use strict";
const gap = 10;
let on = true;
const maximized = {};
const timer = new QTimer();
timer.singleShot = true;
timer.interval = 60;

function fits(w) {
    return w.normalWindow && !w.transient && !w.minimized && !w.fullScreen && !w.specialWindow && w.resizeable && w.moveable && !maximized[w.internalId];
}
function boxes(n, a) {
    const x = a.x + gap, y = a.y + gap, W = a.width - 2 * gap, H = a.height - 2 * gap;
    const w = Math.floor((W - gap) / 2), h = Math.floor((H - gap) / 2), r = x + w + gap, b = y + h + gap;
    const box = (x, y, width, height) => ({ x: x, y: y, width: width, height: height });
    if (n === 1) return [box(x, y, W, H)];
    if (n === 2) return [box(x, y, w, H), box(r, y, w, H)];
    if (n === 3) return [box(x, y, w, H), box(r, y, w, h), box(r, b, w, h)];
    return [box(x, y, w, h), box(r, y, w, h), box(x, b, w, h), box(r, b, w, h)];
}
function arrange() {
    if (!on) return;
    const desktop = workspace.currentDesktop;
    for (const screen of workspace.screens) {
        const list = workspace.windowList().filter(w => fits(w) && w.output === screen && (w.onAllDesktops || w.desktops.indexOf(desktop) >= 0)).slice(0, 4);
        if (!list.length) continue;
        const places = boxes(list.length, workspace.clientArea(KWin.MaximizeArea, screen, desktop));
        list.forEach((w, i) => { w.frameGeometry = places[i]; });
    }
}
function later() { timer.start(); }
function watch(w) {
    w.minimizedChanged.connect(later);
    w.fullScreenChanged.connect(later);
    w.desktopsChanged.connect(later);
    w.outputChanged.connect(later);
    w.maximizedAboutToChange.connect(mode => { maximized[w.internalId] = mode !== 0; later(); });
    w.interactiveMoveResizeFinished.connect(later);
}
timer.timeout.connect(arrange);
workspace.windowList().forEach(watch);
workspace.windowAdded.connect(w => { watch(w); later(); });
workspace.windowRemoved.connect(w => { delete maximized[w.internalId]; later(); });
workspace.currentDesktopChanged.connect(later);
registerShortcut("CrimsonTile", "Crimson: automatic tiling on/off", "Meta+Shift+T", () => { on = !on; later(); });
later();
