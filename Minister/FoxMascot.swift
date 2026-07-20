import SwiftUI

// MARK: - Fox mascot (open-app greeting: seamless wave + blink)
//
// Assets required in Assets.xcassets (map from pictures/):
//   fox_base, fox_wave_mid, fox_wave_up, fox_wave_up_out, fox_wave_up_blink
//   (fox_blink_half, fox_blink_closed optional — used only for the idle state)
//
// Motion is driven by ONE continuous clock (TimelineView) so the wave is a
// smooth sine path, not a slideshow: overlapping crossfades + easing + a
// little body follow-through. Blink runs on its own phase so the fox can blink
// mid-wave. Per-frame alignment knobs kill the drift between separately drawn
// frames.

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
    // ─────────────────────────────────────────────────────────────

    // Tunables
    private let waveSpeed  = 2.6     // rad/s — swing rate of the wave
    private let raiseTime  = 0.55    // s — arm raise-in on appear
    private let blinkEvery = 3.5     // s — blink period
    private let blinkDur   = 0.18    // s — blink length

    @State private var start = Date()

    var body: some View {
        TimelineView(.animation) { tl in
            let t = tl.date.timeIntervalSince(start)

            // continuous drivers
            let swing   = (sin(t * waveSpeed) + 1) / 2          // 0…1 wave crossfade
            let breathe = 1 + 0.025 * sin(t * 1.6)              // gentle breathe
            let bob     = CGFloat(-3 * sin(t * 1.6))            // vertical bob
            let tilt    = mode == .greeting ? 1.4 * sin(t * waveSpeed) : 0  // follow-through
            let raise   = min(1, t / raiseTime)                 // 0→1 arm raise-in
            let blink   = blinkAmount(t)

            ZStack(alignment: .bottom) {
                // grounding shadow (stays put while the body bobs)
                Ellipse()
                    .fill(Color.black.opacity(0.06))
                    .frame(width: size * 0.5, height: size * 0.07)
                    .blur(radius: 3)

                content(mode: mode, swing: swing, raise: raise, blink: blink)
                    .frame(width: size, height: size)
                    .rotationEffect(.degrees(tilt), anchor: .bottom)
                    .scaleEffect(breathe, anchor: .bottom)
                    .offset(y: bob)
            }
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
                // steady wave: two arm poses always partially blended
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

    // 0→1→0 pulse once per blinkEvery seconds
    private func blinkAmount(_ t: Double) -> Double {
        let p = t.truncatingRemainder(dividingBy: blinkEvery)
        guard p < blinkDur else { return 0 }
        let x = p / blinkDur                 // 0…1 across the blink
        return 1 - abs(x - 0.5) * 2          // triangle: up then down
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
