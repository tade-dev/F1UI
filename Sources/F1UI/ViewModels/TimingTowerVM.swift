import Foundation
import Combine
import F1Core

@MainActor
public final class TimingTowerVM: ObservableObject {
    @Published public private(set) var rows: [DriverDeltaRowData] = []

    public init(initialRows: [DriverDeltaRowData] = []) {
        self.rows = initialRows
    }

    /// Replace tower state with the given drivers + deltas, sorted ascending by delta.
    /// The driver with `timeDeltaSeconds == 0` (leader) appears at position 1.
    public func update(drivers: [Driver], deltas: [Delta]) {
        let driversById = Dictionary(uniqueKeysWithValues: drivers.map { ($0.id, $0) })
        let sorted = deltas.sorted { $0.timeDeltaSeconds < $1.timeDeltaSeconds }
        var newRows: [DriverDeltaRowData] = []
        newRows.reserveCapacity(sorted.count)
        for (index, delta) in sorted.enumerated() {
            guard let driver = driversById[delta.driverId] else { continue }
            newRows.append(
                DriverDeltaRowData(driver: driver, delta: delta, position: index + 1)
            )
        }
        rows = newRows
    }

    public func clear() {
        rows = []
    }
}
