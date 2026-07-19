import SwiftUI

// First 3 screens with the exact flow:
//  0 Welcome   → owl greeting (wave + blink + smile). Tap button → owl .still, go to 1
//  1 Who are you → owl .still until the field is focused/typed → owl .typing (happy + blink)
//  2 Acquainted → owl greeting again, name greeting types on

struct OnboardingV2: View {
    @State private var page = 0
    @State private var name = ""
    @State private var mascot: MascotState = .greeting
    @State private var typed = ""
    @FocusState private var nameFocused: Bool

    private var greetingLine: String {
        "Let's get to know each other, \(name.isEmpty ? "friend" : name)!"
    }

    var body: some View {
        ZStack {
            Image("bg_plate").resizable().scaledToFill().ignoresSafeArea()
            Color.white.opacity(0.001)

            Group {
                switch page {
                case 0: welcome
                case 1: whoAreYou
                default: acquainted
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Mascot floats over the plate's ground, lower-center
            VStack {
                Spacer()
                MascotView(state: mascot, size: 230)
                    .padding(.bottom, page == 2 ? 150 : 190)
            }
            .allowsHitTesting(false)
        }
        .onChange(of: page) { newPage in
            switch newPage {
            case 0: mascot = .greeting
            case 1: mascot = .still
            default: mascot = .greeting; runTypewriter()
            }
        }
        .onChange(of: nameFocused) { focused in
            if page == 1 { mascot = focused ? .typing : (name.isEmpty ? .still : .typing) }
        }
        .onChange(of: name) { _ in
            if page == 1 { mascot = .typing }
        }
    }

    // MARK: 0 — Welcome
    private var welcome: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Hi, ").font(.system(size: 22, weight: .regular, design: .serif)).foregroundColor(Theme.violet)
            + Text("I'm your Minister").font(.system(size: 22, weight: .regular, design: .serif)).foregroundColor(Theme.violet)
            Text("Your dedicated partner in taking back your time!")
                .font(.system(size: 24, weight: .bold)).foregroundColor(Theme.ink)
            Spacer()
            PrimaryButton(title: "Hi, Minister") {
                mascot = .still
                withAnimation(.easeInOut(duration: 0.35)) { page = 1 }
            }
        }
        .padding(24).padding(.top, 24)
    }

    // MARK: 1 — Who are you
    private var whoAreYou: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("… and who are you?")
                .font(.system(size: 24, weight: .bold)).foregroundColor(Theme.ink)
            Text("Enter the name you would like to go by.")
                .font(.system(size: 15)).foregroundColor(Theme.muted)
                .opacity(name.isEmpty && !nameFocused ? 0 : 1)

            HStack {
                TextField("Name", text: $name)
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(Theme.ink)
                    .tint(Theme.violet)
                    .focused($nameFocused)
                    .submitLabel(.done)
                    .onSubmit(confirmName)
                if !name.isEmpty {
                    Button { name = "" } label: {
                        Image(systemName: "xmark.circle.fill").foregroundColor(Theme.muted)
                    }
                    Button(action: confirmName) {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Theme.violet)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(.white).overlay(Circle().stroke(Theme.hairline)))
                    }
                }
            }
            Spacer()
        }
        .padding(24).padding(.top, 24)
        .onAppear { DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { nameFocused = true } }
    }

    // MARK: 2 — Acquainted (typewriter)
    private var acquainted: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(typed)
                .font(.system(size: 24, weight: .bold)).foregroundColor(Theme.ink)
                .frame(minHeight: 64, alignment: .topLeading)
            Text("I'll start by explaining what I can do for you.")
                .font(.system(size: 15)).foregroundColor(Theme.muted)
                .opacity(typed.count >= greetingLine.count ? 1 : 0)
                .animation(.easeIn, value: typed)
            Spacer()
            PrimaryButton(title: "Go for it") {
                withAnimation(.easeInOut(duration: 0.35)) { page = 0 }  // loop for demo
            }
            .opacity(typed.count >= greetingLine.count ? 1 : 0.4)
        }
        .padding(24).padding(.top, 24)
    }

    // MARK: helpers
    private func confirmName() {
        nameFocused = false
        withAnimation(.easeInOut(duration: 0.35)) { page = 2 }
    }

    private func runTypewriter() {
        typed = ""
        let chars = Array(greetingLine)
        for (i, ch) in chars.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.045) {
                if page == 2 { typed.append(ch) }
            }
        }
    }
}

#Preview { OnboardingV2() }
