---
title: Inspect several routes with independent selections
type: feature
ticket: 2
created: 2026-12-13
status: built
baseline_revision: '209e38320bb422d1f35470a9446a1fe110549ef9'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
 - AGENTS.md
 - _bmad-output/initiative-commutepeek-mvp/tickets/epic-glance-surfaces/epic-glance-surfaces.md
 - _bmad-output/initiative-commutepeek-mvp/initiative-commutepeek-mvp.md
 - _bmad-output/brief-commutepeek/brief-commutepeek.md
 - _bmad-output/initiative-commutepeek-mvp/implementation-backlog-proposal.md
 - _bmad-output/design-direction-commutepeek/DESIGN.md
 - _bmad-output/design-direction-commutepeek/current-mock.md
 - _bmad-output/initiative-commutepeek-mvp/tickets/epic-shared-estimates/result-sharing-contract.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** CAP-3; INV-1, INV-2, INV-3, INV-5, INV-6. No numerical OKRs.

**Problem:** Glance surfaces currently show only one route and no menu selection. Expand the popover to five routes, persist an explicit star-selected menu route, and support independently configured one/two-route widgets.

**Approach:** Reuse the producer/session/freshness/Maps contracts; add a small selection model/store and native medium-widget support. Success means selections survive restart/reorder, deletion follows the accepted distinct menu/widget rules, and each row retains its own valid/error/expiry state.

**Authorization:** User explicitly chose Implement story4.2 after scope clarification; earlier instruction requests no routine approval checkpoints. Use approved mock15/brief rules without another planning stop. Preserve concurrent brief translation-backlog changes and exclude that file from this commit. Native 2.1/4.1 gaps and the generated public test route remain recorded; do not overwrite or delete personal configuration during implementation.

## Boundaries & Constraints

**Always:** INV-1 native/free Personal Team; INV-2 separate prior success and latest error per route; INV-3 suppress stale trend/departure/duration under existing policy; INV-5 isolate origin failures; INV-6 request widget transitions without guaranteeing render timing. US English, native controls, full accessible names/tooltips, system locale/time, semantic driving trend colors and neutral transit arrows. Preserve existing small-widget kind/configuration and stored user routes.

**Never:** Add providers, result history or captured coordinate sharing; recalculate trends in consumers; alter producer refresh policy; start story5.1 daily-use acceptance. Do not equate synthetic five-route tests with five configured real routes, or signing with actual rendering. Apple display/cache permission remains deferred, not cleared. No UI scripting outside cua_repl; no permission/network/global appearance changes.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected behavior | Failure handling |
|---|---|---|---|---|
| CAP-3 | Menu choice | Up to five routes; star click A→B | Exactly one selected; collapsed menu becomes B; popover stays open; persist identity | No routing request or warmup reset; selection-write failure visible without false success |
| CAP-3 | Reorder/relaunch | Select B; reorder and restart | Same explicit B identity, new saved row order; restore menu selection | Missing/corrupt selection data handled visibly; safe initial first-route default when no selection exists |
| CAP-3 | Menu deletion | Remove selected route in old saved order | Next remaining route after selected, wrap to first; unrelated deletion preserves selection | No routes: only app symbol and Add Route entry |
| CAP-3 | Widget independence | Small A; medium B/C; menu D | One small and two distinct medium routes, independent of menu/each other | Duplicate medium IDs require different selection; no silent substitution |
| CAP-3 | Deleted widget slot | Remove B selected in medium first slot | Only that slot asks replacement in Edit Widget; C remains valid | Small deleted selection asks replacement; reordering never changes slot IDs |
| CAP-3, INV-2, INV-3, INV-5 | Mixed results | Five modes/origins, different timestamps and failures | Per-row correct error/last-success/time/trend/departure and Maps binding | One failed route cannot erase valid others; sessions/revisions/expiry always validated |
| CAP-3, INV-6 | Native layout/timelines | Long strings,60+minutes, dates, light/dark/tint, future entries | Times/durations remain legible; full names accessible; shared transitions requested | Future projection never cleans live results at future time; native observations distinct from fixtures |

