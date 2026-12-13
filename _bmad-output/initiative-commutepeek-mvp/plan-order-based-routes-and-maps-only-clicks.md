---
title: Ordered routes and Maps-only clicks
type: bugfix
ticket: ''
created: 2026-12-13
status: built
baseline_revision: '6d694ae5208ef46bbeffad4fd3d21470b7bbef40'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
 - AGENTS.md
 - _bmad-output/design-direction-commutepeek/current-mock.md
 - _bmad-output/initiative-commutepeek-mvp/tickets/epic-shared-estimates/result-sharing-contract.md
---

<frozen-after-approval reason="user superseded favorites and independent widget selection with saved order">

## Intent

A widget/route click must open Maps without the Routes editor. Edit Routes… in the normal menu explicitly opens the existing Routes window; there is no separate route-selector popover. The user then simplified the selection rule: no favorite buttons or selector at all. The menu bar and Small widget show the first saved route; Medium shows the first two in saved order. Reordering controls display everywhere.

This supersedes earlier favorite and independent-widget-selection requirements. Remove native widget route parameters/selection using a static widget configuration, retaining the existing unified kind and Small/Medium layouts. Existing widget placements remain; their old per-instance selections are ignored in favor of current saved order. No user route data or old menu-selection file is deleted.

## Boundaries & Constraints

Preserve route identities/order/configuration, shared freshness/error/trend semantics, version/session handoff fences and captured-origin correctness. Valid Maps clicks never create/activate editor. No automatic management window on startup, URL launch or Dock reopen; only explicit menu management opens it. Stale links may offer non-editor refresh recovery without unsafe substitution. Keep native menu route entries as Maps actions, not selectors, plus refresh, Edit Routes and Quit.

No favorites, stars, production menu-selection persistence, widget First/Second Route chooser fields or separate selector popover. Reorder/edit/remove controls and visible failures remain. Reordering publishes shared configuration and reloads the one widget kind without provider queries or altered comparison histories. Deletion naturally promotes the next saved route by order. Explain visible order rules in editor/helper copy and removal consequences without mentioning stars/replacement selection. US English UI.

Do not change personal saved routes/order, induce outage/permissions, reset caches or remove widgets. Preserve unrelated brief edit and untracked Sally review folder; do not stage them. No push/remote messages. All actual UI interactions use CUA. Shared build 4 for static widget metadata update. Keep installer targeted registration; inspect stale App Intents metadata after a clean signed build. Do not retain obsolete metadata merely to fake compatibility.

## I/O & Edge-Case Matrix

| Scenario | Expected behavior |
|---|---|
| Warm valid fixed/current Maps URL | One correct Maps handoff, zero Routes presentation, captured current-origin unchanged. |
| Cold launch, stale/expired/edited/deleted link, Dock reopen | No automatic editor/selector. Invalid retained identity gets non-editor recovery; foreign/malformed/legacy setup URL ignored. |
| Native menu/Edit Routes | Normal menu only; explicit management action opens/reuses one Routes window. No favorite controls. |
| Zero routes | Menu bar app icon; Small and Medium setup guidance points to Edit Routes menu, never fabricated estimates. |
| One route | Menu bar/Small/Medium first slot use first route. Medium second slot asks to add another route, not choose a route in Edit Widget. |
| Two to five routes/reorder | First route drives menu bar/Small; first two drive Medium in exactly saved order. Cached entries re-read current order; stale entry IDs/old preferences cannot override it. |
| Deletion/rename/semantic edit | New ordered prefix is shown; empty second slot is honest; new comparison version never borrows old result. Existing Maps token fences remain. |
| Config/result read failure | Explicit storage/recovery state; unavailable result does not become an editor-opening fallback URL. No route preference fallback. |

</frozen-after-approval>

## Code Map

- `Sources/CommutePeekApp/CommutePeekApp.swift`, `GlanceViews.swift`, `ProducerController.swift`: current uncommitted Maps-only work already removes default SwiftUI Window and popover, uses explicit showRoutes, ignores setup URLs and safely presents standalone stale-link recovery. KEEP this. Change glance(at:) to store.routes.first; remove production MenuRouteSelection construction/reconcile/select/error state. Existing app lifetime/URL handlers remain.
- `Sources/CommutePeekApp/RoutesView.swift`: remove interim favorite stars and menuSelection input; preserve reorder/edit/remove. Explain saved order controls menu/Small/Medium. Update confirmation for first/second/last removals with no favorite terminology. Management window remains explicit and nonrestorable.
- `Sources/CommutePeekWidget/CommutePeekWidget.swift`: replace AppIntentConfiguration/RouteIntent/RouteEntity/Query/parameter IDs with StaticConfiguration and TimelineProvider. Entries carry date/session only. Renderer resolves current saved order each time, not cached route IDs. KEEP guarded Maps URLs and shared content hierarchy/accessibility/error handling.
- `Sources/CommutePeekModel/WidgetRouteSelection.swift`: replace active explicit-ID selection with an ordered contents API. Read snapshot then current config as one projection; choose positions from the same atomic config read for all slots, validate each row session/revision with GlancePresentation. This avoids separate per-slot config reads yielding mixed order. Missing second slot gets add-another-route guidance. Remove obsolete chooser/deleted-selection recovery cases from active UI and synthetic harness.
- `Sources/CommutePeekModel/MenuRouteSelection.swift`: obsolete feature, remove from production; may delete it and obsolete tests rather than retain dead star-selection APIs. Leave actual old user preference file untouched/ignored. Required removal-message/order behavior can be a small ordered model helper, no duplicate fallback policy.
- App/model tests: preserve Maps handoff/fence tests; replace obsolete favorite tests with 0/1/2/5 route, reorder/restart/delete/cached-entry order regressions and no-provider-call assertion for reorder. Use only temporary/in-memory stores/results. Update render harness cases to ordered setup/second-slot guidance.
- `CommutePeek.xcodeproj/project.pbxproj`: build 4. README and current-mock: latest order rule replaces independent slot/favorite instructions; remove contradictory active claims, preserve history under clear superseded labels.

