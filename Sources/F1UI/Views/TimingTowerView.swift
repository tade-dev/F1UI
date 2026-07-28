import SwiftUI
import F1Core

public struct TimingTowerView: View {
    @ObservedObject var viewModel: TimingTowerVM

    public init(viewModel: TimingTowerVM) {
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(spacing: F1Tokens.Spacing.xs) {
            ForEach(viewModel.rows) { row in
                DriverDeltaRow(data: row)
                    .transition(
                        .asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        )
                    )
            }
        }
        .padding(F1Tokens.Spacing.m)
        .background(F1Tokens.Colors.abyss)
        .animation(F1Tokens.Animations.reorderSpring, value: viewModel.rows)
    }
}