## Acceptance Criteria

- CAP-3: WHEN saved routes exist, the popover shall render all of them up to five in saved order.
- CAP-3: WHEN the user selects a route's separate star, the app shall persist that route identity without refreshing estimates or closing the popover.
- CAP-3: WHEN another part of a route row is selected, the app shall open the guarded Maps journey for that row rather than changing the menu choice.
- CAP-3: WHEN rows reorder, explicit menu and widget selections shall remain bound to their route identities.
- CAP-3: WHEN the selected menu route is deleted, selection shall follow next-in-old-order/wraparound; no remaining route shall show setup.
- CAP-3: WHEN a selected widget route is deleted, only its slot shall ask for replacement, preserving valid slots and without substituting another route.
- CAP-3: WHEN a medium widget is configured with duplicate routes, it shall request distinct selections rather than render the same route twice.
- CAP-3: WHEN keyboard/assistive technology inspects row actions, star and Maps/edit/remove controls shall have separate route-identifying names and visible native focus.
- CAP-3: WHEN a menu selection is persisted, it shall remain configuration only and shall not enter the temporary result snapshot or widget choices.

</frozen-after-approval>

## Code Map

- `Sources/CommutePeekApp/ProducerController.swift`: first-route glance, existing route observer, producer life cycle, shared config and Maps. Integrate selection without calling refresh/configure on star clicks.
- `Sources/CommutePeekApp/GlanceViews.swift`, `CommutePeekApp.swift`: one-route popover/menu label. Replace popover with ordered rows and separate star actions; keep ordinary menu label (TimelineView there previously stalled startup).
- `Sources/CommutePeekModel/GlancePresentation.swift`, `SharedConfiguration.swift`, `ResultSnapshot.swift`: canonical projection and actual-read/future-display separation. Reuse unchanged where possible.
- `Sources/CommutePeekWidget/CommutePeekWidget.swift`: existing RouteEntity/RouteIntent/small kind CommutePeekSmall; preserve existing configured small-widget identities. Add medium kind/configuration or family-specific parameters using native APIs.
- `Sources/CommutePeekApp/RoutesView.swift`: committed removal/reordering; current edit-request notification targets first route and must become identity-specific for multi-row recovery.
- `Tests/CommutePeekModelTests/`: existing40 tests, including future-projection/session/Maps safeguards; retain all.
- `CommutePeek.xcodeproj/`, `scripts/build-app.sh`, `scripts/install-app.sh`: signed installed host/extension already work. Keep product identities/team and original host persistence path. New model sources enter local package automatically; update project references if app files added.

## Tasks & Acceptance

**Execution:**
- [x] `Sources/CommutePeekModel/MenuRouteSelection.swift`, `Tests/CommutePeekModelTests/MenuRouteSelectionTests.swift` — explicit identity selection, atomic local persistence, next/wrap deletion policy, no-op/reorder preservation and injected failure tests.
- [x] `Sources/CommutePeekApp/ProducerController.swift`, `GlanceViews.swift`, `CommutePeekApp.swift`, `RoutesView.swift` — ordered five-route popover, route-specific Maps/star/edit/recovery actions, persisted menu label and empty state; test no refresh side effect and retain native focus/action names.
- [x] `Sources/CommutePeekWidget/CommutePeekWidget.swift`, `Sources/CommutePeekModel/WidgetRouteSelection.swift`, `Tests/CommutePeekModelTests/WidgetRouteSelectionTests.swift` — independent small/medium slots, distinctness/deletion/reordering projections, separate medium row links and bounded timeline transitions. A separate medium kind/intent is acceptable to preserve existing small intent and avoid irrelevant second-route fields on small widgets.
- [x] `Tests/CommutePeekModelTests/GlancePresentationTests.swift`, app tests as applicable — mixed five-route errors, prior/current per-route times, long names, hours/dates, session/revision checks, and selection independence. Use temporary fixtures; leave actual saved routes untouched.
- [x] `README.md`, shared contract and this plan — document selection storage/native widget configuration and exact observed/automated limits. Verify/review, package signed app, install and commit locally, never push.

