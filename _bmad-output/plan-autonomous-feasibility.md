---
title: Autonomous feasibility additions
type: feature
ticket: ''
created: '2026-12-12'
status: built
baseline_revision: NO_VCS
route: full
route_source: auto
risk: low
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
User authorizes all remaining feasibility steps requiring no user interaction, together. Extend disposable native spike with trend and same-response transit departure; prove boundaries, resets, failure and capacity. No further approval needed for authorized reversible spike work. Not full product implementation.

## Boundaries
Free Personal Team and sandbox remain; same team-prefixed group and Xcode DerivedData. Single producer, stop on throttling, no provider additions or legal claim. Legal review stays deferred. Never change OS/network/security/power settings, prompt location, persist history or endpoints, or claim synthetic faults prove real offline behavior. No release implementation/configuration UI. Known home→K15t live route; different destinations/five entries are synthetic evidence only.

## Behavior
SC-7: Compare current unrounded arrival-minus-request duration to arithmetic mean of five preceding valid comparable durations, current excluded. Tolerance max(120 seconds, 5 percent of mean); equality stable. Fewer than five, failed, missing or stale current: no arrow. In-memory host-only bounded history (five prior samples per route), no history on disk. Optional trend in latest snapshot for shared display; suppress expired/unavailable. Reset endpoint/mode changes and invalid result. Provisional spike policies: past sample maximum age 35 minutes, consecutive gap greater than ten minutes resets. Exact fixed-endpoint identity only; moving-origin threshold remains untested. These are provisional, not approved product policy.

SC-8: Capture expectedDepartureDate from same transit ETAResponse as expectedArrivalDate. Optional fields decode old snapshots. Both surfaces display Leave at HH:mm for fresh valid transit only; missing/invalid/past departure unavailable, never station time. No Leave at for car. Suppress stale trend/departure. Add future widget timeline transition one second after valid departure, as well as existing request-age expiry, to invalidate past leave-time automatically.

Label synthetic fixtures explicitly. Exercise two different destination labels and five identities/modes, ↑ ↓ → and missing data, transit departure and errors. Medium widget must bound visible subset and show remaining count if five would clip. Never claim all five visible. Restore genuine results and quit host after runtime tests.
</frozen-after-approval>

## Code Map
- Shared.swift: Codable Estimate, display, expiry planner and atomic store. Add optional backward-compatible departure/trend, pure bounded comparison/history and shared availability-aware presentation here; no Xcode project changes.
- Host.swift: Producer refresh resolves fixed endpoints sequentially, captures resultEndpoints, stops on throttle; add same-response departure and trend. Existing fixture modes and shared HostView/MenuBarExtra reuse shared presentation.
- Widget.swift: read-only provider, expiry dates and shared display; no routing. Medium layout honest subset/count.
- SelfCheck.swift: deterministic check executable with temp store/fixed date. Expand behavioral checks.
- README.md: instructions and honest limitations.
All paths under spikes/commutepeek-feasibility/native/.

## Tasks & Acceptance
- [x] Add optional data fields, comparison/history and presentation.
- [x] Integrate actual transit departure/trend in producer and surfaces.
- [x] Add labelled five-entry fixture and behavioral checks.
- [x] Run check.sh and signed build; document.
WHEN five comparable priors exist, both surfaces shall use same result. WHEN invalid/stale/reset, no arrow. WHEN transit response has future departure, pair it with same ETA. WHEN departure passes, widget shall schedule reevaluation. WHEN old snapshot loads, optional fields shall decode successfully.

## Implementation Notes
NO_VCS; immediate baseline /tmp/commuter-autonomous-baseline.json. Parent owns live tests/restoration. Implementer may build but must not run fixtures or host. User explicitly authorized all noninteractive steps; no new approvals.

## Plan Change Log

## Review Triage Log

### 2026-12-12 — Quick review
- One finding: medium, patch. Endpoint edit during transit await could leave an already computed car trend in the final snapshot after history reset. Verified accumulated entry survived reset. Implementer added a final endpoint check clearing all entry trends when captured/current endpoints differ. Preserved original result endpoint binding. Source inspected; check.sh and signed build rerun successfully. No deferred findings. No high findings.


## Verification
- bash spikes/commutepeek-feasibility/native/check.sh: threshold equality/directions/current exclusion/warmup/stale/error/reset/gap/TTL/bounded histories/legacy decoding/departure expiry/five-entry round trip all pass.
- Signed xcodebuild with DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer and existing desktop DerivedData path /Users/cschlipf/Library/Developer/Xcode/DerivedData/CommuterSpike-fpqthyefcmhpxbaiaponbnmhqsjk: BUILD SUCCEEDED. Parent owns runtime.

## Completion result

Built. Deterministic checks pass; signed desktop-path BUILD SUCCEEDED after review patch. No Git repository, no commit. Five-entry actual desktop rendering showed two visible entries with ↑/↓, Leave at and +3 count; companion showed all five including stable/missing/error. With host stopped, departure automatically became unavailable at observed fixture age 1:39 (scheduled age 1:31). Synthetic error then propagated without arrows/departure. Genuine 11:29 results restored: car52min, transit107min incl waiting, Leave at11:43 matched host and desktop at ages6/5sec. Host and simulator confirmed stopped. See autonomous-feasibility-verification.md for coverage and remaining checks. No extra review pass required for this one corrected medium issue.
