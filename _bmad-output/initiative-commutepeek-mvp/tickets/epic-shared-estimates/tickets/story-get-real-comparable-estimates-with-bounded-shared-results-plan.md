---
title: Get real comparable estimates with bounded shared results
type: feature
ticket: 2
created: 2026-12-12
status: built
baseline_revision: '076551326ae222400b9be48e59e6021c42e056ea'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
 - AGENTS.md
 - _bmad-output/initiative-commutepeek-mvp/tickets/epic-shared-estimates/epic-shared-estimates.md
 - _bmad-output/initiative-commutepeek-mvp/initiative-commutepeek-mvp.md
 - _bmad-output/brief-commutepeek/brief-commutepeek.md
 - _bmad-output/initiative-commutepeek-mvp/implementation-backlog-proposal.md
 - _bmad-output/design-direction-commutepeek/current-mock.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** CAP-2; INV-1, INV-2, INV-3, INV-4, INV-5. No numerical OKRs.

**Problem:** Saved routes have no product estimate producer. Add isolated real estimates with honest recovery, comparable recent trends and one bounded sharing contract for later surfaces.

**Approach:** Reuse the accepted result model and route store; add testable policy/producer/snapshot types plus native MapKit and one-shot CoreLocation adapters. Wire one app-owned producer to configuration, awake refresh and lifecycle. Success means real fixed-origin estimates can be obtained, controlled policy/provider tests pass, and snapshot readers independently enforce freshness/session/expiry.

**Authorization:** The user requested the next story after being told 3.2 needs refinement, and explicitly requested no routine step approvals. Carry the approved brief's policies into this plan and implement without another plan checkpoint. Do not edit the ticket or invent a new product scope.

## Boundaries & Constraints

**Always:** INV-1 native Apple APIs/free personal setup; INV-2 distinct last success and latest failure; INV-3 suppress non-current trend/departure; INV-4 only bounded in-memory comparison; INV-5 fixed routes continue despite current-location failure. Record the Apple display/cache applicability question as unresolved, under the existing legal deferral; no supported-release clearance is claimed.

**Never:** Change the spike or approved model semantics; add providers, history, analytics, coordinate sharing or distribution. Stories 4.1/4.2 own menu/widget rendering, selection, Maps and App Group/native-consumer integration; expose the producer/presentation APIs here without implementing those layouts. Do not change global location/network settings to manufacture tests.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected behavior | Failure handling |
|---|---|---|---|---|
| CAP-2, INV-1, INV-5 | Producer | Five mixed fixed/current routes; repeated refresh/retry | Sequential non-overlapping requests, per-route isolation, 300s awake target, wake refresh | Denied/unreliable origin affects current routes only; throttling is not offline |
| CAP-2, INV-2 | Success/error/recovery | Success then failures; obsolete callback after edit/delete | Preserve comparable success/time until expiry; accepted recovery replaces it; edited/deleted state cannot return | Separate attempt/error and loading; no timestamp substitution |
| CAP-2, INV-3 | Time bounds | Success ages 600/600+epsilon, 1800-epsilon/1800; invalid/negative time | Fresh through 600; absent at 1800; no trend/departure when non-current | Repeated failure never extends retention; invalid time fails closed |
| CAP-2, INV-3 | Transit | Request16:42/departure16:48/arrival17:30; missing departure | Same-response 2520s from departure, with walking/transfers; no request-to-arrival fallback | Missing origin departure is unavailable; only an independently valid trip duration may survive; no past actionable time |
| CAP-2, INV-4 | Trend | Exactly five prior samples; ages2100/just beyond; gaps600/just beyond; equality tolerance | Mean excludes current, unrounded; max(120s,5%mean), equality stable; at most five samples retained | Reset on failure/invalid/stale/non-increasing timestamps/basis change; warm up again |
| CAP-2, INV-5 | Movement | 250m/above; accumulated small steps; unknown then valid fix | Retain value against captured-success origin, trend against fixed warmup anchor; equality comparable | Unknown permits only labelled previous value until expiry; next valid fix applies distance before reuse |
| CAP-2, INV-4 | Sharing | New session, host absent, expired snapshots, edit/delete/quit | One versioned atomic backup-excluded snapshot; new session replaces old; every read validates identity/time/expiry | No coordinates/history/geometry; purge invalid/expired content at next execution; publication errors observable |

