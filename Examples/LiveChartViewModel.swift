import Foundation
import Combine

@MainActor
final class LiveChartViewModel: ObservableObject {
    @Published private(set) var values: [Double]
    @Published private(set) var isRunning = false

    private var timer: AnyCancellable?
    private let maximumPoints: Int
    private let interval: TimeInterval

    init(initialValues: [Double] = [18, 22, 20, 27, 24, 31], maximumPoints: Int = 24, interval: TimeInterval = 0.8) {
        self.values = initialValues
        self.maximumPoints = max(2, maximumPoints)
        self.interval = max(0.1, interval)
    }

    deinit {
        timer?.cancel()
    }

    func start() {
        guard timer == nil else { return }
        isRunning = true
        timer = Timer.publish(every: interval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.appendSample() }
    }

    func stop() {
        timer?.cancel()
        timer = nil
        isRunning = false
    }

    func reset(to newValues: [Double] = [18, 22, 20, 27, 24, 31]) {
        values = Array(newValues.suffix(maximumPoints))
    }

    private func appendSample() {
        let previous = values.last ?? 20
        let next = max(0, previous * 0.72 + Double.random(in: 17...25))
        values.append(next)
        if values.count > maximumPoints {
            values.removeFirst(values.count - maximumPoints)
        }
    }
}
