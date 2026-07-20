import SwiftUI

// Opening screen: pastel background plate, title in the clean upper area,
// the animated fox standing on the ground shadow.

struct WelcomeScreen: View {
    // inline colors so this file is self-contained
    private let violet = Color(red: 0.42, green: 0.36, blue: 0.91)
    private let ink    = Color(red: 0.13, green: 0.11, blue: 0.20)
    private let muted  = Color(red: 0.56, green: 0.54, blue: 0.61)

    var body: some View {
        ZStack {
            Image("bg_plate")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            VStack(spacing: 0) {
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
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 28)
                .padding(.top, 40)

                Spacer()

                // Fox stands on the ground shadow near the lower third.
                FoxMascot(size: 250)
                    .padding(.bottom, 120)   // nudge to sit on the bg shadow oval

                Button(action: {}) {
                    Text("Hi, Minister")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Capsule().fill(ink))
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 24)
            }
        }
    }
}

#Preview { WelcomeScreen() }
