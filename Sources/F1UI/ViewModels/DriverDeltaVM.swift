import Foundation
import Combine
import F1Core

public struct DriverDeltaRowData: Identifiable, Equatable, Hashable {
    public var id: Driver.ID { driver.id }
    public let driver: Driver
    public let delta: Delta
    public let position: Int

    public init(driver: Driver, delta: Delta, position: Int) {
        self.driver = driver
        self.delta = delta
        self.position = position
    }
}

@MainActor
public final class DriverDeltaVM: ObservableObject, Identifiable {
    public nonisolated let id: Driver.ID

    @Published public private(set) var driver: Driver
    @Published public private(set) var delta: Delta
    @Published public private(set) var position: Int

    public init(driver: Driver, delta: Delta, position: Int = 0) {
        self.id = driver.id
        self.driver = driver
        self.delta = delta
        self.position = position
    }

    public func apply(delta: Delta) {
        precondition(delta.driverId == driver.id, "Delta driverId must match VM driver")
        self.delta = delta
    }

    public func apply(position: Int) {
        self.position = position
    }

    public var rowData: DriverDeltaRowData {
        DriverDeltaRowData(driver: driver, delta: delta, position: position)
    }
}
