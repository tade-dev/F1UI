import XCTest
@testable import F1UI
import F1Core

@MainActor
final class TimingTowerVMTests: XCTestCase {
    private func driver(_ id: String, number: Int = 1) -> Driver {
        Driver(id: id, name: id, carNumber: number, teamColor: "#FFFFFF")
    }

    func testInitialStateIsEmpty() {
        let vm = TimingTowerVM()
        XCTAssertEqual(vm.rows.count, 0)
    }

    func testUpdateSortsByDeltaAscending() {
        let vm = TimingTowerVM()
        let drivers = [driver("HAM"), driver("VER"), driver("LEC")]
        let deltas = [
            Delta(driverId: "HAM", timeDeltaSeconds: 2.5, isGaining: false),
            Delta(driverId: "VER", timeDeltaSeconds: 0.0, isGaining: false),
            Delta(driverId: "LEC", timeDeltaSeconds: 1.1, isGaining: true)
        ]
        vm.update(drivers: drivers, deltas: deltas)

        XCTAssertEqual(vm.rows.map(\.driver.id), ["VER", "LEC", "HAM"])
        XCTAssertEqual(vm.rows.map(\.position), [1, 2, 3])
    }

    func testReorderingChangesPositions() {
        let vm = TimingTowerVM()
        let drivers = [driver("HAM"), driver("VER")]
        vm.update(drivers: drivers, deltas: [
            Delta(driverId: "HAM", timeDeltaSeconds: 0.0, isGaining: false),
            Delta(driverId: "VER", timeDeltaSeconds: 1.5, isGaining: false)
        ])
        XCTAssertEqual(vm.rows.map(\.driver.id), ["HAM", "VER"])

        vm.update(drivers: drivers, deltas: [
            Delta(driverId: "HAM", timeDeltaSeconds: 2.0, isGaining: false),
            Delta(driverId: "VER", timeDeltaSeconds: 0.0, isGaining: true)
        ])
        XCTAssertEqual(vm.rows.map(\.driver.id), ["VER", "HAM"])
        XCTAssertEqual(vm.rows.map(\.position), [1, 2])
    }

    func testUpdateSkipsDeltasWithoutMatchingDriver() {
        let vm = TimingTowerVM()
        vm.update(drivers: [driver("HAM")], deltas: [
            Delta(driverId: "HAM", timeDeltaSeconds: 0, isGaining: false),
            Delta(driverId: "PHANTOM", timeDeltaSeconds: 1, isGaining: false)
        ])
        XCTAssertEqual(vm.rows.count, 1)
        XCTAssertEqual(vm.rows.first?.driver.id, "HAM")
    }

    func testClearEmptiesRows() {
        let vm = TimingTowerVM()
        vm.update(drivers: [driver("HAM")], deltas: [
            Delta(driverId: "HAM", timeDeltaSeconds: 0, isGaining: false)
        ])
        vm.clear()
        XCTAssertTrue(vm.rows.isEmpty)
    }

    func testRowDataIdentityStableAcrossUpdates() {
        let vm = TimingTowerVM()
        let drivers = [driver("HAM"), driver("VER")]
        vm.update(drivers: drivers, deltas: [
            Delta(driverId: "HAM", timeDeltaSeconds: 0, isGaining: false),
            Delta(driverId: "VER", timeDeltaSeconds: 1, isGaining: false)
        ])
        let firstIds = vm.rows.map(\.id)
        vm.update(drivers: drivers, deltas: [
            Delta(driverId: "HAM", timeDeltaSeconds: 5, isGaining: false),
            Delta(driverId: "VER", timeDeltaSeconds: 0, isGaining: true)
        ])
        let secondIds = vm.rows.map(\.id)
        XCTAssertEqual(Set(firstIds), Set(secondIds), "Identifier set should remain constant across reorderings")
    }
}
