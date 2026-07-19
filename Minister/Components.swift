import SwiftUI

// MARK: - Status badge (ACTIVE / SCHEDULED)
struct StatusBadge: View {
    enum Kind { case active, scheduled }
    let kind: Kind
    var body: some View {
        Text(kind == .active ? "ACTIVE" : "SCHEDULED")
            .font(.system(size: 11, weight: .semibold))
            .tracking(0.5)
            .foregroundColor(kind == .active ? Theme.activeText : Theme.scheduledText)
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(Capsule().fill(kind == .active ? Theme.activeBG : Theme.scheduledBG))
    }
}

// MARK: - A gate row (Social Media / Games cards)
struct GateRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let badge: StatusBadge.Kind

    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Theme.tile)
                .frame(width: 44, height: 44)
                .overlay(Image(systemName: icon).font(.system(size: 18, weight: .medium))
                    .foregroundColor(Theme.violet))
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 16, weight: .semibold)).foregroundColor(Theme.ink)
                Text(subtitle).font(.system(size: 13)).foregroundColor(Theme.muted)
            }
            Spacer()
            StatusBadge(kind: badge)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.hairline, lineWidth: 1))
    }
}

// MARK: - Primary pill button (the dark "Next")
struct PrimaryButton: View {
    let title: String
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(Capsule().fill(Theme.ink))
        }
        .buttonStyle(PressStyle())
    }
}

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Progress dots
struct PageDots: View {
    let count: Int
    let index: Int
    var body: some View {
        HStack(spacing: 7) {
            ForEach(0..<count, id: \.self) { i in
                Capsule()
                    .fill(i == index ? Theme.violet : Theme.hairline)
                    .frame(width: i == index ? 22 : 7, height: 7)
                    .animation(.spring(response: 0.4, dampingFraction: 0.7), value: index)
            }
        }
    }
}

// MARK: - Reveal helper — fades + lifts content in when `show` flips true
struct Reveal<Content: View>: View {
    let index: Int
    let show: Bool
    @ViewBuilder var content: Content
    var body: some View {
        content
            .opacity(show ? 1 : 0)
            .offset(y: show ? 0 : 18)
            .animation(Theme.staggered(index), value: show)
    }
}
