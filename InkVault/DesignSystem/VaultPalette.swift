import SwiftUI

enum VaultPalette {
    static let midnight = Color(hex: 0x1A1A2E)
    static let slate = Color(hex: 0x4A4E69)
    static let gilt = Color(hex: 0xC9A227)
    static let parchment = Color(hex: 0xF5F3EF)
    static let folio = Color(hex: 0xFFFFFF)
    static let ink = Color(hex: 0x0D0D0D)

    static let cornerSharp: CGFloat = 2
    static let cornerPanel: CGFloat = 4
    static let ruleWeight: CGFloat = 1

    static var vaultBackdrop: LinearGradient {
        LinearGradient(colors: [parchment, parchment.opacity(0.92)], startPoint: .top, endPoint: .bottom)
    }
}

extension Color {
    init(hex: UInt, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

enum VaultTypography {
    static func masthead(_ style: Font.TextStyle = .title2) -> Font {
        .system(style, design: .serif).weight(.semibold)
    }
    static func ledger(_ style: Font.TextStyle = .body) -> Font {
        .system(style, design: .serif)
    }
    static func label(_ style: Font.TextStyle = .caption) -> Font {
        .system(style, design: .default).weight(.medium)
    }
}
