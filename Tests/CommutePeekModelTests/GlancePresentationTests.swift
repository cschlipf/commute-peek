import XCTest
@testable import CommutePeekModel

@MainActor final class GlancePresentationTests: XCTestCase {
    let t = Date(timeIntervalSince1970: 10000)
    func route() -> RouteConfiguration {
        RouteConfiguration(name: "Airport", destination: SelectedPlace(name: "Airport", address: "", latitude: 48, longitude: 9), origin: .fixed(SelectedPlace(name: "Station", address: "", latitude: 49, longitude: 9)), mode: .transit)
    }
    func snapshot(_ route: RouteConfiguration, session: UUID = UUID(), failure: Bool = false) -> ResultSnapshot {
        var result = RouteResult(routeID: route.id, comparisonVersion: route.comparisonVersion)
        let token = result.startAttempt(at: t)
        result.complete(token, with: .success(RouteSuccess(duration: 4320, requestedAt: t, trend: .increasing, departure: t.addingTimeInterval(900))))
        if failure { let next = result.startAttempt(at: t.addingTimeInterval(300)); result.complete(next, with: .failure(RouteFailure(message: "Throttled"))) }
        return ResultSnapshot(session: session, publishedAt: t, routes: [SnapshotRoute(result: result, originContext: "Station")])
    }
    func testSemanticTrendAndSeparateSuccessfulStatus() {
        let route = route()
        for (trend, word) in [(Trend.increasing, "increasing"), (.decreasing, "decreasing"), (.stable, "No clear overall")] {
            var value = snapshot(route)
            value.routes[0].success = RouteSuccess(duration: 1000, requestedAt: t, trend: trend, departure: t.addingTimeInterval(60))
            let glance = GlancePresentation(route: route, snapshot: value, at: t)
            XCTAssertTrue(glance.trendDescription?.contains(word) == true)
            XCTAssertTrue(glance.accessibilitySummary(at: t).contains("recent comparable estimates"))
            XCTAssertTrue(glance.helpText(at: t).contains(word))
        }
        for message in ["Could not update travel time", "Location access is denied. Open Location Settings or choose a fixed starting point.", "Requests are throttled. Try again later."] {
            var value = snapshot(route, failure: true)
            value.routes[0].error = RouteFailure(message: message)
            let glance = GlancePresentation(route: route, snapshot: value, at: t.addingTimeInterval(300))
            XCTAssertEqual(glance.successfulStatusText(at: t), "Last success \(GlancePresentation.time(t, relativeTo: t))")
            XCTAssertNotNil(glance.widgetErrorSummary)
            XCTAssertTrue(glance.accessibilitySummary(at: t).contains(message))
            XCTAssertTrue(glance.accessibilitySummary(at: t).contains("Not current"))
            XCTAssertNil(glance.trendDescription)
            XCTAssertNil(glance.departureLabel(at: t))
        }
        for value in [GlancePresentation(route: route, snapshot: nil, at: t), GlancePresentation(route: route, snapshot: snapshot(route), at: t.addingTimeInterval(601))] {
            XCTAssertNil(value.trendDescription)
            XCTAssertFalse(value.accessibilitySummary(at: t).contains("No clear overall"))
        }
        var noTrendSnapshot = snapshot(route)
        noTrendSnapshot.routes[0].success = RouteSuccess(duration: 1200, requestedAt: t)
        let noTrend = GlancePresentation(route: route, snapshot: noTrendSnapshot, at: t)
        XCTAssertEqual(noTrend.result?.availability, .current)
        XCTAssertNil(noTrend.trendDescription)
        XCTAssertFalse(noTrend.accessibilitySummary(at: t).contains("No clear overall"))
        let queued = ResultSnapshot(session: UUID(), publishedAt: t, routes: [SnapshotRoute(result: RouteResult(routeID: route.id, comparisonVersion: route.comparisonVersion), originContext: "")])
        let loading = GlancePresentation(route: route, snapshot: queued, at: t)
        XCTAssertEqual(loading.durationText, "Loading...")
        XCTAssertNil(loading.trendDescription)
        XCTAssertFalse(loading.helpText(at: t).contains("No clear overall"))
        var firstFailure = RouteResult(routeID: route.id, comparisonVersion: route.comparisonVersion)
        let token = firstFailure.startAttempt(at: t)
        firstFailure.complete(token, with: .failure(RouteFailure(message: "Denied")))
        let value = ResultSnapshot(session: UUID(), publishedAt: t, routes: [SnapshotRoute(result: firstFailure, originContext: "")])
        let glance = GlancePresentation(route: route, snapshot: value, at: t)
        XCTAssertNil(glance.successfulStatusText(at: t))
        XCTAssertEqual(glance.durationText, "Unavailable")
        XCTAssertNil(glance.trendDescription)
    }
    func testInitialQueuedAndPendingLoadingIsBoundedAndFenced() {
        let route = route()
        var result = RouteResult(routeID: route.id, comparisonVersion: route.comparisonVersion)
        func snapshot() -> ResultSnapshot {
            ResultSnapshot(session: UUID(), publishedAt: t, routes: [SnapshotRoute(result: result, originContext: "Station")])
        }
        func checkLoading(_ value: ResultSnapshot) {
            let glance = GlancePresentation(route: route, snapshot: value, at: t)
            XCTAssertEqual(glance.durationText, "Loading...")
            XCTAssertFalse(glance.showsWarning)
            XCTAssertNil(glance.trendSymbol)
            XCTAssertNil(glance.departureLabel(at: t))
            XCTAssertTrue(glance.statusText(at: t).isEmpty)
            let expired = GlancePresentation(route: route, snapshot: value, at: t.addingTimeInterval(600.001))
            XCTAssertEqual(expired.durationText, "Unavailable")
            XCTAssertTrue(expired.showsWarning)
            XCTAssertTrue(expired.statusText(at: t).contains("Refresh Routes in the CommutePeek menu"))
        }
        let queued = snapshot()
        checkLoading(queued)
        let token = result.startAttempt(at: t)
        checkLoading(snapshot())
        result.complete(token, with: .failure(RouteFailure(message: "Location access denied")))
        _ = result.startAttempt(at: t)
        let failedRetry = GlancePresentation(route: route, snapshot: snapshot(), at: t)
        XCTAssertEqual(failedRetry.durationText, "Unavailable")
        XCTAssertTrue(failedRetry.showsWarning)
        XCTAssertTrue(failedRetry.statusText(at: t).contains("Location access denied"))
        for value in [GlancePresentation(route: route, snapshot: nil, at: t),
                      GlancePresentation(route: route, snapshot: queued, at: t, expectedSession: UUID())] {
            XCTAssertEqual(value.durationText, "Unavailable")
            XCTAssertTrue(value.showsWarning)
        }
        var changed = route; changed.comparisonVersion = ComparisonVersion("changed")
        XCTAssertEqual(GlancePresentation(route: changed, snapshot: queued, at: t).durationText, "Unavailable")
    }
    func testProducerExpiryAndFreshRepublicationDoNotBecomeInitialLoading() async throws {
        var route = route(); route.mode = .driving
        let provider = TestProvider(), disk = TestPublisher()
        var now = t
        let producer = EstimateProducer(provider: provider, location: TestLocation(), publisher: disk, clock: { now })
        defer { producer.shutdown() }
        func glance() -> GlancePresentation { GlancePresentation(route: route, snapshot: disk.snapshots.last, at: now) }
        producer.configure([route])
        XCTAssertEqual(glance().durationText, "Loading...")
        XCTAssertTrue(try XCTUnwrap(disk.snapshots.last?.routes.first).isLoading)
        provider.hook = { XCTAssertEqual(glance().durationText, "Loading...") }
        await producer.refresh()
        let successfulDuration = glance().durationText
        XCTAssertEqual(successfulDuration, "17 min")
        XCTAssertTrue(glance().statusText(at: now).hasPrefix("Updated "))
        provider.hook = {
            XCTAssertEqual(glance().durationText, successfulDuration)
            XCTAssertFalse(glance().showsWarning)
        }
        await producer.refresh()
        provider.hook = nil
        now = t.addingTimeInterval(1800)
        producer.publish() // Real expiry clears both success and successful latestAttempt.
        XCTAssertNil(producer.results[route.id]?.lastSuccess)
        XCTAssertNil(producer.results[route.id]?.latestAttempt)
        let expired = try XCTUnwrap(disk.snapshots.last?.routes.first)
        XCTAssertNil(expired.success)
        XCTAssertNil(expired.latestAttemptAt)
        XCTAssertFalse(expired.isLoading)
        XCTAssertEqual(disk.snapshots.last?.publishedAt, now)
        XCTAssertEqual(glance().durationText, "Unavailable")
        XCTAssertTrue(glance().showsWarning)
        XCTAssertTrue(glance().statusText(at: now).contains("Refresh Routes in the CommutePeek menu"))
        producer.configure([route]) // A later idle republication must remain unavailable.
        XCTAssertEqual(glance().durationText, "Unavailable")
        provider.fail = true
        await producer.refresh()
        XCTAssertTrue(glance().statusText(at: now).contains("Throttled"))
        provider.hook = {
            XCTAssertEqual(glance().durationText, "Unavailable")
            XCTAssertTrue(glance().showsWarning)
            XCTAssertTrue(glance().statusText(at: now).contains("Throttled"))
        }
        await producer.refresh()
    }
    func testFiveMixedRowsRetainOwnIdentityTimesAndFailure() throws {
        let session = UUID()
        var routes: [RouteConfiguration] = []
        var rows: [SnapshotRoute] = []
        for index in 0..<5 {
            var route = route()
            route.name = String(repeating: "A very long route name ", count: 8) + "\(index)"
            route.mode = index.isMultiple(of: 2) ? .driving : .transit
            if index == 4 { route.origin = .currentLocation }
            var result = RouteResult(routeID: route.id, comparisonVersion: route.comparisonVersion)
            if index != 4 {
                let requested = t.addingTimeInterval(-Double(index) * 300)
                let token = result.startAttempt(at: requested)
                result.complete(token, with: .success(RouteSuccess(duration: 3600 + Double(index) * 60, requestedAt: requested, trend: .increasing, departure: t.addingTimeInterval(60))))
            }
            if index == 1 || index == 4 {
                let token = result.startAttempt(at: t)
                result.complete(token, with: .failure(RouteFailure(message: index == 4 ? "Location access denied" : "Throttled")))
            }
            routes.append(route); rows.append(SnapshotRoute(result: result, originContext: "Origin \(index)"))
        }
        let snapshot = ResultSnapshot(session: session, publishedAt: t, routes: rows)
        let views = routes.map { GlancePresentation(route: $0, snapshot: snapshot, at: t) }
        XCTAssertEqual(views.map(\.route.id), routes.map(\.id))
        XCTAssertEqual(views[0].durationText, "1 hr 0 min")
        XCTAssertNotNil(views[0].trendSymbol)
        XCTAssertEqual(views[1].result?.successfulRequestedAt, t.addingTimeInterval(-300))
        XCTAssertEqual(views[1].durationText, "Last: 1 hr 1 min")
        XCTAssertNil(views[1].trendSymbol); XCTAssertNil(views[1].departureLabel(at: t))
        XCTAssertEqual(views[2].result?.availability, .current)
        XCTAssertEqual(views[3].result?.availability, .previous)
        XCTAssertNil(views[3].result?.actionableDeparture)
        XCTAssertEqual(views[4].durationText, "Unavailable")
        XCTAssertTrue(views[4].statusText(at: t).contains("Location access denied"))
        for view in views.prefix(4) { XCTAssertEqual(view.mapsHandoff?.routeID, view.route.id) }
        XCTAssertNil(views[4].mapsHandoff)
        XCTAssertNil(GlancePresentation(route: routes[0], snapshot: snapshot, at: t, expectedSession: UUID()).result)
        var edited = routes[0]; edited.comparisonVersion = ComparisonVersion("edited")
        XCTAssertNil(GlancePresentation(route: edited, snapshot: snapshot, at: t).result)
    }
    func testFreshPreviousExpiryAndDepartureBoundaries() {
        let route = route(), snapshot = snapshot(route)
        func value(_ age: Double) -> GlancePresentation { GlancePresentation(route: route, snapshot: snapshot, at: t.addingTimeInterval(age)) }
        XCTAssertEqual(value(600).result?.availability, .current)
        XCTAssertEqual(value(600.001).result?.availability, .previous)
        XCTAssertNil(value(600.001).result?.trend); XCTAssertNil(value(600.001).result?.actionableDeparture)
        XCTAssertNotNil(value(1799.999).result?.duration); XCTAssertNil(value(1800).result?.duration)
        XCTAssertTrue(value(1800).showsWarning)
        XCTAssertEqual(value(0).durationText, "1 hr 12 min")
        let failed = GlancePresentation(route: route, snapshot: self.snapshot(route, failure: true), at: t.addingTimeInterval(300))
        XCTAssertEqual(failed.durationText, "Last: 1 hr 12 min")
        XCTAssertTrue(failed.statusText(at: t).contains("Throttled")); XCTAssertNil(failed.trendSymbol)
        let dates = GlancePresentation.transitionDates(snapshot: snapshot, after: t)
        XCTAssertTrue(dates.contains(t.addingTimeInterval(1800))); XCTAssertTrue(dates.allSatisfy { $0 > t })
        var departed = snapshot
        departed.routes[0].success = RouteSuccess(duration: 100, requestedAt: t, departure: t.addingTimeInterval(10))
        XCTAssertNotNil(GlancePresentation(route: route, snapshot: departed, at: t.addingTimeInterval(10)).result?.actionableDeparture)
        XCTAssertNil(GlancePresentation(route: route, snapshot: departed, at: t.addingTimeInterval(10.001)).result?.actionableDeparture)
    }
    func testFutureProjectionDoesNotExpireLiveSharedResult() throws {
        let root = URL.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let container = SharedContainer(root: root), route = route(), snapshot = snapshot(route)
        try container.writeConfiguration([route])
        let disk = FileResultSnapshots(url: container.resultsURL)
        try disk.publish(snapshot)
        let future = try container.glance(routeID: route.id, at: t.addingTimeInterval(1800), readAt: t,
                                          expectedSession: snapshot.session, requireSession: true)
        XCTAssertNil(future?.result?.duration)
        XCTAssertNotNil(try disk.readActive(at: t)?.routes.first?.success)
        let currentHostRead = try container.glance(routeID: route.id, at: t)
        XCTAssertEqual(currentHostRead?.result?.availability, .current)
        XCTAssertEqual(currentHostRead?.result?.duration, 4320)
    }
    func testIndependentTransitDurationLabelsMissingDeparture() {
        let route = route()
        var snapshot = snapshot(route)
        snapshot.routes[0].success = RouteSuccess(duration: 2520, requestedAt: t)
        snapshot.routes[0].durationBasis = .independentTransit
        let glance = GlancePresentation(route: route, snapshot: snapshot, at: t)
        XCTAssertEqual(glance.durationText, "42 min")
        XCTAssertEqual(glance.originText(at: t), "From Station · Departure unavailable")
        XCTAssertNil(glance.result?.actionableDeparture)
    }
    func testTransitLeaveFromWordingRequiresActionableDeparture() {
        var route = route()
        let value = snapshot(route)
        let current = GlancePresentation(route: route, snapshot: value, at: t)
        XCTAssertEqual(current.originText(at: t), "Leave from Station at \(GlancePresentation.time(t.addingTimeInterval(900), relativeTo: t))")
        route.origin = .currentLocation
        XCTAssertTrue(GlancePresentation(route: route, snapshot: value, at: t).originText(at: t).hasPrefix("Leave from current location at "))
        route.mode = .driving
        XCTAssertEqual(GlancePresentation(route: route, snapshot: value, at: t).originLabel, "From current location")
        route.mode = .transit
        let stale = GlancePresentation(route: route, snapshot: value, at: t.addingTimeInterval(601))
        XCTAssertFalse(stale.originText(at: t).contains("Leave"))
        XCTAssertNil(stale.departureLabel(at: t))
    }
    func testConfigAndSessionRevalidationIncludingCachedEntry() throws {
        let root = URL.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let container = SharedContainer(root: root), route = route(), snapshot = snapshot(route)
        try container.writeConfiguration([route]); let disk = FileResultSnapshots(url: container.resultsURL); try disk.publish(snapshot)
        XCTAssertEqual(try disk.readActive(at: t)?.session, snapshot.session)
        let pending = try container.glance(routeID: route.id, at: t, requireSession: true)
        XCTAssertEqual(pending?.route.id, route.id); XCTAssertNil(pending?.result)
        try disk.purge()
        let absent = try container.glance(routeID: route.id, at: t, requireSession: true)
        XCTAssertEqual(absent?.route.id, route.id); XCTAssertEqual(absent?.durationText, "Unavailable")
        try disk.publish(snapshot)
        XCTAssertNotNil(try container.glance(routeID: route.id, at: t, expectedSession: snapshot.session)?.result)
        var edited = route; edited.comparisonVersion = ComparisonVersion("new")
        try container.writeConfiguration([edited]); XCTAssertNil(try container.glance(routeID: route.id, at: t)?.result)
        try container.writeConfiguration([]); XCTAssertNil(try container.glance(routeID: route.id, at: t))
        try container.writeConfiguration([route]); let next = self.snapshot(route); try disk.publish(next)
        XCTAssertNil(try container.glance(routeID: route.id, at: t, expectedSession: snapshot.session)?.result)
        XCTAssertEqual(try disk.readActive(at: t)?.session, next.session)
        XCTAssertNil(try disk.readActive(at: t.addingTimeInterval(1800))?.routes[0].success)
        let values = try container.resultsURL.resourceValues(forKeys: [.isExcludedFromBackupKey]); XCTAssertEqual(values.isExcludedFromBackup, true)
        XCTAssertNotEqual(try container.configurationURL.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup, true)
    }
    func testFirstFailureEmptyAndPreviousMapsBinding() async throws {
        let route = route(), provider = TestProvider(), disk = TestPublisher()
        var driving = route; driving.mode = .driving
        let producer = EstimateProducer(provider: provider, location: TestLocation(), publisher: disk, clock: { self.t })
        producer.configure([driving]); provider.fail = true; await producer.refresh()
        let failure = GlancePresentation(route: driving, snapshot: disk.snapshots.last, at: t)
        XCTAssertEqual(failure.durationText, "Unavailable"); XCTAssertNil(failure.mapsHandoff)
        provider.fail = false; await producer.refresh()
        let link = try XCTUnwrap(GlancePresentation(route: driving, snapshot: disk.snapshots.last, at: t).mapsHandoff)
        provider.fail = true; await producer.refresh()
        XCTAssertNotNil(producer.mapsJourney(for: link, at: t))
        var edit = driving; edit.mode = .transit; edit.comparisonVersion = ComparisonVersion("changed")
        producer.configure([edit]); XCTAssertNil(producer.mapsJourney(for: link, at: t))
        let empty = ResultSnapshot(session: UUID(), publishedAt: t, routes: [])
        XCTAssertNil(GlancePresentation(route: route, snapshot: empty, at: t).result)
        XCTAssertThrowsError(try SharedContainer(bundle: Bundle(for: Self.self)))
    }
    func testMapsBindingForModesOriginsFailureAndObsoleteLinks() async throws {
        for mode in TravelMode.allCases {
            for current in [false, true] {
                var route = route(); route.mode = mode; if current { route.origin = .currentLocation }
                let provider = TestProvider(), location = TestLocation(), disk = TestPublisher()
                // Provider's driving basis is valid only for driving; transit binding is tested via an independent transit provider below.
                let producer = EstimateProducer(provider: mode == .driving ? provider : TransitProvider(), location: location, publisher: disk, clock: { self.t })
                producer.configure([route]); await producer.refresh()
                let glance = GlancePresentation(route: route, snapshot: disk.snapshots.last, at: t)
                let link = try XCTUnwrap(glance.mapsHandoff)
                XCTAssertEqual(MapsHandoff(url: link.url), link)
                let journey = try XCTUnwrap(producer.mapsJourney(for: link, at: t))
                XCTAssertEqual(journey.mode, mode); XCTAssertEqual(journey.destination, route.destination)
                XCTAssertEqual(journey.origin, current ? location.place : { if case .fixed(let p) = route.origin { return p }; return location.place }())
                location.place.latitude = 10
                XCTAssertEqual(producer.mapsJourney(for: link, at: t)?.origin, journey.origin)
                XCTAssertNil(producer.mapsJourney(for: link, at: t.addingTimeInterval(1800)))
                let foreign = MapsHandoff(routeID: route.id, revision: route.comparisonVersion, session: UUID(), requestedAt: t)
                XCTAssertNil(producer.mapsJourney(for: foreign, at: t))
                producer.configure([]); XCTAssertNil(producer.mapsJourney(for: link, at: t))
            }
        }
        XCTAssertNil(MapsHandoff(url: URL(string: "commutepeek://maps?v=1")!))
        XCTAssertEqual(GlancePresentation.duration(3600), "1 hr 0 min")
        XCTAssertNotEqual(GlancePresentation.time(t.addingTimeInterval(86400), relativeTo: t), GlancePresentation.time(t, relativeTo: t))
    }
}
@MainActor private final class TransitProvider: EstimateProviding {
    func estimate(route: RouteConfiguration, origin: SelectedPlace, requestedAt: Date) async throws -> ProviderEstimate {
        ProviderEstimate(duration: 1000, basis: .independentTransit)
    }
}
