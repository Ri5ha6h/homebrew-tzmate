import Combine
import Foundation

final class ClockService {
    private let tickSubject = PassthroughSubject<Date, Never>()
    private var timer: Timer?

    var tickPublisher: AnyPublisher<Date, Never> {
        tickSubject.eraseToAnyPublisher()
    }

    func start() {
        stop()
        tickSubject.send(Date())

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tickSubject.send(Date())
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }
}
