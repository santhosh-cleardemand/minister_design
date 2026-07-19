import SwiftUI

// MARK: - Owl mascot animator
//
// Assets required in Assets.xcassets (exact names):
//   owl_wave_a, owl_wave_b, owl_wave_blink, owl_still, owl_type, owl_type_blink
//
// Because each frame was generated separately, the bodies drift a little.
// Option-1 approach: fast crossfades hide most of it. If a frame still looks
// off when it swaps in, nudge it with the knobs in `adjust` below (points).

enum MascotState { case greeting, still, typing }

private struct Adjust { var dx: CGFloat = 0; var dy: CGFloat = 0; var scale: CGFloat = 1 }

struct MascotView: View {
    var state: MascotState
    var size: CGFloat = 220

    // ── Per-frame alignment knobs ────────────────────────────────
    // Tweak dx/dy (points) and scale until every frame's feet/body
    // sit on the same spot as owl_wave_a. Start at 0,0,1.
    private let adjust: [String: Adjust] = [
        "owl_wave_a":     Adjust(dx: 0, dy: 0,  scale: 1.00),
        "owl_wave_b":     Adjust(dx: 0, dy: 0,  scale: 1.00),
        "owl_wave_blink": Adjust(dx: 0, dy: 0,  scale: 1.00),
        "owl_still":      Adjust(dx: 0, dy: 0,  scale: 1.00),
        "owl_type":       Adjust(dx: 0, dy: 0,  scale: 1.00),
        "owl_type_blink": Adjust(dx: 0, dy: 0,  scale: 1.00),
    ]
    // ─────────────────────────────────────────────────────────────

    @State private var waveOut = false
    @State private var blinking = false
    @State private var breathe = false

    private let waveTimer  = Timer.publish(every: 0.45, on: .main, in: .common).autoconnect()
    private let blinkTimer = Timer.publish(every: 3.4,  on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack(alignment: .bottom) {
            Ellipse()
                .fill(Color.black.opacity(0.07))
                .frame(width: size * 0.55, height: size * 0.08)
                .blur(radius: 3)
                .offset(y: -2)

            frames
                .frame(width: size, height: size)
                .scaleEffect(breathe ? 1.03 : 1.0, anchor: .bottom)
                .offset(y: breathe ? -4 : 0)
        }
        .frame(width: size, height: size)
        .onAppear {
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                breathe = true
            }
        }
        .onReceive(waveTimer) { _ in
            guard state == .greeting else { return }
            withAnimation(.easeInOut(duration: 0.22)) { waveOut.toggle() }
        }
        .onReceive(blinkTimer) { _ in
            guard state != .still else { return }
            blink()
        }
    }

    @ViewBuilder private var frames: some View {
        ZStack {
            switch state {
            case .greeting:
                frame("owl_wave_a").opacity(waveOut ? 0 : 1)
                frame("owl_wave_b").opacity(waveOut ? 1 : 0)
                frame("owl_wave_blink").opacity(blinking ? 1 : 0)
            case .typing:
                frame("owl_type")
                frame("owl_type_blink").opacity(blinking ? 1 : 0)
            case .still:
                frame("owl_still")
            }
        }
    }

    private func frame(_ name: String) -> some View {
        let a = adjust[name] ?? Adjust()
        return Image(name)
            .resizable()
            .scaledToFit()
            .scaleEffect(a.scale)
            .offset(x: a.dx, y: a.dy)
    }

    private func blink() {
        withAnimation(.easeIn(duration: 0.07))  { blinking = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
            withAnimation(.easeOut(duration: 0.07)) { blinking = false }
        }
    }
}