## Implementation Notes

- Implemented separate atomic menu identity persistence, explicit-star-only changes, first setup default, old-order next/wrap deletion and visible read/write/corrupt/missing-restored-selection errors. Failed selection writes retain the prior claimed identity. Reorder/no-op preserves selection; no saved route storage format/path changed.
- The popover renders saved rows up to five in a bounded scroll area. Each row has a separate native star and guarded Maps action, plus identity-specific edit/location recovery. Route-manager action containment is explicit; no native focus/VoiceOver pass is inferred.
- Preserved small widget kind/intent and added a separate medium kind/intent with two independently projected slots. Missing/deleted slots request replacement; later duplicates request a different route. Per-row links reuse guarded handoff/session/revision checks. Both kinds reload after producer publications; stars do not publish/configure/refresh.
- Origin and departure labels are separately laid out in widgets so long origins can truncate without consuming departure space; combined full values remain accessible. Canonical presentation semantics and actual-read versus future-display validation remain shared.
- Tests use memory/temporary persistence only, including a controller test proving no provider calls, publication or result changes on a star click. Actual saved routes, including the generated public verification route, were not changed.

## Plan Change Log

## Review Triage Log

- Source review checked initial/error selection behavior, write-before-claim, deletion against old order, slot identity preservation, compatibility of the small kind/intent, route-specific recovery and no star refresh/reload side effects.
- Fixed discovered edge cases before final verification: avoid reconciling empty configuration when route loading fails; retain old ordering after failed deletion-selection write; make a missing restored identity visible and allow explicit star repair; expose full result text along with route-identifying action labels.
- No separate review skill or subagent was invoked; this was an implementation source pass. Native focus/layout checks remain open below.

### Independent quick review and primary follow-up

| Finding | Verdict | Route | Evidence / resolution |
|---|---|---|---|
| Reviewer: successful route-load retry never reconciles menu selection | medium | patch | Verified RouteStore.load emits no committed route event, so the existing observer could not initialize/restore selection or immediately sync sharing after retry. Added controller-owned reload/synchronization and callbacks from both management-window entry points. Regression covers failed read, successful retry, default/explicit choice, immediate shared config/producer sync and zero committed events. |
| Reviewer: native acceptance remains unverified | medium | defer native verification | Confirmed installed-path CUA lookup gives cgWindowNotFound. Star persistence/model side effects and slot rules are tested; actual popover staying open, widget configuration/deletion, focus, long strings and tint are not established. No native success is inferred from signing or fixtures. |
| Primary: medium layout used columns instead of accepted stacked rows | medium | patch | Source inspection against mock15 found side-by-side columns. Medium now uses two full-width linked horizontal rows with protected duration/trend, origin/departure and separate error/success-time lines. Native compilation passes; actual geometry remains unverified. |

## Design Notes

Keep menu selection in a separate durable configuration file, never in transient results or AppIntent widget parameters. The selection store should write before claiming a new choice and surface persistence errors. Reconcile committed route deletion using the previous saved order, not a possibly reindexed current offset; selected last route wraps. Preserve selection on cosmetic/semantic edits and reorder while the identity exists. Use first saved route only for initial/default menu setup, not as an ongoing substitute for explicit selection.

Widget slots keep their explicit IDs even if missing. A medium duplicate should make the later duplicate slot request a different route while preserving the first. Never compact remaining routes into missing slots. Use per-row Link in medium; small retains whole-widget handoff. Mirror current route configuration only; never share captured location. Reload both widget kinds after producer/config changes, but changing menu star alone must not request routing or alter widgets.

Existing native observations showed successful Save/search/cancel/keyboard Move Up, but two drag attempts had no effect and list row accessibility was grouped. Those remain verification issues; do not claim a drag/VoiceOver pass from source changes. Distinct actions should use native accessibility containment without speculative focus workarounds. The generated Native verification — Library route still precedes K15t; do not silently clean it up while native window access is unavailable.

## Verification

