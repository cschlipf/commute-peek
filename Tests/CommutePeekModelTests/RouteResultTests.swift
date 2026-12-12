import Foundation
import Testing
@testable import CommutePeekModel

private func time(_ minutes: Double = 0) -> Date { Date(timeIntervalSince1970: 28_800 + minutes * 60) }
private func model(_ id: String = "A") -> RouteResult {
    RouteResult(routeID: RouteID(id), comparisonVersion: ComparisonVersion("1"))
}
private func success(_ minutes: Double = 42, at date: Date = time(), extras: Bool = true) -> RouteSuccess {
    RouteSuccess(duration: minutes * 60, requestedAt: date, trend: extras ? .increasing : nil,
                 departure: extras ? time(20) : nil)
}
private let failure = RouteFailure(message: "Provider unavailable")
private func accept(_ result: inout RouteResult, at date: Date, _ outcome: AttemptOutcome) {
    let token = result.startAttempt(at: date)
    let completion1 = result.complete(token, with: outcome)
    #expect(completion1)
}
private func expectSuppressed(_ value: RoutePresentation) {
    #expect(value.availability != .current)
    #expect(value.trend == nil)
    #expect(value.actionableDeparture == nil)
}

@Test func successFailuresAndRecovery() {
    var result = model()
    let original = success()
    accept(&result, at: time(), .success(original))
    let current = result.presentation(at: time(), freshness: .fresh)
    #expect(current.duration == 42.0 * 60)
    #expect(current.successfulRequestedAt == time())
    #expect(current.latestAttemptAt == time())
    #expect(current.availability == .current)
    #expect(current.trend == .increasing)
    #expect(current.actionableDeparture == time(20))
    for minute in [5.0, 10.0] {
        let error = RouteFailure(message: "Failure at \(minute)")
        accept(&result, at: time(minute), .failure(error))
        #expect(result.lastSuccess == original)
        let value = result.presentation(at: time(minute), freshness: .fresh)
        #expect(value.duration == 42.0 * 60)
        #expect(value.successfulRequestedAt == time())
        #expect(value.latestAttemptAt == time(minute))
        #expect(value.error == error)
        #expect(value.availability == .previous)
        expectSuppressed(value)
    }
    let recovered = success(45, at: time(15))
    accept(&result, at: time(15), .success(recovered))
    let value = result.presentation(at: time(15), freshness: .fresh)
    #expect(result.lastSuccess == recovered)
    #expect(value.duration == 45.0 * 60)
    #expect(value.successfulRequestedAt == time(15))
    #expect(value.latestAttemptAt == time(15))
    #expect(value.error == nil)
    #expect(value.availability == .current)
}

@Test func successRequestTimestampIsIndependentOfAttemptTimestamp() {
    var result = model()
    accept(&result, at: time(2), .success(success(at: time(1))))
    let current = result.presentation(at: time(3), freshness: .fresh)
    #expect(current.successfulRequestedAt == time(1))
    #expect(current.latestAttemptAt == time(2))
    accept(&result, at: time(5), .failure(failure))
    let previous = result.presentation(at: time(6), freshness: .fresh)
    #expect(previous.successfulRequestedAt == time(1))
    #expect(previous.latestAttemptAt == time(5))
    #expect(previous.error == failure)
    #expect(previous.duration == 42.0 * 60)
}

@Test func emptyFirstFailureAndInitialLoading() {
    var result = model()
    for stage in 0...2 {
        if stage == 1 { _ = result.startAttempt(at: time()) }
        if stage == 2 { accept(&result, at: time(5), .failure(failure)) }
        let value = result.presentation(at: time(5), freshness: .fresh)
        #expect(value.duration == nil)
        #expect(value.successfulRequestedAt == nil)
        #expect(value.availability == .unavailable)
        #expect(value.error == (stage == 2 ? failure : nil))
        #expect(value.isLoading == (stage == 1))
        expectSuppressed(value)
    }
}

@Test func staleRetainsSuccessAndOptionalFieldsStayAbsent() {
    var result = model()
    accept(&result, at: time(), .success(success()))
    let stale = result.presentation(at: time(5), freshness: .stale)
    #expect(stale.duration == 42.0 * 60)
    #expect(stale.successfulRequestedAt == time())
    #expect(stale.error == nil)
    #expect(stale.availability == .previous)
    expectSuppressed(stale)
    accept(&result, at: time(5), .success(success(at: time(5), extras: false)))
    let incomplete = result.presentation(at: time(5), freshness: .fresh)
    #expect(incomplete.availability == .current)
    #expect(incomplete.trend == nil)
    #expect(incomplete.actionableDeparture == nil)
}

@Test func departureBoundary() {
    var result = model()
    accept(&result, at: time(), .success(success()))
    #expect(result.presentation(at: time(20), freshness: .fresh).actionableDeparture == time(20))
    #expect(result.presentation(at: time(20).addingTimeInterval(0.001), freshness: .fresh).actionableDeparture == nil)
    #expect(result.presentation(at: time(21), freshness: .fresh).actionableDeparture == nil)
    expectSuppressed(result.presentation(at: time(20), freshness: .stale))
}

