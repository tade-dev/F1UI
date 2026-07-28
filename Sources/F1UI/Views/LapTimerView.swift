import SwiftUI

public struct LapTimerView: View {
    public let currentLapTime: TimeInterval
    public let lapNumber: Int
    public let bestLapTime: TimeInterval?

    public init(
        currentLapTime: TimeInterval,
        lapNumber: Int,
        bestLapTime: TimeInterval? = nil
    ) {
        self.currentLapTime = currentLapTime
        self.lapNumber = lapNumber
        self.bestLapTime = bestLapTime
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: F1Tokens.Spacing.xs) {
            HStack {
                Text("LAP")
                    .font(F1Tokens.Fonts.label)
                    .foregroundColor(F1Tokens.Colors.textSecondary)
                Text("\(lapNumber)")
                    .font(F1Tokens.Fonts.mono)
                    .foregroundColor(F1Tokens.Colors.neonCyan)
                    .monospacedDigit()
                Spacer()
            }
            Text(Self.format(currentLapTime))
                .font(F1Tokens.Fonts.monoDigits)
                .foregroundColor(F1Tokens.Colors.textPrimary)
                .monospacedDigit()
                .contentTransition(.numericText())

            if let bestLapTime {
                HStack(spacing: F1Tokens.Spacing.xs) {
                    Text("BEST")
                        .font(F1Tokens.Fonts.label)
                        .foregroundColor(F1Tokens.Colors.textSecondary)
                    Text(Self.format(bestLapTime))
                        .font(F1Tokens.Fonts.mono)
                        .foregroundColor(F1Tokens.Colors.purpleSector)
                        .monospacedDigit()
                }
            }
        }
        .padding(F1Tokens.Spacing.l)
        .background(
            RoundedRectangle(cornerRadius: F1Tokens.Radii.l)
                .fill(F1Tokens.Colors.abyss)
                .overlay(
                    RoundedRectangle(cornerRadius: F1Tokens.Radii.l)
                        .stroke(F1Tokens.Colors.separator, lineWidth: 1)
                )
        )
        .animation(F1Tokens.Animations.standardSpring, value: currentLapTime)
    }

    /// Formats a duration as `M:SS.mmm`.
    public static func format(_ time: TimeInterval) -> String {
        let clamped = max(0, time)
        let minutes = Int(clamped) / 60
        let seconds = Int(clamped) % 60
        let millis = Int((clamped - floor(clamped)) * 1000)
        return String(format: "%d:%02d.%03d", minutes, seconds, millis)
    }
}
