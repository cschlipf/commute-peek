---
title: Fix Sally's seven UX review issues
type: bugfix
ticket: ''
created: 2026-12-13
status: built
baseline_revision: 'aa7e63a9956c4a1cb08402c4b09761771a2a9b08'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
 - AGENTS.md
 - _bmad-output/ux-review-2026-12-13/review.md
 - _bmad-output/ux-review-2026-12-13/issue-01.md
 - _bmad-output/ux-review-2026-12-13/issue-02.md
 - _bmad-output/ux-review-2026-12-13/issue-03.md
 - _bmad-output/ux-review-2026-12-13/issue-04.md
 - _bmad-output/ux-review-2026-12-13/issue-05.md
 - _bmad-output/ux-review-2026-12-13/issue-06.md
 - _bmad-output/ux-review-2026-12-13/issue-07.md
 - _bmad-output/design-direction-commutepeek/current-mock.md
---

<frozen-after-approval reason="user requested all logged fixes; prior authorization covers autonomous implementation">

## Intent

Resolve the seven concrete issues in Sally's December 13 UX review (GitHub #1–#7) as one mock-conformance correction. Success means protected widget timestamps/departures, truthful selection recovery, retained mode identity, accurate removal consequences, stronger list hierarchy and understandable trends.

## Boundaries & Constraints

Always retain shared freshness/error/loading semantics, identity/session fences, independent menu/widget selections, no silent widget replacement, trend suppression, neutral transit arrows and supplementary driving colors. UI remains US English; trend descriptions should be localization-ready with the existing string approach, without adding translation scope. Keep Maps and star distinct actions, accessible help, neutral edit/remove icons with equal 32pt targets, persisted drag ordering and discoverable keyboard alternatives.

Never modify personal saved routes, induce outages or change permissions. Synthetic test/render data must be isolated from production storage and must not query Apple services. Preserve the unrelated brief edit and Sally's existing untracked review folder; do not stage either. No push or remote issue changes. No settings feature. Native screenshots may contain private endpoints: keep them out of Git/public uploads. Distinguish source checks, isolated SwiftUI renders, and actual WidgetKit/VoiceOver observations honestly.

## I/O & Edge-Case Matrix

| Issue | Input/state | Required outcome |
|---|---|---|
| #1 | Small widget retained success + generic, denied or throttled error | Dedicated last-success timestamp and Not current allocation; error summary separately bounded. Full error accessible/in app. No previous success: no invented date/duration; no stale departure/trend. |
| #2 | Small/medium long fixed/current origin, valid/missing/next-day departure | One horizontal origin/departure row. Truncate origin independently, protect complete departure/date, retain full help/AX. Never a separate departure line. |
| #3 | Driving/transit failed or outdated menu label, retained or absent success | Keep transport icon and add distinct warning beside Last duration/Unavailable. Trend remains suppressed; help includes route/error/successful date. |
| #4 | Small widget no selection, deleted selected ID with alternatives, no saved routes, storage failure | Distinct setup/replacement/empty/storage guidance. Deleted ID never silently replaced. Medium valid slot survives missing other slot. Use synthetic configs/sessions. |
| #5 | Remove selected first/middle/last route, nonselected route, only remaining route | Confirmation accurately explains next saved route (prefer name), wrap, or empty icon state only when affected. Nonselected deletion must not imply selection change. Cancel/destructive Remove retained. |
| #6 | Default/five-route/long-name list | Explicit 16pt semibold route names and secondary summary. One compact leading reorder affordance instead of competing leading/trailing controls. Retain drag and discoverable keyboard Move Up/Down plus neutral edit/remove targets. |
| #7 | Increasing/decreasing/stable/no trend | Semantic description compares travel time with five preceding comparable estimates. Include in explicit popover/widget link AX values and discoverable help. Missing/loading/error trend never announced as steady. |

</frozen-after-approval>

## Code Map

- `Sources/CommutePeekModel/GlancePresentation.swift`: common presentation strings, status and trend. Centralize semantic trend and accessible summary; separate timestamp/status from bounded widget error summary where useful. Preserve all policy calculations.
- `Sources/CommutePeekWidget/CommutePeekWidget.swift`: small currently combines status in 3 lines; WidgetOrigin uses a rejected VStack fallback; nil glance conflates failures. Keep pure content independently renderable with synthetic GlancePresentation and recovery state, separate actual shared-container read errors from missing selection. Existing medium slots preserve IDs. Do not copy production data into fixtures.
- `Sources/CommutePeekModel/WidgetRouteSelection.swift` and tests: selection state/copy can live here for deterministic coverage of setup/missing/empty/storage states.
- `Sources/CommutePeekApp/CommutePeekApp.swift`: menu icon warning replaces mode. Add warning alongside mode; use semantic trend help.
- `Sources/CommutePeekApp/GlanceViews.swift`: explicit AX/help currently omits trend; reuse common description.
- `Sources/CommutePeekApp/RoutesView.swift`: currently no selected-menu context; pass current selection from both construction sites (App scene and ProducerController.showRoutes). Confirmation needs shared fallback logic matching MenuRouteSelection reconciliation. Consolidate only that selection algorithm if needed to prevent message/behavior drift.
- `Sources/CommutePeekModel/MenuRouteSelection.swift`: durable selection/fallback; use same next/wrap rule in confirmation and reconciliation; preserve write-before-display failure handling.
- Existing model/app tests plus focused new regression tests cover meaningful selection/state/trend branches; no tests that just grep UI source.

## Tasks & Acceptance

