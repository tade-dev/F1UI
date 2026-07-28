import SwiftUI
import F1Core

public struct DriverDeltaRow: View {
    public let data: DriverDeltaRowData

    public init(data: DriverDeltaRowData) {
        self.data = data
    }

    public var body: some View {
        HStack(spacing: F1Tokens.Spacing.m) {
            Text("\(data.position)")
                .font(F1Tokens.Fonts.monoLarge)
                .foregroundColor(F1Tokens.Colors.textTertiary)
                .frame(width: 28, alignment: .trailing)
                .monospacedDigit()

            RoundedRectangle(cornerRadius: F1Tokens.Radii.s)
                .fill(Color(hex: data.driver.teamColor) ?? F1Tokens.Colors.neonCyan)
                .frame(width: 4, height: 28)

            VStack(alignment: .leading, spacing: F1Tokens.Spacing.xxs) {
                Text(data.driver.name)
                    .font(F1Tokens.Fonts.mono)
                    .foregroundColor(F1Tokens.Colors.textPrimary)
                Text("#\(data.driver.carNumber)")
                    .font(F1Tokens.Fonts.monoSmall)
                    .foregroundColor(F1Tokens.Colors.textSecondary)
            }

            Spacer()

            HStack(spacing: F1Tokens.Spacing.xs) {
                if data.position != 1 {
                    Image(systemName: data.delta.isGaining ? "arrowtriangle.up.fill" : "arrowtriangle.down.fill")
                        .font(.system(size: 9))
                        .foregroundColor(
                            data.delta.isGaining
                                ? F1Tokens.Colors.gainingGreen
                                : F1Tokens.Colors.losingRed
                        )
                }
                Text(formatDelta(data.delta.timeDeltaSeconds, isLeader: data.position == 1))
                    .font(F1Tokens.Fonts.mono)
                    .foregroundColor(
                        data.position == 1 ? F1Tokens.Colors.neonCyan : F1Tokens.Colors.textPrimary
                    )
                    .monospacedDigit()
                    .contentTransition(.numericText())
            }
        }
        .padding(.horizontal, F1Tokens.Spacing.m)
        .padding(.vertical, F1Tokens.Spacing.s)
        .background(
            RoundedRectangle(cornerRadius: F1Tokens.Radii.m)
                .fill(F1Tokens.Colors.abyss.opacity(0.85))
                .overlay(
                    RoundedRectangle(cornerRadius: F1Tokens.Radii.m)
                        .stroke(F1Tokens.Colors.separator, lineWidth: 1)
                )
        )
    }

    private func formatDelta(_ delta: TimeInterval, isLeader: Bool) -> String {
        if isLeader { return "LEADER" }
        let sign = delta >= 0 ? "+" : "-"
        return String(format: "%@%.3f", sign, abs(delta))
    }
}