## Tasks & Acceptance

- [x] Keep completed Maps-only lifecycle/guarded-link work and remove all favorites/route selectors.
- [x] Use current saved order for menu bar and static Small/Medium widget projections, including empty/one-route states and configuration races.
- [x] Update editor order/removal guidance, model/controller regressions, docs and synthetic rendering checks.
- [x] Clean signed build 4, test/sign/metadata checks, independent review, install and attempt native Maps/menu/widget verification without altering user routes/order.

WHEN routes are reordered, the menu bar/Small shall use the new first route and Medium the new first two. WHEN only one exists, the second Medium slot shall offer add-route guidance. WHEN a valid journey is clicked, only Maps shall open. WHEN Edit Routes is chosen from the menu, one reusable editor shall open.

## Implementation Notes

The first implementation (not committed) moved favorite stars into the editor; the user explicitly removed that requirement before completion. Preserve its valid Maps-only lifecycle changes and standalone recovery patch, but remove favorites and independent widget parameters entirely. The prior review found a permanently disabled Refresh button; that was corrected by allowing the action and relying on producer serialization. Full tests/build had passed before this new order-rule change; reverify the final code.

## Plan Change Log

- User changed selection model to saved order. Replaced frozen intent with the explicit new request. KEEP Maps-only URL handling, explicit nonrestorable Routes management window, normal menu, guarded widget links, nonblocking Refresh action and all policy fences.

## Review Triage Log

Final order-based quick review: no actionable findings. Installer staged replacement and rollback were inspected; actual normal install passed, rollback execution was not tested.

- Earlier review: medium / patch — stale-link modal sampled disabled Refresh once; removed one-time disabling. Final order-based implementation receives a fresh review.

## Verification

- `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test` — final order/handoff regressions and surviving existing tests pass.
- `scripts/build-app.sh clean`; `codesign --verify --deep --strict build/CommutePeek.app` — clean signed app/extension build 4; inspect metadata to confirm no route chooser App Intent remains.
- `scripts/check-widget-renders.sh /tmp/commutepeek-order-renders` — actual content synthetic errors, next-day origins, empty/second-slot guidance at both sizes.
- Coordinator installs via scripts/install-app.sh and uses CUA for actual widgets and Maps/menu UI. No production routes/order changes, app launch/install by implementer, or fake native passes. Report UI access limits honestly.

### Installer correction after static-widget build

The clean build contains no Metadata.appintents, while the installed older bundle still contains that directory. The old ditto overlay would leave retired chooser metadata behind. Installer now stages and signature-verifies a complete bundle, moves aside the old app, replaces it, registers the new copy, and restores the previous bundle on failure. Only the application bundle is replaced; route/preference/widget storage is untouched. This is a demonstrated packaging path, not a global cache reset.

### Final current-change verification

- Final full suite passed: 32 model XCTest, 8 app XCTest and 11 Swift Testing tests (51 total), zero failures. Clean signed build 4, strict/deep signature and isolated content renders passed. The old favorite tests/code were retired because the user removed that feature; order and Maps regressions replace them.
- Fresh quick independent review found no actionable implementation issue, including staged installer replacement/rollback by inspection. Rollback failure execution was not induced; only normal installation is observed. Earlier stale-refresh-button finding remains corrected.
- Full bundle replacement installed signed build 4 and removed the retired Metadata.appintents directory from the installed extension. Only the installed development host/extension helper were stopped during deployment; no unrelated process/widget/cache was reset. No saved routes/order or obsolete user menu-selection file were modified.
- CUA launch of the now-windowless host timed out; no native editor opening or Maps-only pass is inferred from that error. Existing native widgets still displayed cached old chooser/result strings, even after the app-specific extension helper reload. The code and installed metadata are current; native refresh/migration remains unverified. No user widgets were deleted/reconfigured to force a pass. Native selector absence and end-to-end click verification remain to be checked during subsequent widget work.
- The user queued Sally's Large widget as the next implementation. Its design artifacts are preserved separately and not bundled into this code commit. This implementation is built and installed; the remaining native-cache/access limitations are explicit, not relabelled as successful checks.