- [x] Fix widget status allocation, one-line origin/departure and distinct recovery states (#1/#2/#4).
- [x] Preserve transport icon and expose semantic trend help/AX across surfaces (#3/#7).
- [x] Correct selection-aware removal copy and compact accessible management hierarchy (#5/#6).
- [x] Add regression coverage and isolated small/medium size rendering checks using synthetic data where feasible; include generic/denied/throttled error, long/next-day origin, selected/deleted/empty/storage and no-trend cases.
- [x] Run tests/signed build, review, install and attempt native management verification without deleting personal routes.

WHEN errors render in small widgets, successful time and Not current shall remain separately visible. WHEN departure exists, origin and full departure shall share one line. WHEN selected route removal is requested, the message shall agree with actual next/wrap/empty behavior. WHEN a trend exists, help and accessibility shall explain its meaning/basis. WHEN no trend exists, the UI shall not announce steady.

## Implementation Notes

Risk medium: layout/selection messaging spans host and extension. Full route; expected over 100 changed lines. Existing review evidence contains source findings and native limitations, not seven independently captured native defects. User explicitly requests the logged batch; no routine approval needed.

## Plan Change Log

## Review Triage Log

Independent quick review reported no actionable findings. Coordinator also inspected the shared state/fallback changes and key synthetic renders. No code-review issue was deferred.

## Verification

- `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test` — all focused regressions and existing tests pass.
- `scripts/build-app.sh` and `codesign --verify --deep --strict build/CommutePeek.app` — signed app/extension compile and verify.
- Isolated synthetic render/check harness if feasible: exact small/medium dimensions; report whether standard SwiftUI only or actual WidgetKit. No fixtures written to user shared container.
- Coordinator handles installation (`scripts/install-app.sh`) and CUA native management/reorder-menu/removal-Cancel checks. Do not install or relaunch from implementer. No personal-route deletion/reordering during checks.


### Implementation verification — December 13, 2026

- Implemented #1–#7 in shared presentation/selection, app views and small/medium widget content. No freshness, trend calculation, identity/session policy, Maps/star actions or persisted reorder behavior changed.
- Added regression coverage for semantic increasing/decreasing/stable descriptions; current/no-trend, loading, first-failure and retained generic/denied/throttled states; selected first/middle/last/wrap/only-route removal copy matching reconciliation; synthetic setup/missing/empty/storage/duplicate widget states, with a matching-session ETA/trend preserved in the unaffected medium slot.
- `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test`: passed, 43 XCTest tests plus 11 Swift Testing tests, zero failures. `scripts/build-app.sh`: signed app and extension build passed. `codesign --verify --deep --strict build/CommutePeek.app`: passed. `git diff --check`: passed.
- Added `scripts/check-widget-renders.sh` and `scripts/widget-render-check.swift`. The isolated harness builds the actual pure content views and renders 22 synthetic images at 170 × 170 / 364 × 170 pt, 2× scale, with 16pt content insets. Generic/denied/throttled retained errors, first failure, long/current origin with next-day departure, missing departure/no trend, choose/deleted/empty/storage guidance are covered. Output is `/tmp/commutepeek-widget-renders/`, outside Git. No shared-container reads, Apple service queries or production fixture writes occur in the harness.
- Visual inspection (implementer and coordinator): full retained duration, successful timestamp and Not current fit independently of bounded concrete errors; next-day departure remains on the origin line; replacement guidance leaves the other medium route visible. First-failure state contains no invented successful date. These are standard SwiftUI images, **not actual WidgetKit hosting, system tint or spoken VoiceOver observations**.
- Source review completed against the plan, preserving the existing fallback algorithm and write-before-display behavior. Installation and native management/reorder-menu/removal-Cancel checks remain with the coordinator. No personal routes were changed; no installation or relaunch was performed by the implementer. No push, staging or remote issue changes.

### Coordinator verification — December 13, 2026

- Installed the final signed bundle using `scripts/install-app.sh`; installed strict/deep signature verification passed. Launched the installed path through CUA and observed the two existing routes. No saved configuration was edited.
- Native default-window screenshot confirms explicit stronger route names, secondary summaries, one compact leading reorder handle/menu and equal trailing edit/remove icon targets. The old competing trailing reorder control is absent.
- Opened selected-route removal confirmation: the actual replacement route name and menu-bar consequence were present. Canceled. Opened nonselected-route confirmation: only removal was described, no false menu-bar change. Canceled. Both routes remain present.
- Opened the first route's leading menu: Move Up disabled, Move Down enabled. Keyboard Down/Escape dismissed without reordering. Actual drag, full keyboard focus traversal and spoken VoiceOver were not asserted from this check.
- Independently inspected generic/denied/throttled retained-error small renders, first-failure, long-origin next-day and missing-departure states, and mixed valid/deleted medium render. Timestamp and Not current remain visible independently of error truncation; one-line complete departure/date is protected; first failure has no successful timestamp.
- Matrix audit: #1/#2 use isolated actual-content SwiftUI renders plus presentation regressions; #3 is directly inspected mode-plus-warning source with existing trend/error tests; #4 uses temporary configuration and matching-session result tests; #5 uses next/wrap/only-route reconciliation tests and native selected/nonselected Cancel checks; #6 uses native default-list/menu checks, with five-route/long-name/drag observations still pending; #7 covers semantic strings and absent indicators in tests and explicit app/widget help/AX wiring in review.
- Remaining verification limits: real populated WidgetKit hosting/system tint, status-item error geometry, five-route/long-name native list and spoken VoiceOver were not observed in this run. Implementation fixes for all seven are built; this record does not close daily-use acceptance or claim these native checks passed.
- No push or remote issue changes. Existing brief edit and Sally's review folder remain unstaged. Synthetic PNG output is outside Git; no private endpoint screenshots were saved in the repository.