@Test func loadingPreservesAcceptedSuccessAndError() {
    var result = model()
    accept(&result, at: time(), .success(success()))
    let before = result.lastSuccess
    _ = result.startAttempt(at: time(5))
    #expect(result.isLoading)
    #expect(result.lastSuccess == before)
    #expect(result.latestAttempt?.token.startedAt == time())
    accept(&result, at: time(10), .failure(failure))
    let accepted = result.latestAttempt
    _ = result.startAttempt(at: time(15))
    #expect(result.lastSuccess == before)
    #expect(result.latestAttempt == accepted)
    let value = result.presentation(at: time(15), freshness: .fresh)
    #expect(value.isLoading)
    #expect(value.error == failure)
    #expect(value.successfulRequestedAt == time())
    #expect(value.latestAttemptAt == time(10))
    expectSuppressed(value)
}

@Test func invalidationRevokesOutstandingAndPreviouslyUsedLabels() {
    var result = model()
    accept(&result, at: time(), .success(success()))
    accept(&result, at: time(5), .failure(failure))
    let old = result.startAttempt(at: time(10))
    result.invalidate(comparisonVersion: ComparisonVersion("2"))
    let invalidated = result
    #expect(result.lastSuccess == nil)
    #expect(result.latestAttempt == nil)
    #expect(!result.isLoading)
    let completion2 = !result.complete(old, with: .success(success()))
    #expect(completion2)
    #expect(result == invalidated)
    result.invalidate(comparisonVersion: ComparisonVersion("1"))
    let reused = result
    let completion3 = !result.complete(old, with: .failure(failure))
    #expect(completion3)
    #expect(result == reused)
    let sameLabel = result.startAttempt(at: time())
    result.invalidate(comparisonVersion: ComparisonVersion("1"))
    let completion4 = !result.complete(sameLabel, with: .success(success()))
    #expect(completion4)
    accept(&result, at: time(15), .success(success(45, at: time(15))))
    #expect(result.lastSuccess?.duration == 45.0 * 60)
}

@Test func foreignAndUnissuedTokensCannotChangeState() {
    var result = model()
    var other = model("B")
    let foreign = other.startAttempt(at: time())
    let initial = result
    let completion5 = !result.complete(foreign, with: .failure(failure))
    #expect(completion5)
    #expect(result == initial)
    var sameIdentity = model()
    let foreignInstance = sameIdentity.startAttempt(at: time())
    let completion6 = !result.complete(foreignInstance, with: .success(success()))
    #expect(completion6)
    #expect(result == initial)
    // Same generation/identity, but the receiver never issued this sequence.
    var copiedState = result
    let unissued = copiedState.startAttempt(at: time())
    let rejected = !result.complete(unissued, with: .success(success()))
    #expect(rejected)
    #expect(result == initial)
}

@Test(arguments: [false, true]) func youngerOutcomeWinsWithTiedTimestamps(youngerFails: Bool) {
    var result = model()
    let older = result.startAttempt(at: time())
    let younger = result.startAttempt(at: time())
    let outcome: AttemptOutcome = youngerFails ? .failure(failure) : .success(success(45))
    let completion7 = result.complete(younger, with: outcome)
    #expect(completion7)
    let accepted = result
    let completion8 = !result.complete(older, with: .success(success()))
    #expect(completion8)
    #expect(result == accepted)
    let completion9 = !result.complete(older, with: .failure(failure))
    #expect(completion9)
    #expect(result == accepted)
    let completion10 = !result.complete(younger, with: .success(success(90)))
    #expect(completion10)
    #expect(result == accepted)
    #expect(!result.isLoading)
    if youngerFails {
        #expect(result.lastSuccess == nil)
        expectSuppressed(result.presentation(at: time(), freshness: .fresh))
    } else { #expect(result.lastSuccess?.duration == 45.0 * 60) }
}

@Test func olderCanFinishWhileYoungerIsPending() {
    var result = model()
    let older = result.startAttempt(at: time(5))
    let younger = result.startAttempt(at: time()) // Clock moved backwards.
    let completion11 = result.complete(older, with: .success(success()))
    #expect(completion11)
    #expect(result.isLoading)
    let completion12 = result.complete(younger, with: .failure(failure))
    #expect(completion12)
    #expect(!result.isLoading)
    #expect(result.lastSuccess == success())
    #expect(result.presentation(at: time(), freshness: .fresh).error == failure)
}

@Test func routesAreIndependentAndProjectionIsDeterministic() {
    var fixedOrigin = model("fixed-origin")
    var currentOrigin = model("current-origin")
    accept(&fixedOrigin, at: time(), .success(success()))
    accept(&currentOrigin, at: time(), .success(success(30)))
    let unchanged = fixedOrigin
    let previous = currentOrigin.lastSuccess
    let denied = RouteFailure(message: "Location denied")
    accept(&currentOrigin, at: time(5), .failure(denied))
    #expect(fixedOrigin == unchanged)
    #expect(fixedOrigin.presentation(at: time(5), freshness: .fresh).availability == .current)
    #expect(currentOrigin.lastSuccess == previous)
    let failed = currentOrigin.presentation(at: time(5), freshness: .fresh)
    #expect(failed.error == denied)
    #expect(failed.duration == 30.0 * 60)
    expectSuppressed(failed)
    for state in [fixedOrigin, currentOrigin] {
        for freshness in [Freshness.fresh, .stale] {
            // Repeated evaluation proves model determinism, not consumer integration.
            let firstProjection = state.presentation(at: time(5), freshness: freshness)
            let repeatedProjection = state.presentation(at: time(5), freshness: freshness)
            #expect(firstProjection == repeatedProjection)
        }
    }
}
