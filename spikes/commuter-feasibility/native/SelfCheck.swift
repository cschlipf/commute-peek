import Foundation
@main struct SelfCheck {
    static func main() async throws {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = SnapshotStore(fixtureDirectory: folder)
        let entries = (0..<5).map { Estimate(id: "fixture-\($0)", label: "SYNTHETIC fixture \($0)", mode: $0 % 2 == 0 ? .car : .transit, requestedAt: now, arrival: now.addingTimeInterval(1800), travelSeconds: 1200) }
        try store.write(Snapshot(writtenAt: now, entries: entries))
        let loaded = try store.read()
        precondition(loaded.entries.map(\.id) == entries.map(\.id))
        precondition(loaded.entries.map(\.mode) == entries.map(\.mode))
        precondition(entries[0].display(at: now).hasPrefix("30 min"))
        precondition(entries[0].display(at: now.addingTimeInterval(600)).hasPrefix("30 min"))
        precondition(entries[0].display(at: now.addingTimeInterval(601)).hasPrefix("Stale"))
        var later = entries[1]; later.requestedAt = now.addingTimeInterval(-45)
        let staggered = Snapshot(writtenAt: now, entries: [later, entries[0], entries[0]])
        let dates = expiryTimelineDates(for: staggered, now: now)
        precondition(dates == [now, now.addingTimeInterval(556), now.addingTimeInterval(601)])
        precondition(entries[0].display(at: dates[1]).hasPrefix("30 min"))
        precondition(later.display(at: dates[1]).hasPrefix("Stale"))
        precondition(later.display(at: dates[2]).hasPrefix("Stale"))
        var missing = entries[0]; missing.arrival = nil
        var failed = entries[0]; failed.error = "SYNTHETIC failure"
        var expired = entries[0]; expired.requestedAt = now.addingTimeInterval(-600.5)
        precondition(expiryTimelineDates(for: Snapshot(writtenAt: now, entries: [missing, failed, expired]), now: now) == [now])
        precondition(expiryTimelineDates(for: nil, now: now) == [now])
        var unavailable = entries[0]; unavailable.error = "SYNTHETIC offline failure"
        precondition(unavailable.display(at: now).hasPrefix("Unavailable"))
        try store.write(Snapshot(writtenAt: now, entries: [unavailable]))
        let replaced = try store.read()
        precondition(replaced.entries.count == 1)
        for mode in [Mode.car, .transit] {
            let url = mapsURL(origin: "SYNTHETIC origin & 1", destination: "SYNTHETIC destination ß", mode: mode)
            let query = URLComponents(url: url, resolvingAgainstBaseURL: false)!.queryItems!
            precondition(query.first { $0.name == "saddr" }!.value == "SYNTHETIC origin & 1")
            precondition(query.first { $0.name == "daddr" }!.value == "SYNTHETIC destination ß")
            precondition(query.first { $0.name == "dirflg" }!.value == mode.mapsValue)
        }
        let route = RouteIdentity(origin: "SYNTHETIC origin", destination: "SYNTHETIC A", mode: .car)
        func estimate(_ seconds: Double, _ date: Date) -> Estimate {
            Estimate(id: "check", label: "SYNTHETIC", mode: .car, requestedAt: date, arrival: date.addingTimeInterval(seconds))
        }
        func seeded(_ seconds: Double = 1800) -> TrendHistory {
            var history = TrendHistory()
            for i in 0..<5 {
                let date = now.addingTimeInterval(Double(i - 5) * 300)
                precondition(history.record(estimate(seconds, date), route: route, now: date) == nil)
            }
            return history
        }
        for (seconds, expected) in [(1920.0, Trend.stable), (1680, .stable), (1920.01, .increasing), (1679.99, .decreasing)] {
            var history = seeded()
            precondition(history.record(estimate(seconds, now), route: route, now: now) == expected)
            precondition(history.count(for: route) == 5)
        }
        var highMean = seeded(4000)
        precondition(highMean.record(estimate(4200, now), route: route, now: now) == .stable)
        var history = seeded()
        precondition(history.record(estimate(1950, now), route: route, now: now) == .increasing) // current excluded
        var invalid = estimate(1800, now); invalid.error = "SYNTHETIC"
        precondition(history.record(invalid, route: route, now: now) == nil && history.count(for: route) == 0)
        history = seeded()
        precondition(history.record(estimate(1800, now), route: route, now: now.addingTimeInterval(601)) == nil)
        history = seeded()
        precondition(history.record(estimate(1800, now.addingTimeInterval(301)), route: route, now: now.addingTimeInterval(301)) == nil)
        history = seeded(); history.reset()
        precondition(history.count(for: route) == 0)
        history = seeded()
        precondition(history.record(estimate(1800, now), route: RouteIdentity(origin: route.origin, destination: "B", mode: .car), now: now) == nil)
        precondition(history.record(estimate(1800, now), route: RouteIdentity(origin: route.origin, destination: route.destination, mode: .transit), now: now) == nil)
        // Five priors spaced at the maximum gap: oldest exceeds the 35-minute TTL.
        history = TrendHistory()
        for i in 0..<5 {
            let date = now.addingTimeInterval(Double(i - 5) * 600)
            _ = history.record(estimate(1800, date), route: route, now: date)
        }
        precondition(history.record(estimate(2000, now), route: route, now: now) == nil)
        var transit = estimate(1800, now); transit.mode = .transit; transit.departure = now.addingTimeInterval(90); transit.trend = .increasing
        precondition(transit.departureDisplay(at: now)!.hasPrefix("Leave at "))
        precondition(expiryTimelineDates(for: Snapshot(writtenAt: now, entries: [transit]), now: now) == [now, now.addingTimeInterval(91), now.addingTimeInterval(601)])
        precondition(transit.departureDisplay(at: now.addingTimeInterval(91)) == "Leave at unavailable")
        precondition(transit.departureDisplay(at: now.addingTimeInterval(601)) == nil)
        precondition(!transit.display(at: now.addingTimeInterval(601)).contains("↑"))
        transit.departure = now.addingTimeInterval(-1)
        precondition(transit.validDeparture(at: now) == nil)
        transit.departure = transit.arrival
        precondition(transit.validDeparture(at: now) == nil)
        transit.mode = .car
        precondition(transit.departureDisplay(at: now) == nil)
        let legacy = Data("{\"id\":\"old\",\"label\":\"SYNTHETIC old\",\"mode\":\"car\",\"requestedAt\":0}".utf8)
        let old = try JSONDecoder().decode(Estimate.self, from: legacy)
        precondition(old.departure == nil && old.trend == nil)
        let five = capacityFixture(now: now)
        try store.write(five)
        let capacity = try store.read()
        precondition(capacity.entries.count == 5 && Set(capacity.entries.map(\.id)).count == 5)
        precondition(capacity.entries[0].display(at: now).contains("↑"))
        precondition(capacity.entries[1].display(at: now).contains("↓"))
        precondition(capacity.entries[2].display(at: now).contains("→"))
        precondition(capacity.entries[3].departureDisplay(at: now) == "Leave at unavailable")
        precondition(capacity.entries[4].display(at: now).hasPrefix("Unavailable"))
        print("PASS: trend boundaries, five priors/current exclusion, warmup, stale/error/reset, route/mode isolation, gap/TTL, bounded history, legacy decoding, departure expiry, five-entry fixture")
        var calls = 0
        let fix = LocationFix(latitude: 48, longitude: 9, accuracy: 10, timestamp: now)
        precondition(fix.isValid(at: now))
        for invalidFix in [LocationFix(latitude: .nan, longitude: 9, accuracy: 10, timestamp: now),
                           LocationFix(latitude: 91, longitude: 9, accuracy: 10, timestamp: now),
                           LocationFix(latitude: 48, longitude: 181, accuracy: 10, timestamp: now),
                           LocationFix(latitude: 48, longitude: 9, accuracy: -1, timestamp: now),
                           LocationFix(latitude: 48, longitude: 9, accuracy: 1001, timestamp: now),
                           LocationFix(latitude: 48, longitude: 9, accuracy: 10, timestamp: now.addingTimeInterval(-121)),
                           LocationFix(latitude: 48, longitude: 9, accuracy: 10, timestamp: now.addingTimeInterval(6))] {
            precondition(!invalidFix.isValid(at: now))
        }
        let fixed = await selectOrigins([.car: "SYNTHETIC fixed A", .transit: "SYNTHETIC fixed B"], explicit: true, now: { now }) { _ in calls += 1; return nil }
        precondition(calls == 0 && fixed[.car] == .fixed("SYNTHETIC fixed A"))
        for explicit in [false, true] {
            let mixed = await selectOrigins([.car: "SYNTHETIC fixed", .transit: ""], explicit: explicit, now: { now }) { received in
                precondition(received == explicit); calls += 1; return nil
            }
            precondition(mixed[.car] == .fixed("SYNTHETIC fixed") && mixed[.transit] == .unavailable)
        }
        let before = calls
        let current = await selectOrigins([.car: "", .transit: "  "], explicit: false, now: { now }) { _ in calls += 1; return fix }
        precondition(calls == before + 1 && current[.car] == .current(fix) && current[.transit] == .current(fix))
        let captured = CapturedJourney(origin: current[.car]!.mapsOrigin!, destination: "SYNTHETIC destination", mode: .car)
        let query = URLComponents(url: captured.url, resolvingAgainstBaseURL: false)!.queryItems!
        precondition(query.first { $0.name == "saddr" }?.value == fix.mapsOrigin)
        precondition(locationAction(permission: .unknown, explicit: false, servicesEnabled: true) == .unavailable)
        precondition(locationAction(permission: .unknown, explicit: true, servicesEnabled: true) == .requestPermission)
        precondition(locationAction(permission: .allowed, explicit: false, servicesEnabled: true) == .requestFix)
        precondition(locationAction(permission: .denied, explicit: true, servicesEnabled: true) == .unavailable)
        precondition(locationAction(permission: .allowed, explicit: true, servicesEnabled: false) == .unavailable)
        var completion = OneShotCompletion()
        precondition(completion.claim() && !completion.claim() && !completion.claim()) // timeout/delegate/cancel race
        var comparison = OriginComparison()
        for i in 0..<5 {
            let date = now.addingTimeInterval(Double(i - 5) * 300)
            precondition(comparison.record(estimate(1800, date), origin: .current(fix), destination: "A", now: date) == nil)
        }
        var nearby = fix; nearby.latitude += 0.001
        precondition(comparison.record(estimate(1800, now), origin: .current(nearby), destination: "A", now: now) == .stable)
        var moved = fix; moved.latitude += 0.003
        precondition(comparison.record(estimate(1800, now.addingTimeInterval(300)), origin: .current(moved), destination: "A", now: now.addingTimeInterval(300)) == nil)
        precondition(comparison.record(estimate(1800, now.addingTimeInterval(600)), origin: .fixed("SYNTHETIC"), destination: "A", now: now.addingTimeInterval(600)) == nil)
        var failedLocation = estimate(1800, now); failedLocation.error = "SYNTHETIC unavailable"
        precondition(comparison.record(failedLocation, origin: .unavailable, destination: "A", now: now) == nil)
        print("PASS: location validation, fixed bypass, independent selection, one fix, permission policy, captured handoff, completion once, movement and origin reset")
        // Missing-container resolution is tested independently of this process's entitlement.
        do { _ = try SnapshotStore(resolveContainer: { nil }); preconditionFailure("Must fail") }
        catch StoreError.unavailableGroup { }
        print("PASS: five fixture identities/modes, expiry boundaries, staggered/deduplicated timeline transitions, unavailable/expired exclusion, atomic latest replacement, missing group, Maps parameters")
        do { _ = try SnapshotStore(); print("LIVE container resolution returned a URL; cross-process sharing remains unverified") }
        catch { print("LIVE container: \(error.localizedDescription)") }
    }
}
