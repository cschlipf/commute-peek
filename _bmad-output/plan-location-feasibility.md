---
title: Current location feasibility with independent fixed origins
type: feature
ticket: ''
created: '2026-12-12'
status: built
baseline_revision: NO_VCS
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
  - AGENTS.md
  - _bmad-output/brief-commutepeek/brief-commutepeek.md
---
<frozen-after-approval>
## Intent
User says Weiter after recommending current-location support. Extend the existing disposable native spike so a blank per-entry fixed origin uses a one-shot current Mac location, and denied/unavailable location only affects those entries. Success is tested state/selection logic, signed build and fixed-origin regression, followed by user-controlled live permission trial. Existing authorization to complete reversible work persists; do not ask for intermediate plan approval.

## Boundaries
Keep Personal Team, sandbox, current group, single producer, latest-only shared storage, transient addresses and no persistent coordinates/history. No third-party providers, system permission resets, settings changes, Always access, continuous tracking, or background location capability. Widget stays read-only and never requests location. Legal review deferred. Preserve all trend/departure behavior. No release configuration UI or saved-target scheduler.

## Behavior
Spike still has car/transit entries toward one destination. Give each its own editable optional fixed origin (explicitly label blank=current location). This two-entry setup demonstrates independence without pretending to implement arbitrary saved destinations. Explicit user Refresh starts configuration; timer should not request unknown permissions on launch or by itself. A foreground explicit action may request WhenInUse permission; never grant it programmatically. Add proper macOS usage text and host-only location entitlement (and when-in-use text if SDK requires), no widget permission.

For each refresh, capture both origins and destination. Fixed origins bypass location service entirely. If any blank origin exists, obtain at most one fix for that refresh using CoreLocation one-shot async with main-thread delegate and bounded timeout20sec. NotDetermined on automatic refresh returns actionable unavailable without prompting. Denied/restricted/services disabled or unavailable/timeout return Set an origin or enable location access for affected entries, clearing their comparison. Other fixed-origin entries must still query successfully. Do not retain a previous fix as an invisible fallback. Reject fixes older than120sec or future-dated beyond5sec, invalid coordinates, negative horizontal accuracy, or accuracy worse than1000m (provisional spike policy). Explicit Refresh after permission decision must work without restart.

Use resolved coordinates as MapKit origin without reverse-geocoding requirement. In-memory per-entry captured Maps handoff must preserve actual resolved origin and destination/mode; never use current-location-at-click for an older result. No coordinate output/log/storage. Loaded snapshots have no Maps link until origin binding known. Avoid printing coordinates in tests.

Trend comparability: fixed origins as before. For moving origins retain a per-entry comparison anchor in memory; reset if fix moves more than250m from anchor, or switches fixed/current, destination/mode changes, or fails. Within anchor distance use a stable route identity to permit five-prior warmup. Mark250m as provisional. Inputs edited during await must not seed new history or leave pre-reset arrows. Coordinate anchors must not enter shared snapshot. Keep snapshot fields backward-compatible.
</frozen-after-approval>

## Code Map
All under spikes/commutepeek-feasibility/native/:
- Host.swift: Producer currently one origin string/destination, shared per-result endpoint binding, sequential ETA, history reset and endpoint-change guard. Refactor to per-mode origins, per-result bindings, independent per-mode failures and explicit/automatic refresh source. Existing diagnostic fixtures must never trigger permission requests.
- Shared.swift: Estimate/TrendHistory and pure validation/selection/movement policies suitable for deterministic SelfCheck without CoreLocation runtime. Existing MapKit URL helper may accept coordinate string in memory only.
- New Location.swift if useful: CLLocationManager delegate adapter with continuation completed once, timeout/cancellation/authorization callbacks. Register host source in xcodeproj; never widget.
- Host-Info.plist and Host.entitlements: usage description and location sandbox access only.
- SelfCheck.swift/check.sh: deterministic policies, failure independence and captured-origin binding checks. Meaningful tests of behavior not only static text assertions.
- README.md: instructions and observed vs unverified states.

## Tasks & Acceptance
- [x] Implement one-shot location source and host privacy configuration.
- [x] Per-entry optional fixed origins, independent failure and captured Maps origins.
- [x] Movement-aware bounded trend reset with injected policies.
- [x] Deterministic checks, signed build and runtime preparation documentation.
WHEN fixed origins exist for all entries, no location request shall occur. WHEN only one blank-origin entry lacks location, fixed-origin entry shall remain eligible for routing. WHEN permission is unknown on timer, system shall not prompt. WHEN location fails, corresponding entry shall show actionable unavailable, not old ETA. WHEN a valid fix exists, request origin and Maps handoff shall use captured same fix. WHEN movement exceeds anchor threshold, no trend shall be emitted until warmup again. WHEN fix is too old/inaccurate/invalid, it shall not be routed. WHEN app is quit, no tracking service shall remain.

## Design Notes
Use one origin field per existing mode to keep spike small; shared K15t destination stays. CoreLocation adapter behind injectable async function/selection policy enables synthetic allowed/denied/timeout/fixed-independence checks without changing OS permissions. Existing sequential requests and throttle-stop remain. Failures for one entry must not blanket overwrite the other.

## Implementation Notes
NO_VCS; immediate baseline /tmp/commuter-location-baseline.json. Parent owns live UI and user permission handoff. Implementer must not launch app or change OS permissions. SDK sources may be inspected; official docs: requestLocation one-shot, NSLocationUsageDescription for macOS, location entitlement. Build only.

## Plan Change Log

## Review Triage Log

### 2026-12-12 — Quick review
- Two findings, both medium/patch; zero deferred.
- Stale fix after slow geocoding/previous ETA: confirmed no late check existed. Added validity check immediately before calculateETA; invalid fix produces actionable unavailable and removes Maps binding. Comparison resets through existing invalid-result path.
- Reset arrow shared inconsistently: confirmed host-only mutation left widget snapshot unchanged. invalidate now writes updated snapshot and reloads widget only when an arrow changed; write failure diagnostic remains explicit.
- Follow-up inspection of both fixes: No findings. check.sh and signed build rerun successfully.


## Verification
- bash spikes/commutepeek-feasibility/native/check.sh: previous checks and new stale/invalid/future/inaccurate fix, selection, movement threshold, fixed bypass/independence and permission-no-auto-prompt behavior pass.
- Signed xcodebuild same existing desktop DerivedData path, DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer. BUILD SUCCEEDED.
- Parent fixed-origin real route refresh must work without invoking location permission, update desktop, then stop host. Permission trial only when user can handle prompt; record untested until observed.

## Completion result

Built. Deterministic checks independently pass, signed build succeeds, fixed-origin host and desktop regression observed without permission prompt. Same entry timestamp/values and fixed Maps endpoints verified. Final patched build prepared for mixed live test: car fixed home, transit origin blank, destination K15t. New process has not been refreshed, so timer is not configured and no location request or route polling has started. User must click Refresh and decide the native permission prompt. Real permission/current-fix/movement outcomes remain unverified. Swift5 actor-conformance warning remains a Swift6 migration limitation; no Swift6 compatibility claimed. No Git repository, no commit.


### Live allowed-path follow-up
User granted location permission. At11:54 host produced car52min from fixed origin and transit121min/Leave at12:44 from actual captured location fix. Actual desktop matched at24/23sec age. Host and simulator then stopped. Allowed-path result recorded in location-verification.md; denied/services-disabled/physical movement still unverified live.
