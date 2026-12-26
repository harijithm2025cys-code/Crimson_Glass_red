"use strict";
const shader = effect.addFragmentShader(Effect.MapTexture, "thanos.frag");
function normal(w) { return w.normalWindow || w.dialog; }
function busy() { return effects.hasActiveFullScreenEffect; }
function run(w, from, to, ms) {
    return animate({ window: w, duration: animationTime(ms), curve: QEasingCurve.Linear,
        animations: [{ type: Effect.ShaderUniform, fragmentShader: shader, uniform: "progress", from: from, to: to }] });
}
effects.windowClosed.connect(function (w) {
    if (busy() || !normal(w) || !w.visible || w.skipsCloseAnimation) return;
    effect.grab(w, Effect.WindowClosedGrabRole, true);
    run(w, 0.0, 1.0, 1100);
});
