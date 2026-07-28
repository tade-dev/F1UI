import SwiftUI

public enum F1Tokens {
    public enum Colors {
        /// #0A0A0E — near-black background
        public static let abyss = Color(red: 10.0 / 255.0, green: 10.0 / 255.0, blue: 14.0 / 255.0)
        /// #00FFEF — neon cyan accent
        public static let neonCyan = Color(red: 0.0 / 255.0, green: 255.0 / 255.0, blue: 239.0 / 255.0)
        public static let textPrimary = Color.white
        public static let textSecondary = Color(white: 0.65)
        public static let textTertiary = Color(white: 0.4)
        public static let separator = Color(white: 0.15)
        public static let gainingGreen = Color(red: 0.2, green: 1.0, blue: 0.4)
        public static let losingRed = Color(red: 1.0, green: 0.3, blue: 0.3)
        public static let purpleSector = Color(red: 0.75, green: 0.35, blue: 1.0)
    }

    public enum Spacing {
        public static let xxs: CGFloat = 2
        public static let xs: CGFloat = 4
        public static let s: CGFloat = 8
        public static let m: CGFloat = 12
        public static let l: CGFloat = 16
        public static let xl: CGFloat = 24
        public static let xxl: CGFloat = 32
    }

    public enum Radii {
        public static let s: CGFloat = 4
        public static let m: CGFloat = 8
        public static let l: CGFloat = 12
        public static let xl: CGFloat = 20
    }

    public enum Durations {
        public static let quick: Double = 0.15
        public static let standard: Double = 0.3
        public static let slow: Double = 0.6
    }

    public enum Animations {
        public static let quickSpring: Animation = .spring(response: 0.25, dampingFraction: 0.85)
        public static let standardSpring: Animation = .spring(response: 0.4, dampingFraction: 0.75)
        public static let bouncySpring: Animation = .spring(response: 0.5, dampingFraction: 0.6)
        public static let reorderSpring: Animation = .spring(response: 0.45, dampingFraction: 0.82)
    }

    public enum Fonts {
        public static let mono: Font = .system(size: 14, weight: .medium, design: .monospaced)
        public static let monoSmall: Font = .system(size: 11, weight: .regular, design: .monospaced)
        public static let monoLarge: Font = .system(size: 20, weight: .bold, design: .monospaced)
        public static let monoDigits: Font = .system(size: 44, weight: .bold, design: .monospaced)
        public static let label: Font = .system(size: 11, weight: .semibold, design: .default)
    }
}

extension Color {
    /// Parses `"#RRGGBB"` or `"RRGGBB"` into a `Color`. Returns `nil` for malformed input.
    public init?(hex: String) {
        var value = hex
        if value.hasPrefix("#") { value.removeFirst() }
        guard value.count == 6, let rgb = UInt64(value, radix: 16) else { return nil }
        self.init(
            red: Double((rgb >> 16) & 0xFF) / 255.0,
            green: Double((rgb >> 8) & 0xFF) / 255.0,
            blue: Double(rgb & 0xFF) / 255.0
        )
    }
}
