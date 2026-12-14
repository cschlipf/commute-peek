---
title: Implement the Large route widget from Design 16
type: feature
ticket: ''
created: 2026-12-13
status: built
baseline_revision: '7f96a63b3b2c87e0141a750d401511c087b42d13'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
 - AGENTS.md
 - _bmad-output/design-direction-commutepeek/large-widget-design-16.md
 - _bmad-output/design-direction-commutepeek/current-mock.md
 - _bmad-output/design-direction-commutepeek/DESIGN.md
 - _bmad-output/initiative-commutepeek-mvp/tickets/epic-shared-estimates/result-sharing-contract.md
---

<frozen-after-approval reason="user explicitly requested Sally's Large design as the next implementation">

## Intent

Implement Sally's Large widget Design 16 as a third size of the existing CommutePeek gallery entry. It automatically shows all saved routes, up to five, in persisted order, with header/count and five compact full-width rows. This follows the completed order-based Small/Medium and Maps-only changes. No stars, selectors, management actions, refresh controls, scrolling or decorative map in the widget.

The latest user decisions override older wording in Design 16: Small uses first route, Medium first two; no independent selection. First calculation uses Loading... consistently with the explicit prior user request, not the board's older Calculating example. All row clicks with valid handoff open Maps only; unavailable rows remain readable with no management fallback.

## Boundaries & Constraints

Keep retained CommutePeekSmall kind, one static Widget configuration, Small/Medium layout and route-order behavior. Reuse shared session/revision/captured-origin fences, freshness/retention/trend rules, time/duration formatting and full help/AX. No network/location call from widgets, new data history, or legal-policy claim. Route-specific errors/timestamps remain isolated.

Match Design 16 hierarchy using semantic native colors/system text: header 13pt with actual saved count, row names ~16 semibold, protected right duration/trend, combined origin/departure ~11, per-route status ~10. Truncate names/origin independently before duration or complete next-day departure. Allocate error summary separately from successful time/Not current so long errors cannot consume it. Use native WidgetKit margins; static 358x382 is illustrative. Adapt compact spacing so five error rows fit without scrolling. No misleading global Updated time.

No blank selectable slots for fewer routes. Zero routes: No saved routes and guidance to add via Edit Routes in menu; storage failure distinct with no false count. Full route name/mode/duration/origin/departure/trend comparison/error/success time remain accessible. Driving trend colors supplement arrow; transit neutral.

Do not change personal routes/order, remove existing widgets, grant permissions or reset global caches. Preserve unrelated brief/Sally review artifacts. Sally's three new Design16 artifacts and pending Large current-mock paragraph are authorized inputs to include with this change. Bump shared build to 5; clean signed build and full-bundle staged installer remain. No push or remote messages. Actual native UI uses CUA.

## I/O & Edge-Case Matrix

| Scenario | Expected behavior |
|---|---|
| 0/1/2/5 saved routes | Accurate header/count; only actual rows, no placeholders. Empty/setup and storage error distinct. |
| Five mixed current/previous/error/loading rows | Each row retains own state/time; no stale trend/departure, invented time or duration. Loading... for initial state. |
| Long names/origins, hour durations, next-day times | Name/origin truncates, protected duration and combined departure/date fit; full text in help/AX. |
| Reorder/delete/rename/semantic edit or cached entry | Large reads current saved order/config; no obsolete entry IDs or removed route link. New revision cannot borrow old result. |
| Valid/expired/unavailable link | Own valid Maps link per row; no editor fallback. Old-session data rejected as before. |
| Light/dark/tint | Native semantic contrast; meaning survives without color. No native tint/VoiceOver pass inferred from static renders. |
| Native gallery | Small/Medium/Large sizes under one entry, no route chooser. Existing kind retained. |

</frozen-after-approval>

## Code Map

- `Sources/CommutePeekWidget/CommutePeekWidget.swift`: static provider/date+session entries are ready. Add systemLarge and family dispatch; resolve up to five current routes. Add pure LargeWidgetContent suitable for isolated rendering. Reuse WidgetOrigin, GuardedMapsRow and common formatting; factor a compact row only where it avoids duplicated formatting/policy. Keep Small/Medium unchanged.
- `Sources/CommutePeekModel/WidgetRouteSelection.swift`: orderedWidgetContents currently clamps request to two. Extend to five without changing snapshot-first/config-last, per-row revision/session validation or Medium's honest missing-second guidance. Large filters out missing positions rather than drawing placeholders; retain true storage failure and correct count. Add a small projection helper only if it improves deterministic tests, no speculative layers.
- `Tests/CommutePeekModelTests/WidgetRouteSelectionTests.swift`: expand 0/1/2/5/reorder/restart/delete/revision/session/storage coverage for five reads. Existing GlancePresentation/Maps model tests cover shared error/trend/fences; don't duplicate policy implementation in new tests.
- `scripts/widget-render-check.swift`, `scripts/check-widget-renders.sh`: add actual Large content renders at design-size frame with native-like insets: light/dark five success; mixed; all five long errors; 0/1/2; long origin next-day dates; no-departure/loading. Use synthetic values only, no production shared container/query. Inspect final PNGs visually, not just file generation.
- `CommutePeek.xcodeproj/project.pbxproj`: matching build 5. README/current-mock/result-sharing contract: reflect Large all saved routes, preserve latest no-selector ordering. Design16 MD/PNG/render source may be committed as provided; do not overwrite Sally's source/mock image.

## Tasks & Acceptance

- [x] Add Large family and ordered five-route projection/content, preserving Small/Medium and Maps-only behavior.
- [x] Implement compact header/row/error/empty/accessibility hierarchy from Design16.
- [x] Expand meaningful order tests and actual-content synthetic Large light/dark/mixed/long-error renders; inspect outputs.
- [x] Clean signed build5, tests/sign/metadata checks and independent review.
- [x] Coordinator installs/launches and attempts actual Large gallery/add/render/Maps checks without changing saved routes.