## Acceptance Criteria

- CAP-2: WHEN a valid saved route is present, the product shall request estimates using its configured endpoints and mode.
- CAP-2: WHILE the host runs awake, the producer shall target refresh every five minutes and prevent overlapping provider work.
- CAP-2: WHEN configuration changes, the producer shall preserve comparability for name/order edits and invalidate semantic edits/deletions before publishing or accepting callbacks.
- CAP-2, INV-5: IF location is denied/unavailable/unreliable, the producer shall expose appropriate recovery context without blocking fixed-origin routes or configuration.
- CAP-2: WHEN native transit data is unsupported, the adapter shall report unavailable rather than substitute another provider or fabricated duration/departure.
- CAP-2, INV-4: WHEN the host restarts, it shall retain configuration but reset results/attempts/comparisons/anchors and publish a new session.
- CAP-2: WHEN a reader evaluates a stored result without a running host, it shall enforce the same freshness/retention and suppress past departure, independently of scheduled widget rendering.
- CAP-2: WHEN temporary results are replaced/invalidated/deleted/expired or normal quit occurs, the producer shall purge the affected transient payload.

</frozen-after-approval>

## Code Map

- `Sources/CommutePeekModel/RouteResult.swift`: accepted result/token ordering contract; reuse, do not duplicate or weaken existing 11 tests. Add minimal expiry support only if needed without altering existing semantics.
- `Sources/CommutePeekModel/RouteConfiguration.swift`, `RouteStore.swift`: stable route/version and committed old/new/deletion/order observations; configuration never stores results.
- `Sources/CommutePeekApp/CommutePeekApp.swift`: existing macOS14 SPM host; own one producer for app lifetime, not window lifetime.
- `Sources/CommutePeekApp/RoutesView.swift`: management remains configuration-only; producer failures must not disable saving.
- `spikes/commutepeek-feasibility/native/Location.swift`, `Shared.swift`, `main.swift`: bounded evidence only; do not copy old request-to-arrival transit semantics or identifiers.
- `scripts/build-app.sh`, `App/Info.plist`: release bundle, ad-hoc signing; add location usage description.

## Tasks & Acceptance

**Execution:**
- [x] `Sources/CommutePeekModel/EstimatePolicy.swift`, `Tests/CommutePeekModelTests/EstimatePolicyTests.swift` — controlled time, same-response validation, bounded trend, origin comparison and reset policies; test every exact matrix boundary.
- [x] `Sources/CommutePeekModel/EstimateProducer.swift`, `Tests/CommutePeekModelTests/EstimateProducerTests.swift` — injected provider/location/clock, sequential five-route refresh, retries, stale callback rejection, route changes and independent failures.
- [x] `Sources/CommutePeekModel/ResultSnapshot.swift`, `Tests/CommutePeekModelTests/ResultSnapshotTests.swift` — minimal versioned/session snapshot, atomic backup-excluded file, fail-closed read projection, purge and publication-error evidence.
- [x] `Sources/CommutePeekApp/AppleEstimateProvider.swift`, `CurrentLocationProvider.swift`, `ProducerController.swift`, `CommutePeekApp.swift`, `App/Info.plist` — native adapters, finite timeout/cancellation, lifecycle/awake scheduling, explicit permission flow when current origin is chosen; automatic checks do not accept runtime permission prompts.
- [x] `_bmad-output/initiative-commutepeek-mvp/tickets/epic-shared-estimates/result-sharing-contract.md`, `README.md` — document exact API/schema, consumer/session/expiry rules, dependency disposition, diagnostic run and observed versus synthetic evidence.
- [x] This plan — review, matrix audit, verification and local commit; report unavailable native checks honestly.

