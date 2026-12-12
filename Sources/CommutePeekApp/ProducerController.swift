import AppKit
import CommutePeekModel

/// App lifetime owner, independent of route-management windows.
@MainActor final class ProducerController: NSObject, NSApplicationDelegate {
    let store = RouteStore()
    let location = CurrentLocationProvider()
    private(set) var producer: EstimateProducer!
    private var timer: Timer?
    private var observer: UUID?
    private var wakeObserver: NSObjectProtocol?
    func applicationDidFinishLaunching(_ notification: Notification) {
        producer = EstimateProducer(provider: AppleEstimateProvider(), location: location, publisher: FileResultSnapshots())
        producer.configure(store.isLoaded ? store.routes : [])
        observer = store.observe { [weak self] change in
            guard let self else { return }
            producer.configure(store.routes)
            if case .reordered = change { return }
            if case .updated(let old, let new) = change, old.hasSameJourney(as: new) { return }
            producer.requestRefresh()
        }
        NotificationCenter.default.addObserver(self, selector: #selector(authorizeLocation), name: .currentOriginChosen, object: nil)
        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.producer.configure(self.store.isLoaded ? self.store.routes : [])
                self.producer.requestRefresh()
            }
        }
        timer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.producer.configure(self.store.isLoaded ? self.store.routes : [])
                self.producer.requestRefresh()
            }
        }
        producer.requestRefresh()
    }
    @objc private func authorizeLocation() { location.authorize() }
    func applicationWillTerminate(_ notification: Notification) {
        timer?.invalidate(); timer = nil
        if let wakeObserver { NSWorkspace.shared.notificationCenter.removeObserver(wakeObserver) }
        if let observer { store.removeObserver(observer) }
        NotificationCenter.default.removeObserver(self)
        producer?.shutdown()
    }
}
extension Notification.Name { static let currentOriginChosen = Notification.Name("CommutePeek.currentOriginChosen") }