WHEN Large is displayed, it shall show all saved routes in order, at most five, with their own state/time and a Maps-only link only when valid. WHEN fewer exist, only actual rows shall be rendered. WHEN no routes exist, clear setup guidance shall replace the rows. WHEN widget family is selected, Large shall be another size of the same static entry.

## Implementation Notes

Risk medium: dense five-row geometry and per-row state require real content renders. User authorized continuation without routine approvals. Current native widgets have cached older chooser/result content despite signed build4/static metadata; do not hide that uncertainty or reset unrelated system state to force a pass. Coordinator handles installation/UI; implementer must not install/launch or modify real route data.

## Plan Change Log

## Review Triage Log

Independent quick review of the final code/renders reported no actionable findings. Native WidgetKit geometry/tint/VoiceOver/Maps interaction were explicitly outside that inspection.

## Verification

- `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test` — surviving suite and expanded five-route order regressions pass.
- `scripts/build-app.sh clean`; `codesign --verify --deep --strict build/CommutePeek.app` — clean signed build5, no retired route App Intent metadata.
- `scripts/check-widget-renders.sh /tmp/commutepeek-large-renders` — Small/Medium regressions and isolated actual Large content cases. Inspect five mixed/errors and 0/1/2 light/dark images for clipping.
- Coordinator uses staged installer and CUA to verify native Large visibility/add/content and Maps-only interaction where surfaces allow. Report actual OS cache/access limits separately. No installation or app launch by implementer.

### Implementation verification — December 13, 2026

- Implemented Large under retained static `CommutePeekSmall` kind; five ordered validated projections, actual saved-row count, no placeholder rows, separate empty/storage states, guarded Maps-only row links and full help/AX including mode. Small/Medium content and behavior retained.
- `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test`: passed, 32 model XCTest + 8 app XCTest + 11 Swift Testing tests; five-position 0/1/2/5, reorder/delete/restart, sessions, cosmetic/semantic edit and storage regressions.
- `scripts/check-widget-renders.sh /tmp/commutepeek-large-renders`: passed, 40 synthetic actual-content renders. Visually inspected Large mixed/light/dark, five long errors/light/dark, one/two/empty, loading and protected next-day departure. Errors retain their own last-success/Not current line; sparse rows stay compact at top. System locale produced native 24h dates in these renders; UI labels remain US English. No production container read.
- Initial clean reported build directory ownership missing. Applied Xcode's documented `com.apple.xcode.CreatedByBuildSystem` marker to the generated `build` directory; rerun clean signed build succeeded. `codesign --verify --deep --strict build/CommutePeek.app` passed; host/extension build 5; no `Metadata.appintents` directories. `git diff --check` passed.
- No installation, app launch, saved-route modification, permission change or system cache reset performed by implementer. No servers/watchers started; all checks finished. Independent review and coordinator native gallery/add/render/Maps verification remain separate pending evidence.

### Coordinator layout check

Independent inspection of five-error renders found the four text lines too close to the divider at the 62pt row limit. Reduced the Large row's internal spacing (1pt between content groups, 0pt between error/success status) to protect the successful timestamp baseline without shrinking route names or adding scrolling. Refreshed renders and signed build follow this adjustment.

### Coordinator final verification

- Corrected two render fixtures to construct distinct IDs for all five rows. All 40 final synthetic renders passed. Independently inspected mixed, five long errors, sparse one-route and protected next-day origin cases. Final reduced spacing keeps every successful timestamp and Not current above the divider.
- Final signed build after the layout adjustment passed; strict installed signature verification passed after staged whole-bundle replacement. Installed host and extension both report build 5; no retired Metadata.appintents remains. No real routes/order/preferences or widget placements were edited or deleted.
- The full data/controller suite passed 51 tests (32 model XCTest, 8 app XCTest, 11 Swift Testing); subsequent change was only Large row spacing, checked by regenerated actual-content renders and signed build. No broader repeated policy testing was needed.
- Native attempt: Notification Center and WidgetKit Simulator returned cgWindowNotFound; Finder exposed a disabled desktop and right-click returned AXError.illegalArgument. Host windowless launch returned timeoutReached. These are concrete tool-access limits, not evidence of a locked screen, app crash, missing Large family or successful native UI test. Native Large gallery/add/render/per-row Maps, tint and spoken VoiceOver remain unverified. No system cache/permission changes or forced widget removal were used.
- Prior ordered-route/Maps-only implementation remains committed separately at 7f96a63b3b2c87e0141a750d401511c087b42d13. No native Maps-only pass is invented from the earlier unchanged Maps snapshot after an attempted widget click.
- All build/render/test jobs finished, no servers/watchers remain. The installed utility is intentionally left running. Unrelated brief edit and Sally's UX review folder remain outside this commit.

### Native verification retry — December 14, 2026

#### Widgets

- Notification Center access by bundle identifier repeatedly returned `timeoutReached`. Finder's desktop accessibility tree was available, but its screenshot contained no widget surface and a coordinate right-click returned `noWindowsAvailable`. SystemUIServer access also returned `timeoutReached`.
- Consequently Small/Medium/Large native content, gallery availability and absence of the old configuration chooser remain unverified. These errors do not establish that the screen is locked or the app is broken. No widget placement, saved route, permission or system cache was changed.

#### Maps-only clicks

- Maps itself was accessible and showed its normal Places/Recents view. No accessible widget or menu-bar route action was available to initiate the handoff, so this retry did not execute a widget click or establish a native Maps-only pass. Existing automated handoff checks remain separate evidence.