## Implementation Notes

## Plan Change Log

## Review Triage Log

### Independent quick review and primary audit — 12 December 2026

The independent quick reviewer read the baseline diff and governing requirements. Each finding was checked against the producer/reader flow. All were implementation corrections resolved without changing frozen intent or adding public API.

| Finding | Verdict | Route | Evidence / resolution |
|---|---|---|---|
| Reviewer: movement invalidation reaches snapshot only after provider completion | medium | patch | Verified retained shared success stayed current during the awaited request. Publish immediately after movement invalidation; regression inspects the publication inside the subsequent provider call. |
| Reviewer: sample age excludes provider latency | medium | patch | Verified oldest sample age used request start rather than evaluation time. Use evaluation time for the 2100s limit; test equality/just beyond and 20s latency. |
| Primary: obsolete reader deletes new-session snapshot | medium | patch | A session mismatch called purge on the authoritative file. Reject mismatch without writing/deleting; preserve exact bytes in regression. |
| Primary: reader cleanup can race newer publication | medium | patch | Read/decode followed by uncoordinated write/delete could replace a new host snapshot. Coordinate complete read/modify/write, publish and purge using private non-nested NSFileCoordinator transactions. Regressions cover newer same-session and new-session publication. |
| Primary: host death during first request leaves loading forever | medium | patch | No-success loading had no bound. Validated projections suppress loading after existing 600s snapshot freshness; cleanup preserves original publication time. Boundary and cleanup tests pass. |


## Design Notes

Use one serialized authoritative producer with injectable protocols and clock; a generation/revision fence must survive asynchronous yields. Cancel on invalidation/shutdown and ignore callbacks even if an adapter ignores cancellation. Bounded adapter timeouts prevent one route from hanging the queue. Do not issue a burst of repeated retries; expose throttling honestly and keep the normal target.

Use a separate transient result path under the product caches directory with backup exclusion, injected for future App Group integration in 4.1. No shared raw coordinates: keep captured-origin/anchor in host memory and share only descriptive captured-origin context for a previous current-origin value. The contract must state how clients discover the new active session and reject cached results from other sessions, and validate on every read. Do not persist results across relaunch.

Reliability checks for current fixes are technical adapter validation, not a claim about geographic accuracy: reject invalid coordinates, invalid/negative accuracy, old/future fixes and unusably imprecise fixes; document chosen bounds and test them. Use native requestLocation, no continuous tracking. Keep configuration load failure safe. Snapshot publication failure must not silently claim downstream success.

## Verification

- `env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test` — all existing and new tests pass, every matrix row has executed evidence.
- `env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift build -c release` and `scripts/build-app.sh` — product compiles/packages.
- `codesign --verify --deep --strict build/CommutePeek.app` and `git diff --check` — pass.
- Run a bounded real fixed-origin car/transit diagnostic using public Stuttgart endpoints (no personal route input or current-location permission), record actual success or unsupported outcome; keep provider-derived results temporary/backup-excluded. No new test fixture with live ETA history.
- Observe native launch/lifecycle if desktop access works. Record unavailable native permission, real five-configured-route, sleep/wake/outage or UI checks explicitly; synthetic evidence is distinct. No supported-release, broad coverage or user acceptance claim.

### Execution record — 12 December 2026

Implemented policy/producer/snapshot and native adapters without changing the frozen intent or existing eleven model tests. A bounded native-adapter subtask supplied the two adapters and location reliability tests; the complete producer/policy integration and final verification were performed by the implementing agent.

