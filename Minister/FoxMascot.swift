import SwiftUI

// MARK: - Fox mascot (open-app greeting: grounded wave + independent blink)
//
// Design brief this file implements:
//   • GROUNDED — the feet never move and never leave the floor. Every transform
//     is anchored at the feet. No bob, no float, no whole-body rotation/slide.
//   • IDLE BREATHING — a tiny scale pulse (1.0 → ~1.025) anchored at the feet,
//     so only the body softly expands; the feet stay planted.
//   • HAND WAVE — one arm waves from the shoulder with ease-in-out (slow at the
//     ends, faster through the middle) via overlapping crossfades between poses.
//     On open the arm raises in first, then keeps a slow, gentle continuous wave.
//   • BLINK — independent timer, quick (~0.15s) and eased (smooth close/reopen),
//     every few seconds, so the fox can blink mid-wave.
//
// Assets: fox_base, fox_wave_mid, fox_wave_up, fox_wave_up_out, fox_wave_up_blink
//         (fox_blink_half, fox_blink_closed used only by the idle mode).
//
// The fox art has ~8.3% transparent margin below the feet, so breathing is
// anchored at y = feetAnchor (not the frame bottom) to keep the feet still.

struct FoxMascot: View {
    var size: CGFloat = 260

    enum Mode { case greeting, idle }   // greeting = wave+blink, idle = still+blink
    var mode: Mode = .greeting

    // ── Per-frame alignment knobs (points / scale) ───────────────
    // Nudge each frame until its body registers with fox_base.
    private struct Fit { var dx: CGFloat = 0; var dy: CGFloat = 0; var scale: CGFloat = 1 }
    private let fit: [String: Fit] = [
        "fox_base":          Fit(),
        "fox_wave_mid":      Fit(),
        "fox_wave_up":       Fit(),
        "fox_wave_up_out":   Fit(),
        "fox_wave_up_blink": Fit(),
        "fox_blink_half":    Fit(),
        "fox_blink_closed":  Fit(),
    ]
    // Feet sit ~8.3% up from the bottom of the square art (measured). Anchor
    // breathing here so the feet stay planted while the body expands.
    private let feetAnchor = UnitPoint(x: 0.5, y: 1 - 0.083)
    // ─────────────────────────────────────────────────────────────

    // Tunables
    private let waveSpeed  = 2.4     // rad/s — swing rate of the wave (calm)
    private let raiseTime  = 0.6     // s — arm raise-in on appear
    private let breatheAmp = 0.025   // peak body expansion (1.0 → 1.025)
    private let breatheRate = 1.3    // rad/s — slow breath
    private let blinkEvery = 3.8     // s — blink period (3–5s feel)
    private let blinkDur   = 0.15    // s — blink length

    @State private var start = Date()

    var body: some View {
        TimelineView(.animation) { tl in
            let t = tl.date.timeIntervalSince(start)

            // Wave crossfade — sine gives natural ease-in-out (slow at the ends).
            let swing   = (sin(t * waveSpeed) + 1) / 2          // 0…1
            // Breathing — never below 1.0, anchored at the feet.
            let breathe = 1 + breatheAmp * (1 - cos(t * breatheRate)) / 2
            let raise   = min(1, t / raiseTime)                 // 0→1 arm raise-in
            let blink   = blinkAmount(t)

            content(mode: mode, swing: swing, raise: raise, blink: blink)
                .frame(width: size, height: size)
                .scaleEffect(breathe, anchor: feetAnchor)   // feet planted
                .frame(width: size, height: size)
        }
        .onAppear { start = Date() }
    }

    @ViewBuilder
    private func content(mode: Mode, swing: Double, raise: Double, blink: Double) -> some View {
        switch mode {
        case .greeting:
            ZStack {
                // entrance: base (arm down) dissolves up through mid into the wave
                frame("fox_base").opacity(1 - raise)
                frame("fox_wave_mid").opacity(raise * (1 - raise) * 2)   // brief midpoint
                // steady wave: two arm-up poses always partially blended (from the shoulder)
                Group {
                    frame("fox_wave_up").opacity((1 - swing) * raise)
                    frame("fox_wave_up_out").opacity(swing * raise)
                }
                // blink overlay (arm-up closed-eyes pose)
                frame("fox_wave_up_blink").opacity(blink * raise)
            }
        case .idle:
            ZStack {
                frame("fox_base")
                frame("fox_blink_half").opacity(blink < 0.5 ? blink * 2 : (1 - blink) * 2)
                frame("fox_blink_closed").opacity(max(0, blink * 2 - 1))
            }
        }
    }

    // Smooth eased 0→1→0 pulse (sin arch) once per blinkEvery seconds.
    private func blinkAmount(_ t: Double) -> Double {
        let p = t.truncatingRemainder(dividingBy: blinkEvery)
        guard p < blinkDur else { return 0 }
        return sin(p / blinkDur * .pi)       // 0 → 1 → 0, eased at both ends
    }

    private func frame(_ name: String) -> some View {
        let f = fit[name] ?? Fit()
        return Image(name)
            .resizable()
            .scaledToFit()
            .scaleEffect(f.scale)
            .offset(x: f.dx, y: f.dy)
    }
}
