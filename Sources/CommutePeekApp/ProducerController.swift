import AppKit
import CommutePeekModel
import Observation
import WidgetKit
import SwiftUI

/// App lifetime owner, independent of route-management windows.
@MainActor @Observable final class ProducerController: NSObject, NSApplicationDelegate {
    let store: RouteStore
    let menuSelection: MenuRouteSelection
    override convenience init() { self.init(store: RouteStore(), menuSelection: MenuRouteSelection()) }
    init(store: RouteStore, menuSelection: MenuRouteSelection, producer: EstimateProducer? = nil, shared: SharedContainer? = nil) {
        self.store = store; self.menuSelection = menuSelection; self.producer = producer; self.shared = shared
        super.init()
    }
    let location = CurrentLocationProvider()
    private(set) var producer: EstimateProducer!
    var evaluationDate = Date()
    private var displayTimer: Timer?
    var sharingError: String?
    var handoffError: String?
    private var shared: SharedContainer?
    private var routesWindow: NSWindow?
    private var timer: Timer?
    private var observer: UUID?
    private var wakeObserver: NSObjectProtocol?
    func applicationDidFinishLaunching(_ notification: Notification) {
        if store.isLoaded { menuSelection.reconcile(store.routes.map(\.id)) }
        let publisher: any SnapshotPublishing
        do {
            let container = try SharedContainer(); shared = container
            try container.writeConfiguration(store.isLoaded ? store.routes : [])
            publisher = FileResultSnapshots(url: container.resultsURL)
        } catch {
            sharingError = error.localizedDescription
            publisher = UnavailablePublisher()
        }
        producer = EstimateProducer(provider: AppleEstimateProvider(), location: location, publisher: publisher)
        producer.didPublish = {
            WidgetCenter.shared.reloadTimelines(ofKind: "CommutePeekSmall")
            WidgetCenter.shared.reloadTimelines(ofKind: "CommutePeekMedium")
        }
        producer.configure(store.isLoaded ? store.routes : [])
        observer = store.observe { [weak self] change in
            guard let self else { return }
            synchronizeRoutes()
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
        displayTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.evaluationDate = Date() }
        }
        producer.requestRefresh()
    }
    /// Loading is not a committed edit; explicitly synchronize only after a successful retry.
    func reloadRoutes() {
        store.load()
        guard store.isLoaded else { return }
        synchronizeRoutes()
        producer?.requestRefresh()
    }
    private func synchronizeRoutes() {
        menuSelection.reconcile(store.routes.map(\.id))
        do {
            try shared?.writeConfiguration(store.routes)
            if shared != nil { sharingError = nil }
        } catch { sharingError = error.localizedDescription }
        producer?.configure(store.routes)
    }
    func glance(at now: Date) -> GlancePresentation? {
        guard let id = menuSelection.routeID else { return nil }
        return glance(routeID: id, at: now)
    }
    func selectMenuRoute(_ id: RouteID) { menuSelection.select(id, in: store.routes.map(\.id)) }
    func glance(routeID: RouteID, at now: Date) -> GlancePresentation? {
        guard let route = store.routes.first(where: { $0.id == routeID }) else { return nil }
        guard let shared else { return GlancePresentation(route: route, snapshot: nil, at: now) }
        do {
            let glance = try shared.glance(routeID: route.id, at: now)
            guard glance?.route.comparisonVersion == route.comparisonVersion else {
                return GlancePresentation(route: route, snapshot: nil, at: now)
            }
            return glance
        }
        catch { return GlancePresentation(route: route, snapshot: nil, at: now) }
    }
    func refresh() { producer?.requestRefresh() }
    func handle(_ url: URL) {
        if url.scheme == "commutepeek", url.host == "routes" {
            showRoutes()
            return
        }
        guard let link = MapsHandoff(url: url), let journey = producer?.mapsJourney(for: link, at: Date()) else {
            handoffError = "This journey is no longer available. Refresh the route before opening Maps."
            let window = showRoutes()
            let alert = NSAlert()
            alert.messageText = "Journey unavailable"
            alert.informativeText = handoffError!
            alert.addButton(withTitle: "Refresh Routes")
            alert.addButton(withTitle: "Close")
            alert.buttons.first?.isEnabled = producer?.isRefreshing != true
            alert.beginSheetModal(for: window) { [weak self] response in
                if response == .alertFirstButtonReturn { self?.refresh() }
            }
            return
        }
        handoffError = nil; openMaps(journey)
    }
    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls { handle(url) }
    }
    @discardableResult private func showRoutes() -> NSWindow {
        let window: NSWindow
        if let existing = NSApplication.shared.windows.first(where: { $0.title == "Routes — CommutePeek" }) {
            window = existing
        } else if let routesWindow {
            window = routesWindow
        } else {
            window = NSWindow(contentViewController: NSHostingController(rootView: RoutesView(store: store, menuSelection: menuSelection, reload: { [weak self] in self?.reloadRoutes() })))
            window.title = "Routes — CommutePeek"
            window.setContentSize(NSSize(width: 640, height: 520))
            window.isReleasedWhenClosed = false
            routesWindow = window
        }
        window.makeKeyAndOrderFront(nil)
        NSApplication.shared.activate(ignoringOtherApps: true)
        return window
    }
    /// Signed, read-only owning-process inspection. Never constructs or purges a producer.
    static func diagnoseSharing() {
        var report: [String: Any] = ["producerStarted": false]
        do {
            let container = try SharedContainer()
            report["containerResolved"] = true
            do {
                let config = try container.readConfiguration()
                report["configurationReadable"] = true
                report["routeCount"] = config.routes.count
            } catch { report["configurationReadable"] = false }
            do {
                let snapshot = try JSONDecoder().decode(ResultSnapshot.self, from: Data(contentsOf: container.resultsURL))
                report["resultsReadable"] = true
                report["sessionPresent"] = true
                report["snapshotValid"] = snapshot.validated(session: snapshot.session, at: Date()) != nil
                report["resultRouteCount"] = snapshot.routes.count
                report["resultsExcludedFromBackup"] = try container.resultsURL.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup == true
            } catch { report["resultsReadable"] = false; report["sessionPresent"] = false }
        } catch { report["containerResolved"] = false }
        if let data = try? JSONSerialization.data(withJSONObject: report, options: [.sortedKeys]), let text = String(data: data, encoding: .utf8) { print(text) }
    }
    @objc private func authorizeLocation() { location.authorize() }
    func applicationWillTerminate(_ notification: Notification) {
        timer?.invalidate(); timer = nil
        displayTimer?.invalidate(); displayTimer = nil
        if let wakeObserver { NSWorkspace.shared.notificationCenter.removeObserver(wakeObserver) }
        if let observer { store.removeObserver(observer) }
        NotificationCenter.default.removeObserver(self)
        producer?.shutdown()
    }
}
extension Notification.Name { static let currentOriginChosen = Notification.Name("CommutePeek.currentOriginChosen") }

@MainActor private struct UnavailablePublisher: SnapshotPublishing {
    func publish(_ snapshot: ResultSnapshot) throws { throw SharedStorageError.unavailable }
    func purge() throws {}
}