Review/matrix audit: exact time, trend, transit, movement, session, isolation and sharing cases are covered by controlled tests (EstimatePolicyTests, EstimateProducerTests, ResultSnapshotTests and CurrentLocationTests). A queued old route could initially adopt a newly changed revision; the regression test exposed this and the producer now validates current journey before issuing work. Shutdown-race inspection found deferred publication could recreate the snapshot after purge; publication now stops permanently after shutdown. Semantic invalidation requests adapter cancellation and revision fences independently reject late completions. Publication failures attempt obsolete-file purge and remain observable.

Verification: `swift test` passed 18 XCTest cases plus all11 existing Swift Testing model tests. `swift build -c release`, `scripts/build-app.sh`, strict/deep codesign verification and `git diff --check` passed. Native public Stuttgart Hauptbahnhof→Flughafen sequential car/transit diagnostic succeeded; only success flags recorded, no ETA history. Launched packaged app, observed running executable and schema1/session/zero-route snapshot, requested normal quit and verified snapshot removal. No runtime location prompts accepted or system network/location settings changed.

A System Events process-name inspection produced no output and was terminated as stuck; process/snapshot inspection supplied bounded lifecycle evidence instead. No visual, native permission, real five-configured-route, sleep/wake, outage or daily-use acceptance is claimed. No server/watchers remain. Apple applicability/display/cache permission remains unresolved under legal deferral. Native glance consumers and App Group integration remain later scope.

### Final verification and matrix audit — 12 December 2026

Primary-agent full verification after review patches: 23 XCTest cases plus all 11 existing Swift Testing model tests passed (34 total). Existing accepted result tests remain unchanged. Release build/package, strict/deep codesign verification and whitespace check passed. The original implementation is locally committed; review fixes and this record are committed separately. No push.

| Matrix row | Executed passing evidence |
|---|---|
| Producer / fixed-current isolation | `testFiveSequentialIsolationFailureRecoveryExpiryAndRestart`, `testTechnicalReliabilityBounds`; timer/wake integration inspected, real five-configured-route and wake trials remain unverified |
| Success/error/recovery and obsolete callbacks | `testFiveSequentialIsolationFailureRecoveryExpiryAndRestart`, `testRenameReorderEditDeleteFenceAndPublicationFailure`, `testShutdownRejectsCallbackAndRemovesPayload`, unchanged accepted result suite |
| Exact time bounds | `testTimeBoundsFailClosed`, `testReaderSessionFreshnessExpiryPastDepartureAndPurge`, failure/recovery producer test |
| Transit same-response basis | `testTransitSameResponseAndMissingDeparture`, unchanged departure-boundary test; one public native driving/transit connection succeeded, not broad coverage |
| Trend window | `testFivePriorUnroundedAndTolerance`, `testGapAgeAndTimestampReset`, `testPriorSampleAgeUsesEvaluationTimeIncludingProviderLatency`, `testFixedAnchorAccumulatedMovementAndStaleBasisReset` |
| Movement and unknown origin | `testFixedAnchorAccumulatedMovementAndStaleBasisReset`, `testUnknownThenMovementInvalidatesBeforeFailedProvider`, `testMovedOriginIsPublishedBeforeSuspendedProviderCompletes` |
| Sharing/session/expiry/concurrency | `testReaderSessionFreshnessExpiryPastDepartureAndPurge`, `testCoordinatedConcurrentPublicationSurvivesOldSessionCleanup`, `testHostAbsentInitialLoadingExpiresAtSnapshotFreshnessBoundary`, `testExpiryCleanupDoesNotRenewLoadingFreshness`, shutdown/publication-error producer tests |

Remaining evidence limits: native permission/recovery prompts, a real five-configured-route scheduler, actual sleep/wake/outage regressions and visual/accessibility interactions were not established by these synthetic checks. Native launch/normal-quit snapshot lifecycle and a bounded public-route native diagnostic were observed by the implementer. Apple display/cache permission remains deferred, not cleared. Native surfaces belong to 4.1/4.2; built is not user acceptance.
