import SwiftUI

// MARK: - Minister V2 design tokens
// Purple onboarding theme, ported from the V2 screenshots.

enum Theme {
    // Core palette
    static let violet      = Color(hex: 0x6C5CE7)   // primary accent
    static let violetDeep  = Color(hex: 0x4B3FD6)
    static let lavenderBG   = Color(hex: 0xF4F3F9)  // page background
    static let card         = Color(hex: 0xFFFFFF)
    static let ink          = Color(hex: 0x201B33)  // headings / Next button
    static let inkSoft       = Color(hex: 0x3A3550)
    static let muted        = Color(hex: 0x8E8A9C)  // secondary text
    static let hairline     = Color(hex: 0xECEAF4)

    // Icon tile
    static let tile         = Color(hex: 0xEFEDFB)

    // Badges
    static let activeBG     = Color(hex: 0xDCE7DD)
    static let activeText   = Color(hex: 0x4B6A55)
    static let scheduledBG  = Color(hex: 0xECEAF4)
    static let scheduledText = Color(hex: 0x6E6A80)

    // Illustration greens (kept from the kingdom art, muted to sit under violet)
    static let leaf         = Color(hex: 0x5FA37E)
    static let stone        = Color(hex: 0xE3E2EC)
    static let stoneEdge    = Color(hex: 0xCFCEDD)
    static let gold         = Color(hex: 0xE3B23C)
    static let sand         = Color(hex: 0xE7C56A)

    // Motion
    static let reveal = Animation.spring(response: 0.55, dampingFraction: 0.8)
    static func staggered(_ i: Int) -> Animation {
        reveal.delay(0.08 * Double(i))
    }
}

extension Color {
    init(hex: UInt, alpha: Double = 1) {
        self.init(
            .sRGB,
            red:   Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue:  Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

// Italic-serif accent (the "your gates, standing guard" hand-written line)
extension View {
    func accentScript(_ size: CGFloat = 15) -> some View {
        self.font(.system(size: size, weight: .regular, design: .serif))
            .italic()
            .foregroundColor(Theme.muted)
    }
}
