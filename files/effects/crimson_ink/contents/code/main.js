"use strict";
const shader = effect.addFragmentShader(Effect.MapTexture, "ink.frag");
function normal(w) { return w.normalWindow || w.dialog; }
function busy() { return effects.hasActiveFullScreenEffect; }
function run(w, from, to, ms) {
    return animate({ window: w, duration: animationTime(ms), curve: QEasingCurve.Linear,
        animations: [{ type: Effect.ShaderUniform, fragmentShader: shader, uniform: "progress", from: from, to: to }] });
}
function manage(w) {
    w.minimizedChanged.connect(function () {
        if (busy() || !normal(w)) return;
        const now = w.minimized ? "inkOut" : "inkIn", other = w.minimized ? "inkIn" : "inkOut";
        // Still running the opposite way: turn it around from where it is.
        if (w[other]) {
            if (redirect(w[other], Effect.Backward)) return;
            cancel(w[other]);
            delete w[other];
        }
        if (w[now]) {
            if (redirect(w[now], Effect.Forward)) return;
            cancel(w[now]);
        }
        w[now] = w.minimized ? run(w, 0.0, 1.0, 800) : run(w, 1.0, 0.0, 800);
    });
}
effects.windowAdded.connect(manage);
effects.stackingOrder.forEach(manage);
