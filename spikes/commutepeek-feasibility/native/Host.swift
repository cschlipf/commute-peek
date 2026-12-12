import SwiftUI
import MapKit
import CoreLocation
import WidgetKit
import Combine

private struct CurrentOriginUnavailable: Error {}

@MainActor final class Producer: ObservableObject {
    @Published var snapshot: Snapshot?
    @Published private(set) var resultJourneys: [String: CapturedJourney] = [:]
    @Published var diagnostic = "Enter a destination, then Refresh. Blank origins use current location."
    @Published var carOrigin = "" { didSet { if carOrigin != oldValue { invalidate(.car) } } }
    @Published var transitOrigin = "" { didSet { if transitOrigin != oldValue { invalidate(.transit) } } }
    @Published var destination = "" { didSet { if destination != oldValue { invalidate(.car); invalidate(.transit) } } }
    @Published var busy = false
    private var configured = false
    private var timer: Timer?
    private var throttled = false
    private var comparisons: [Mode: OriginComparison] = [:]
    private var revisions: [Mode: Int] = [:]
    private func invalidate(_ mode: Mode) {
        revisions[mode, default: 0] += 1
        comparisons[mode] = OriginComparison()
        if var value = snapshot,
           let index = value.entries.firstIndex(where: { $0.mode == mode }),
           value.entries[index].trend != nil {
            value.entries[index].trend = nil
            snapshot = value
            do {
                try SnapshotStore().write(value)
                WidgetCenter.shared.reloadAllTimelines()
            } catch {
                diagnostic = "Comparison reset locally; shared snapshot update failed: \(error.localizedDescription)"
            }
        }
    }
    init() {
        do { snapshot = try SnapshotStore().read(); diagnostic = "Loaded shared snapshot; refresh to bind Maps origins" }
        catch { diagnostic = error.localizedDescription }
        timer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            Task { @MainActor in await self?.refresh(explicit: false) }
        }
    }
    func resolve(_ address: String) async throws -> MKMapItem {
        guard let request = MKGeocodingRequest(addressString: address) else { throw URLError(.badURL) }
        let values = try await request.mapItems
        guard values.count == 1, let item = values.first else { throw NSError(domain: "Ambiguous address", code: values.count) }
        return item
    }
    func refresh(explicit: Bool = true) async {
        guard !busy, !throttled, !destination.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, explicit || configured else { return }
        if explicit { configured = true }
        let inputs: [Mode: String] = [.car: carOrigin, .transit: transitOrigin]
        let targetText = destination
        let capturedRevisions = revisions
        busy = true
        defer { busy = false }
        var entries: [Estimate] = []
        var journeys: [String: CapturedJourney] = [:]
        do {
            let store = try SnapshotStore()
            let origins = await selectOrigins(inputs, explicit: explicit) { explicit in
                await OneShotLocation().locate(explicit: explicit)
            }
            // Resolve shared destination lazily, so failed location entries need no MapKit call.
            var target: MKMapItem?
            for mode in [Mode.car, .transit] {
                let requested = Date()
                var entry = Estimate(id: "home-k15t-\(mode.rawValue)", label: "Origin → K15t (\(mode.rawValue))", mode: mode, requestedAt: requested)
                let origin = origins[mode] ?? .unavailable
                if let originText = origin.mapsOrigin {
                    journeys[entry.id] = CapturedJourney(origin: originText, destination: targetText, mode: mode)
                    if throttled { entry.error = "Requests stopped after throttling; relaunch to retry" }
                    else {
                        do {
                            let source: MKMapItem
                            switch origin {
                            case .current(let fix): source = MKMapItem(location: CLLocation(latitude: fix.latitude, longitude: fix.longitude), address: nil)
                            case .fixed(let text): source = try await resolve(text)
                            case .unavailable: throw URLError(.unknown)
                            }
                            if target == nil { target = try await resolve(targetText) }
                            let request = MKDirections.Request()
                            request.source = source; request.destination = target
                            request.transportType = mode == .car ? .automobile : .transit
                            request.departureDate = requested
                            // Geocoding or the preceding mode's ETA may have aged the captured fix.
                            // Recheck immediately before the provider call; never route an expired fix.
                            if case .current(let fix) = origin, !fix.isValid(at: Date()) {
                                throw CurrentOriginUnavailable()
                            }
                            let eta = try await MKDirections(request: request).calculateETA()
                            guard eta.transportType == request.transportType else { throw NSError(domain: "Unexpected transport mode", code: 1) }
                            entry.arrival = eta.expectedArrivalDate; entry.travelSeconds = eta.expectedTravelTime
                            if mode == .transit { entry.departure = eta.expectedDepartureDate }
                        } catch is CurrentOriginUnavailable {
                            entry.error = "Set an origin or enable location access"
                            journeys.removeValue(forKey: entry.id)
                        } catch {
                            let e = error as NSError
                            entry.error = "\(e.domain) (\(e.code))"
                            if e.domain == MKErrorDomain && e.code == MKError.loadingThrottled.rawValue { throttled = true }
                        }
                    }
                } else { entry.error = "Set an origin or enable location access" }
                if revisions[mode, default: 0] == capturedRevisions[mode, default: 0] {
                    var comparison = comparisons[mode] ?? OriginComparison()
                    entry.trend = comparison.record(entry, origin: origin, destination: targetText, now: Date())
                    comparisons[mode] = comparison
                }
                entries.append(entry)
            }
            // Later awaits cannot restore an arrow invalidated by an edit (including edit-and-revert).
            for index in entries.indices where revisions[entries[index].mode, default: 0] != capturedRevisions[entries[index].mode, default: 0] { entries[index].trend = nil }
            let value = Snapshot(writtenAt: Date(), entries: entries)
            try store.write(value); resultJourneys = journeys; snapshot = value
            WidgetCenter.shared.reloadAllTimelines()
            diagnostic = throttled ? "Throttled; automatic requests stopped" : "Shared latest snapshot replaced"
        } catch {
            comparisons.removeAll(); resultJourneys.removeAll()
            diagnostic = error.localizedDescription
            let now = Date()
            let failed = Snapshot(writtenAt: now, entries: [Mode.car, .transit].map {
                Estimate(id: "home-k15t-\($0.rawValue)", label: "Origin → K15t (\($0.rawValue))", mode: $0, requestedAt: now, error: error.localizedDescription)
            })
            snapshot = failed
            if let store = try? SnapshotStore() {
                do { try store.write(failed); WidgetCenter.shared.reloadAllTimelines() }
                catch { diagnostic += "; snapshot write failed: \(error.localizedDescription)" }
            }
        }
    }
}
struct HostView: View {
    @ObservedObject var producer: Producer
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("CommutePeek — feasibility spike").font(.headline)
            TextField("Car fixed origin (blank = current location; not saved)", text: $producer.carOrigin)
            TextField("Transit fixed origin (blank = current location; not saved)", text: $producer.transitOrigin)
            TextField("K15t destination (not saved)", text: $producer.destination)
            Text("Refresh may request location access for blank origins. Timer never requests unknown permission.").font(.caption)
            TimelineView(.periodic(from: .now, by: 30)) { context in
                ForEach(producer.snapshot?.entries ?? []) { entry in
                    VStack(alignment: .leading) {
                        Text(entry.label)
                        Text(entry.display(at: context.date))
                        if let departure = entry.departureDisplay(at: context.date) { Text(departure).font(.caption) }
                        Text("Requested \(entry.requestedAt.formatted()) · age \(Int(max(0, context.date.timeIntervalSince(entry.requestedAt)))) s").font(.caption)
                        if let journey = producer.resultJourneys[entry.id] {
                            Link("Open Maps (\(entry.mode.rawValue))", destination: journey.url)
                        }
                    }
                }
            }
            Text(producer.diagnostic).font(.caption).textSelection(.enabled)
            Text("Refresh requested every five minutes while awake; widget scheduling is controlled by macOS.").font(.caption)
            HStack {
                Button("Refresh") { Task { await producer.refresh() } }.disabled(producer.busy)
                Button("Quit") { NSApplication.shared.terminate(nil) }
            }
        }.padding().frame(width: 440)
    }
}
@main struct CommutePeekHost: App {
    @StateObject private var producer = Producer()
    init() {
        // Explicit diagnostic modes for this disposable spike; never queried from MapKit.
        let arguments = CommandLine.arguments
        if arguments.contains("--fixture-stale") || arguments.contains("--fixture-unavailable") || arguments.contains("--fixture-aging") || arguments.contains("--fixture-five") {
            let unavailable = arguments.contains("--fixture-unavailable")
            let aging = arguments.contains("--fixture-aging")
            let now = Date()
            let requested = unavailable ? now : now.addingTimeInterval(aging ? -480 : -601)
            let entries = [Mode.car, .transit].map {
                Estimate(id: "fixture-\($0.rawValue)", label: "SYNTHETIC \(aging ? "aging " : "")test (\($0.rawValue))",
                         mode: $0, requestedAt: requested,
                         arrival: unavailable ? nil : requested.addingTimeInterval(1800),
                         travelSeconds: unavailable ? nil : 1800,
                         error: unavailable ? "SYNTHETIC service unavailable" : nil)
            }
            do {
                try SnapshotStore().write(arguments.contains("--fixture-five") ? capacityFixture(now: now) : Snapshot(writtenAt: now, entries: entries))
                WidgetCenter.shared.reloadAllTimelines()
                print("Wrote labelled synthetic \(arguments.contains("--fixture-five") ? "five-entry capacity" : (unavailable ? "unavailable" : (aging ? "aging" : "stale"))) test snapshot; no service calls")
                if aging { print("Expiry boundary: \(ISO8601DateFormatter().string(from: requested.addingTimeInterval(600)))") }
                // Allow the WidgetKit IPC to finish before ending this diagnostic process.
                // Configuration acknowledgement is not proof of desktop rendering.
                WidgetCenter.shared.getCurrentConfigurations { result in
                    switch result {
                    case .success(let widgets):
                        print("WidgetKit configurations acknowledged: \(widgets.filter { $0.kind == "CommuterSpike" }.count)")
                        exit(0)
                    case .failure(let error):
                        print("WidgetKit configuration query failed: \(error.localizedDescription)")
                        exit(2)
                    }
                }
                DispatchQueue.global().asyncAfter(deadline: .now() + 10) {
                    print("WidgetKit acknowledgement timed out; desktop refresh unverified")
                    exit(3)
                }
                dispatchMain()
            } catch { print("Fixture write failed: \(error.localizedDescription)"); exit(2) }
        }
        if arguments.contains("--diagnose-snapshot") {
            do {
                let value = try SnapshotStore().read()
                print("Snapshot entries: \(value.entries.count)")
                for entry in value.entries { print("\(entry.id): \(entry.display(at: .now))") }
                exit(0)
            } catch { print("Snapshot read failed: \(error.localizedDescription)"); exit(2) }
        }
        if CommandLine.arguments.contains("--diagnose-group") {
            do { _ = try SnapshotStore(); print("App Group URL resolved; cross-process read/write unverified") }
            catch { print(error.localizedDescription) }
            exit(0)
        }
    }
    var body: some Scene {
        WindowGroup("CommutePeek diagnostics") { HostView(producer: producer) }
        MenuBarExtra("CommutePeek", systemImage: "car") { HostView(producer: producer) }.menuBarExtraStyle(.window)
    }
}