- `env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test` — all old/new tests, every matrix row's controlled evidence.
- `env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift build -c release` — product compiles.
- `scripts/build-app.sh CODE_SIGNING_ALLOWED=NO`, then `scripts/build-app.sh` — unsigned and signed host/extension compile, preserving small-widget compatibility.
- `codesign --verify --deep --strict build/CommutePeek.app`, `git diff --check`, `scripts/install-app.sh` — pass; install signed canonical app, do not ad-hoc resign.
- Try native CUA star switching, small/medium configuration, affected-slot deletion, long strings and keyboard/VoiceOver when windows are available. Otherwise record limits. No global setting changes, no personal-route mutations, no assertion of actual tint or five real routes from synthetic data.

## Verification results — 13 December 2026

- Final `swift test`: 32 model XCTest cases + 4 app XCTest cases + all 11 existing Swift Testing cases passed (47 total, zero failures). Controlled evidence covers menu restart/reorder/deletion/wrap, no-op/atomic/failure/corruption/missing identity, independent slots, duplicates, five mixed projections, existing exact freshness/session/revision/Maps/future-read boundaries, and no refresh/publication on star selection.
- Final release build, unsigned Xcode host/extension build, signed Xcode host/extension build and `codesign --verify --deep --strict build/CommutePeek.app` passed. `scripts/install-app.sh` verified and installed the signed Personal Team product at `/Users/cschlipf/Applications/CommutePeek.app`. No ad-hoc resigning or identity/team changes.
- Unsigned verification used `build/CommutePeek.app` and the subsequent signed build replaced that same copy. No new separate unsigned application was created. Preexisting `build/Unsigned/CommutePeek.app` and registrations were not modified.
- CUA bundle lookup was ambiguous across existing application copies; explicit installed-path lookup returned `cgWindowNotFound` both before and after signed installation. Thus actual star/popover behavior, widget configuration/rendering/affected-slot deletion, long-string sizing, keyboard/VoiceOver, dark mode and system tint remain unverified. Compilation/signing is not rendering evidence; synthetic five-route tests are not five real configured routes.
- Existing native route-management drag/accessibility gaps and generated public route cleanup remain open. No personal route edits, runtime permissions, global appearance/network changes, routing-provider changes or daily-use acceptance were performed. Apple display/cache permission remains deferred.
- All started checks completed. No server or watcher was started. The implementation is built with the recorded native acceptance gaps still open; signed delivery is complete within available native access.

### Final primary verification and matrix audit

After independent review and fixes, all48 tests passed: 32 model XCTest, five app XCTest and eleven original Swift Testing model tests. SwiftPM release, unsigned/signed Xcode assembly, strict/deep signature verification and signed canonical installation all passed. Existing route configuration and the unrelated brief BL-2 edit were preserved. No push.

| Matrix row | Executed passing evidence / limit |
|---|---|
| Menu choice | `testStarOnlyWritesSelectionWithoutRefreshingOrPublishing`, `testFailureDoesNotClaimSuccessAndCorruptionIsVisible`; native popover staying open pending |
| Reorder/relaunch | `testRestartReorderDeletionAndWrap`, `testAtomicRoundTripAndConfigurationOnly`, `testMissingRestoredIdentityAndReadFailureAreVisible`, `testConfigurationLoadRetrySynchronizesWithoutCommittedEvents` |
| Menu deletion | `testRestartReorderDeletionAndWrap`, failure-safety selection test; native removal/fallback pending |
| Widget independence | `testIndependentSlotsPreserveMissingAndDuplicates`; existing small kind/intent preserved and both kinds compile |
| Deleted widget slot | `testIndependentSlotsPreserveMissingAndDuplicates`; native medium/slot replacement pending |
| Mixed results | `testFiveMixedRowsRetainOwnIdentityTimesAndFailure`, existing result/producer/session/Maps regressions |
| Layout/timelines | existing hour/date/departure and future-projection tests; native widget build; stacked layout source checked against mock15; actual focus/tint/dark/long-string rendering pending |

The unchecked final task concerns native evidence; documentation, source review, automated checks, signed installation and local recording are complete. Built is not user acceptance or evidence of five real configured routes. The generated public test route and earlier native drag/accessibility observations remain recorded for later cleanup/retest.
