import Foundation

@main
struct Demo {
    static func main() {
        let origin = Date(timeIntervalSince1970: 28_800)
        func at(_ minutes: Double) -> Date { origin.addingTimeInterval(minutes * 60) }
        func clock(_ date: Date?) -> String {
            guard let date else { return "—" }
            let minutes = Int(date.timeIntervalSince1970 / 60)
            return String(format: "%02d:%02d", (minutes / 60) % 24, minutes % 60)
        }
        var route = RouteResult(routeID: RouteID("office"), comparisonVersion: ComparisonVersion("1"))
        func show(_ label: String, _ result: RouteResult, _ minute: Double) {
            let value = result.presentation(at: at(minute), freshness: .fresh)
            print(label)
            print("  duration: \(value.duration.map { "\(Int($0 / 60)) min" } ?? "—") | state: \(value.availability)")
            print("  last success: \(clock(value.successfulRequestedAt)) | last completed attempt: \(clock(value.latestAttemptAt))")
            print("  error: \(value.error?.message ?? "—") | trend: \(value.trend.map { String(describing: $0) } ?? "—") | usable departure: \(clock(value.actionableDeparture))")
        }
        print("SCRIPTED MODEL DEMO — synthetic inputs, no network requests\n")
        show("Before any result", route, 0)
        let first = route.startAttempt(at: at(0))
        route.complete(first, with: .success(RouteSuccess(duration: 42 * 60, requestedAt: at(0), trend: .increasing, departure: at(20))))
        show("08:00 — success", route, 0)
        let second = route.startAttempt(at: at(5))
        route.complete(second, with: .failure(RouteFailure(message: "Could not update travel time")))
        show("08:05 — refresh fails", route, 5)
        let third = route.startAttempt(at: at(10))
        route.complete(third, with: .failure(RouteFailure(message: "Location temporarily unavailable")))
        show("08:10 — another failure", route, 10)
        let fourth = route.startAttempt(at: at(15))
        route.complete(fourth, with: .success(RouteSuccess(duration: 45 * 60, requestedAt: at(15), departure: at(25))))
        show("08:15 — recovery", route, 15)
        route.invalidate(comparisonVersion: ComparisonVersion("2"))
        show("Route changed — previous results invalidated", route, 16)
    }
}
