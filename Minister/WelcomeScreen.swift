import SwiftUI

// Opening screen: pastel background plate with a built-in ground-shadow oval,
// title in the clean upper area, and the animated fox standing ON that shadow.

struct WelcomeScreen: View {
    // inline colors so this file is self-contained
    private let violet = Color(red: 0.42, green: 0.36, blue: 0.91)
    private let ink    = Color(red: 0.13, green: 0.11, blue: 0.20)
    private let muted  = Color(red: 0.56, green: 0.54, blue: 0.61)

    // The bg_plate art places its ground shadow at ~89% of image height, and the
    // art's aspect (~0.463) matches the phone (~0.460) so it maps almost 1:1.
    private let groundFraction: CGFloat = 0.89    // fox VISIBLE feet land here
    private let feetMargin: CGFloat = 0.083       // transparent art below the feet

    var body: some View {
        GeometryReader { geo in
            let H = geo.size.height
            let W = geo.size.width

            ZStack {
                Image("bg_plate")
                    .resizable()
                    .scaledToFill()
                    .frame(width: W, height: H)
                    .clipped()
                    .ignoresSafeArea()

                // Title — pinned to the clean upper-left area.
                VStack(alignment: .leading, spacing: 8) {
                    Text("Hi, ").font(.system(size: 22, weight: .regular, design: .serif))
                        .foregroundColor(violet)
                    + Text("I'm your Minister")
                        .font(.system(size: 22, weight: .regular, design: .serif))
                        .foregroundColor(violet)

                    Text("Your dedicated partner in taking back your time!")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .padding(.horizontal, 28)
                .padding(.top, 8)

                // Fox — bottom-anchored so its VISIBLE feet land on the bg shadow.
                // The art has transparent margin below the feet, so the frame
                // bottom sits lower than the feet by feetMargin * size.
                let foxSize = W * 0.60
                FoxMascot(size: foxSize)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, H * (1 - groundFraction) - foxSize * feetMargin)

                // CTA — pinned to the very bottom over the ground band.
                Button(action: {}) {
                    Text("Hi, Minister")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Capsule().fill(ink))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.horizontal, 28)
                .padding(.bottom, 24)
            }
        }
    }
}

#Preview { WelcomeScreen() }
