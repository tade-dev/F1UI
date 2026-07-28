import SwiftUI
import Charts
import F1Core

public struct TelemetryGraphView: View {
    @ObservedObject var viewModel: TelemetryGraphVM
    public let yDomain: ClosedRange<Double>
    public let title: String?

    public init(
        viewModel: TelemetryGraphVM,
        yDomain: ClosedRange<Double> = 0...370,
        title: String? = nil
    ) {
        self.viewModel = viewModel
        self.yDomain = yDomain
        self.title = title
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: F1Tokens.Spacing.s) {
            if let title {
                Text(title)
                    .font(F1Tokens.Fonts.label)
                    .foregroundColor(F1Tokens.Colors.textSecondary)
                    .textCase(.uppercase)
            }
            Chart {
                ForEach(viewModel.points, id: \.timestamp) { point in
                    LineMark(
                        x: .value("Time", point.timestamp),
                        y: .value("Speed", point.speed)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(F1Tokens.Colors.neonCyan)

                    AreaMark(
                        x: .value("Time", point.timestamp),
                        y: .value("Speed", point.speed)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                F1Tokens.Colors.neonCyan.opacity(0.35),
                                F1Tokens.Colors.neonCyan.opacity(0.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
            }
            .chartYScale(domain: yDomain)
            .chartXAxis(.hidden)
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisGridLine().foregroundStyle(F1Tokens.Colors.separator)
                    AxisValueLabel()
                        .foregroundStyle(F1Tokens.Colors.textSecondary)
                }
            }
            .animation(F1Tokens.Animations.quickSpring, value: viewModel.points.count)
        }
        .padding(F1Tokens.Spacing.m)
        .background(
            RoundedRectangle(cornerRadius: F1Tokens.Radii.l)
                .fill(F1Tokens.Colors.abyss)
        )
    }
}
