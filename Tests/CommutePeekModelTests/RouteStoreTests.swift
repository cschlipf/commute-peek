import XCTest
@testable import CommutePeekModel

final class MemoryPersistence: RoutePersistence {
    var data: Data?
    var failsRead = false
    var failsWrite = false
    func read() throws -> Data? { if failsRead { throw RouteStoreError.invalid }; return data }
    func write(_ data: Data) throws { if failsWrite { throw RouteStoreError.invalid }; self.data = data }
}
final class RouteStoreTests: XCTestCase {
    @MainActor func testTransactionsIdentityCapacityRestartAndEvents() throws {
        let disk = MemoryPersistence(); let store = RouteStore(persistence: disk)
        var events: [RouteChange] = []; let observer = store.observe { events.append($0) }
        defer { store.removeObserver(observer) }
        let place = SelectedPlace(name: "Library", address: "Stuttgart", latitude: 48.8, longitude: 9.2)
        for _ in 0..<5 { try store.save(RouteConfiguration(name: "Duplicate", destination: place, origin: .currentLocation, mode: .driving)) }
        XCTAssertEqual(Set(store.routes.map(\.id)).count, 5)
        let before = store.routes
        XCTAssertThrowsError(try store.save(RouteConfiguration(name: "Sixth", destination: place, origin: .currentLocation, mode: .driving)))
        XCTAssertEqual(store.routes, before); XCTAssertEqual(events.count, 5)
        var route = store.routes[0]; route.name = "Renamed"
        try store.save(route, editing: true)
        XCTAssertEqual(store.routes[0].comparisonVersion, before[0].comparisonVersion)
        for mutation in 0..<4 {
            let old = store.routes[0]; route = old
            switch mutation {
            case 0: route.mode = .transit
            case 1: route.destination.latitude += 0.01
            case 2: route.origin = .fixed(place)
            default: route.origin = .fixed(SelectedPlace(name: "Home", address: "Elsewhere", latitude: 49, longitude: 9))
            }
            try store.save(route, editing: true)
            XCTAssertEqual(store.routes[0].id, old.id)
            XCTAssertNotEqual(store.routes[0].comparisonVersion, old.comparisonVersion)
            XCTAssertEqual(events.last, .updated(old: old, new: store.routes[0]))
        }
        let moving = store.routes[0]
        try store.move(moving.id, to: 4)
        XCTAssertEqual(store.routes.last, moving)
        XCTAssertEqual(RouteStore(persistence: disk).routes, store.routes)
        try store.remove(moving.id)
        XCTAssertEqual(events.last, .deleted(moving.id))
        try store.save(RouteConfiguration(name: "Replacement", destination: place, origin: .currentLocation, mode: .transit))
        XCTAssertEqual(store.routes.count, 5)
        let payload = String(data: try XCTUnwrap(disk.data), encoding: .utf8)!
        for excluded in ["duration", "lastSuccess", "requestedAt", "history", "currentCoordinates"] { XCTAssertFalse(payload.contains(excluded)) }
        for id in store.routes.map(\.id) { try store.remove(id) }
        XCTAssertTrue(store.routes.isEmpty)
    }
    @MainActor func testFailureSafetyValidationAndDraftIsolation() throws {
        let disk = MemoryPersistence(); let store = RouteStore(persistence: disk)
        let place = SelectedPlace(name: "Place", address: "Address", latitude: 1, longitude: 2)
        let route = RouteConfiguration(name: "Route", destination: place, origin: .currentLocation, mode: .driving)
        var events = 0; _ = store.observe { _ in events += 1 }
        var draft = route; draft.name = "Cancelled"
        XCTAssertTrue(store.routes.isEmpty); XCTAssertEqual(events, 0)
        draft.name = " \n "
        XCTAssertThrowsError(try store.save(draft))
        disk.failsWrite = true
        XCTAssertThrowsError(try store.save(route)); XCTAssertTrue(store.routes.isEmpty); XCTAssertEqual(events, 0)
        disk.failsWrite = false; try store.save(route)
        let saved = disk.data
        disk.failsWrite = true
        XCTAssertThrowsError(try store.remove(route.id)); XCTAssertEqual(store.routes, [route]); XCTAssertEqual(events, 1)
        disk.failsWrite = false; disk.data = Data("corrupt".utf8)
        store.load(); XCTAssertFalse(store.isLoaded); XCTAssertNotNil(store.loadError)
        XCTAssertThrowsError(try store.save(route)); XCTAssertEqual(disk.data, Data("corrupt".utf8))
        disk.data = saved; store.load(); XCTAssertTrue(store.isLoaded); XCTAssertEqual(store.routes, [route])
    }
    @MainActor func testAtomicFileRoundtripAndCorruptionPreserved() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let disk = FileRoutePersistence(url: directory.appending(path: "routes.json"))
        let store = RouteStore(persistence: disk)
        try store.save(RouteConfiguration(name: "Home", destination: SelectedPlace(name: "Home", address: "Address", latitude: 1, longitude: 2), origin: .currentLocation, mode: .transit))
        XCTAssertEqual(RouteStore(persistence: disk).routes, store.routes)
        try Data("bad".utf8).write(to: disk.url)
        let broken = RouteStore(persistence: disk)
        XCTAssertFalse(broken.isLoaded); XCTAssertEqual(try disk.read(), Data("bad".utf8))
    }
}
