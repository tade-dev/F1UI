import XCTest
@testable import F1UI
import F1Core

@MainActor
final class DriverDeltaVMTests: XCTestCase {
    private func hamilton() -> Driver {
        Driver(id: "HAM", name: "Lewis Hamilton", carNumber: 44, teamColor: "#00D2BE")
    }

    func testInitialState() {
        let d = Delta(driverId: "HAM", timeDeltaSeconds: 1.234, isGaining: true)
        let vm = DriverDeltaVM(driver: hamilton(), delta: d, position: 3)
        XCTAssertEqual(vm.id, "HAM")
        XCTAssertEqual(vm.delta, d)
        XCTAssertEqual(vm.position, 3)
    }

    func testApplyDeltaUpdates() {
        let vm = DriverDeltaVM(
            driver: hamilton(),
            delta: Delta(driverId: "HAM", timeDeltaSeconds: 1.0, isGaining: false)
        )
        vm.apply(delta: Delta(driverId: "HAM", timeDeltaSeconds: 0.5, isGaining: true))
        XCTAssertEqual(vm.delta.timeDeltaSeconds, 0.5)
        XCTAssertTrue(vm.delta.isGaining)
    }

    func testApplyPositionUpdates() {
        let vm = DriverDeltaVM(
            driver: hamilton(),
            delta: Delta(driverId: "HAM", timeDeltaSeconds: 0, isGaining: false),
            position: 5
        )
        vm.apply(position: 2)
        XCTAssertEqual(vm.position, 2)
    }

    func testRowDataMirrorsCurrentState() {
        let vm = DriverDeltaVM(
            driver: hamilton(),
            delta: Delta(driverId: "HAM", timeDeltaSeconds: 1.0, isGaining: false),
            position: 4
        )
        vm.apply(delta: Delta(driverId: "HAM", timeDeltaSeconds: -0.2, isGaining: true))
        vm.apply(position: 1)
        let row = vm.rowData
        XCTAssertEqual(row.driver.id, "HAM")
        XCTAssertEqual(row.delta.timeDeltaSeconds, -0.2)
        XCTAssertEqual(row.position, 1)
    }
}
