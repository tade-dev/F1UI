import XCTest
@testable import F1UI
import F1Core

final class TelemetryGraphVMTests: XCTestCase {
    private func point(t: TimeInterval, speed: Double = 250) -> TelemetryPoint {
        TelemetryPoint(
            timestamp: t,
            speed: speed,
            throttle: 0.75,
            brake: 0,
            gear: 6,
            drsActive: false
        )
    }

    func testInitialStateIsEmpty() {
        let vm = TelemetryGraphVM(updateHz: 30)
        XCTAssertEqual(vm.points, [])
        XCTAssertEqual(vm.updateHz, 30)
        XCTAssertEqual(vm.updateInterval, 1.0 / 30.0, accuracy: 1e-9)
    }

    func testUpdateIntervalReflectsHz() {
        XCTAssertEqual(TelemetryGraphVM(updateHz: 60).updateInterval, 1.0 / 60.0, accuracy: 1e-9)
        XCTAssertEqual(TelemetryGraphVM(updateHz: 10).updateInterval, 1.0 / 10.0, accuracy: 1e-9)
    }

    func testSetPointsBypassesThrottleAndPublishesImmediately() {
        let vm = TelemetryGraphVM(updateHz: 30)
        let pts = [point(t: 1), point(t: 2), point(t: 3)]
        vm.setPoints(pts)
        XCTAssertEqual(vm.points, pts)
    }

    func testSubmitPublishesFirstEmissionImmediately() {
        // First submit has no prior publish, so it flushes immediately.
        let vm = TelemetryGraphVM(updateHz: 30)
        let pts = [point(t: 1)]
        vm.submit(pts)
        XCTAssertEqual(vm.points, pts)
    }

    func testSubmitCoalescesRapidUpdatesWithinWindow() {
        // Use a slow update rate so we can observe the coalescing window.
        let vm = TelemetryGraphVM(updateHz: 2) // 500ms window
        vm.submit([point(t: 1)]) // flushes immediately
        XCTAssertEqual(vm.points, [point(t: 1)])

        // Now submit twice within the window: only the second value should
        // eventually appear, and the intermediate one should be dropped.
        vm.submit([point(t: 2)])
        vm.submit([point(t: 3)])

        // Immediately after: still shows the first-flushed value.
        XCTAssertEqual(vm.points, [point(t: 1)])

        // Wait for the throttle window to elapse (a bit more than 500ms).
        let exp = expectation(description: "throttled flush")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            exp.fulfill()
        }
        wait(for: [exp], timeout: 2.0)

        XCTAssertEqual(vm.points, [point(t: 3)])
    }

    func testStartPollingUpdatesFromSource() {
        let vm = TelemetryGraphVM(updateHz: 60)
        var counter = 0
        vm.start(source: {
            counter += 1
            return [self.point(t: TimeInterval(counter))]
        })

        let exp = expectation(description: "polled at least twice")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            exp.fulfill()
        }
        wait(for: [exp], timeout: 1.0)

        vm.stop()
        XCTAssertGreaterThanOrEqual(counter, 2, "Poll source should have fired multiple times")
        XCTAssertFalse(vm.points.isEmpty)
    }

    func testStopHaltsPolling() {
        let vm = TelemetryGraphVM(updateHz: 60)
        var counter = 0
        vm.start(source: {
            counter += 1
            return []
        })
        // Let it tick briefly then stop.
        let started = expectation(description: "started")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            vm.stop()
            started.fulfill()
        }
        wait(for: [started], timeout: 1.0)

        let snapshot = counter
        let exp = expectation(description: "no more ticks")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            exp.fulfill()
        }
        wait(for: [exp], timeout: 1.0)
        XCTAssertEqual(counter, snapshot, "Counter should not advance after stop()")
    }
}
