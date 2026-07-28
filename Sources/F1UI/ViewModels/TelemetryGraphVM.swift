import Foundation
import Combine
import F1Core

/// Publishes telemetry point arrays for graph rendering with an upper bound on
/// update frequency (default 30 Hz). Two modes:
/// - Poll: call `start(source:)` to poll a closure on the main queue at `updateHz`.
/// - Push: call `submit(_:)` — the VM coalesces rapid pushes and publishes at most `updateHz` per second.
public final class TelemetryGraphVM: ObservableObject {
    @Published public private(set) var points: [TelemetryPoint] = []

    public let updateHz: Double
    public var updateInterval: TimeInterval { 1.0 / updateHz }

    private var timerSource: DispatchSourceTimer?
    private var pollSource: (() -> [TelemetryPoint])?

    private var pendingPoints: [TelemetryPoint]?
    private var lastPublish: DispatchTime?
    private var throttleWorkItem: DispatchWorkItem?

    public init(updateHz: Double = 30) {
        precondition(updateHz > 0, "updateHz must be positive")
        self.updateHz = updateHz
    }

    // MARK: - Polling mode

    public func start(source: @escaping () -> [TelemetryPoint]) {
        stop()
        pollSource = source
        let intervalMs = max(1, Int((1000.0 / updateHz).rounded()))
        let timer = DispatchSource.makeTimerSource(queue: .main)
        timer.schedule(
            deadline: .now() + .milliseconds(intervalMs),
            repeating: .milliseconds(intervalMs)
        )
        timer.setEventHandler { [weak self] in
            self?.pollTick()
        }
        timer.resume()
        timerSource = timer
    }

    public func stop() {
        timerSource?.cancel()
        timerSource = nil
        pollSource = nil
        throttleWorkItem?.cancel()
        throttleWorkItem = nil
        pendingPoints = nil
    }

    private func pollTick() {
        guard let pollSource else { return }
        let latest = pollSource()
        if latest != points {
            points = latest
        }
    }

    // MARK: - Push mode with throttling

    /// Submit new points. If the last publish was within `updateInterval`, the
    /// update is coalesced and applied when the throttle window elapses.
    public func submit(_ newPoints: [TelemetryPoint]) {
        pendingPoints = newPoints
        let intervalNanos = UInt64(updateInterval * 1_000_000_000)
        let elapsedNanos: UInt64
        if let last = lastPublish {
            elapsedNanos = DispatchTime.now().uptimeNanoseconds &- last.uptimeNanoseconds
        } else {
            elapsedNanos = intervalNanos // never published → flush immediately
        }
        if elapsedNanos >= intervalNanos {
            flush()
        } else if throttleWorkItem == nil {
            let delayNanos = intervalNanos - elapsedNanos
            let work = DispatchWorkItem { [weak self] in
                self?.flush()
            }
            throttleWorkItem = work
            DispatchQueue.main.asyncAfter(
                deadline: .now() + .nanoseconds(Int(delayNanos)),
                execute: work
            )
        }
    }

    private func flush() {
        throttleWorkItem = nil
        guard let next = pendingPoints else { return }
        pendingPoints = nil
        lastPublish = .now()
        if next != points {
            points = next
        }
    }

    /// Bypass throttling — useful for tests and direct injection.
    public func setPoints(_ points: [TelemetryPoint]) {
        pendingPoints = nil
        throttleWorkItem?.cancel()
        throttleWorkItem = nil
        lastPublish = .now()
        self.points = points
    }

    deinit {
        timerSource?.cancel()
        throttleWorkItem?.cancel()
    }
}
