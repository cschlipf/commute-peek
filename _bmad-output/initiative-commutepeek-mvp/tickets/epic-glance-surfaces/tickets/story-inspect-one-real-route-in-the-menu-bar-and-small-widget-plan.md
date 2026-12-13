---
title: Inspect one real route in the menu bar and small widget
type: feature
ticket: 1
created: 2026-12-12
status: built
baseline_revision: 'ae17b01b42616090b732cdd20c4925a3428028b5'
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

**Problem:** Product estimates exist but have no glance surfaces. Show one real route consistently in menu bar/popover and a native small widget, with Maps handoff and honest failure/expiry.

**Approach:** Add shared consumer/formatting logic and native SwiftUI surfaces; embed a WidgetKit extension in a signed product host, using the existing model contract and a product-specific App Group. Success is matching route/result/time/state on both surfaces, safe Maps endpoints, tested independent expiry/session rejection and a runnable personal-use bundle.

**Authorization:** The user instructed continuation to 4.1 and previously requested implementation without routine step approvals. Proceed under the approved MVP/mock15 policies. Apple display/cache applicability remains unresolved under explicit legal deferral; no release clearance is inferred.

## Boundaries & Constraints

**Always:** INV-1 native Apple APIs and free Personal Team; INV-2 label last comparable success with its own time and actual error; INV-3 hide non-current trend and actionable departure; INV-5 fixed-origin behavior independent of location permission; INV-6 WidgetKit controls scheduling. US English, system locale/time preferences, native controls and semantic colors, full-name accessibility/tooltips, hours/minutes at60+, day-change dates. Retain all producer regressions and route configuration.

**Never:** Recompute estimates/trends in consumers, share captured current coordinates/history, modify the spike or reuse its bundle/group/scheme/kind. No paid enrollment, permission resets, network changes or external contact. Story4.2 owns all-five-route popover/star persistence, medium widget, independent multi-route selection and integrated deletion fallbacks. This slice renders one route; a small-widget route configuration may be added as required native setup, but no medium/star work. Story5.1 owns daily-use judgment.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected output | Failure handling |
|---|---|---|---|---|
| CAP-3, INV-1 | Empty/start | No saved routes; native host and small widget | App symbol, Add Route/manage entry, honest widget setup prompt | No sample ETA presented as real; group unavailable is visible, no private-directory fallback |
| CAP-3, INV-2 | Same result | Real fixed driving/transit route | Menu/popover/widget match identity/revision/mode/duration/request timestamp; paired transit departure | Failure shows actual error plus Last and successful time; first failure unavailable; retry in host only, disabled in flight |
| CAP-3, INV-3 | Time | Ages600/just after,1800-epsilon/1800, past departure, next-day time | Shared projection remains authoritative; no expired trend/departure/duration | Widget timeline requests transitions at boundaries and reloads; no punctual-render promise |
| CAP-3, INV-3 | Identity/session | Relaunch/new session, semantic edit, deleted route, cached timeline | Re-read authoritative session and config; reject old session/revision/deletion even when timeline cached | Unavailable/choose route; never silently display an unrelated result |
| CAP-3, INV-5 | Maps | Fixed/current origin; current/previous success; stale link | Correct concrete destination/mode and fixed or captured origin for displayed journey | Widget opens host via identity-only deep link; unknown/expired captured origin never silently replaced with current-at-click location |
| CAP-3, INV-6 | Native packaging | Signed app with small extension using one shared model/group | Free-team host and extension compiled/embedded; shared config and temporary result paths resolve | Missing group/signing issue exposed; no reused spike container or ad-hoc replacement of working development signature |

## Acceptance Criteria

- CAP-3: WHEN the user opens the menu bar item, the app shall expose the one-route result, error details, refresh, route management and Quit.
- CAP-3: WHEN no route exists, the app shall expose Add Route and the small widget shall offer setup.
- CAP-3: WHEN the widget requests content, it shall read the same producer/session data and selected configuration without issuing routing requests.
- CAP-3, INV-3: WHEN a cached widget entry renders, it shall validate current authoritative session/configuration and project the entry evaluation time before exposing current data.
- CAP-3: WHEN retry is already active, the host shall prevent overlapping retry requests.
- CAP-3: WHEN a user opens a journey in Maps, the handoff shall validate the route/revision/session/result binding and preserve the intended endpoints and mode.
- CAP-3: WHEN location is denied, current-origin errors shall offer Location Settings/Edit Route recovery while fixed-origin routes remain usable.
- CAP-3: WHEN the app is built, its installable bundle shall include the small WidgetKit extension signed for the configured free Personal Team.

</frozen-after-approval>

## Code Map

- `Sources/CommutePeekModel/ResultSnapshot.swift`: authoritative schema/projection and coordinated file transactions. Extend minimally for atomic active-session discovery/read; do not make consumers decode unvalidated timeless results.
- `Sources/CommutePeekModel/RouteStore.swift`, `RouteConfiguration.swift`: existing persistent config at Application Support, stable ID/revision; share a versioned configuration projection separately from temporary results.
- `Sources/CommutePeekModel/EstimateProducer.swift`: captured origins are private in-memory. Expose minimal guarded host-only Maps binding; do not write those coordinates to sharing/snapshot/deep links.
- `Sources/CommutePeekApp/ProducerController.swift`, `CommutePeekApp.swift`: app-lifetime producer and native window; attach menu/popover/deep link/lifecycle/WidgetCenter reload here.
- `Sources/CommutePeekApp/RoutesView.swift`: management entry must support opening Add Route from menu/widget.
- `Package.swift`: keep deterministic model/app tests. A local package library can be linked by both product Xcode targets; use a separate shared UI target only if it reduces genuine duplicated view logic.
- `spikes/commutepeek-feasibility/native/CommutePeekSpike.xcodeproj`, entitlements/Widget.swift: structural reference only. Existing signing team HFK5RUX923 is historical configured Personal Team, verify local identity. Its result semantics and identities are incompatible.

## Tasks & Acceptance

**Execution:**
- [x] `Sources/CommutePeekModel/GlancePresentation.swift`, `SharedConfiguration.swift`, `ResultSnapshot.swift`, `Tests/CommutePeekModelTests/GlancePresentationTests.swift` — shared consumer projection, atomic active-session discovery, configuration/revision matching, finite timeline transition dates, consistent duration/departure/status formatting; test every matrix row.
- [x] `Sources/CommutePeekApp/GlanceViews.swift`, `ProducerController.swift`, `CommutePeekApp.swift`, `RoutesView.swift` — menu item/popover, first-route content, refresh/error recovery, empty/Add Route and route management; no star/medium scope.
- [x] `Sources/CommutePeekModel/EstimateProducer.swift`, `MapsHandoff.swift`, `Sources/CommutePeekApp/MapsHandoff.swift` — safe identity-only deep links, captured-result binding and native Maps launch; test foreign/obsolete links and both modes/origin types without launching Maps in tests.
- [x] `Sources/CommutePeekWidget/CommutePeekWidget.swift` — native small widget with setup/configuration as needed, shared rendering/projection, expiry timeline and host handoff; reject cached prior-session/revision data.
- [x] `CommutePeek.xcodeproj/`, `App/Host.entitlements`, `App/Widget.entitlements`, `App/Widget-Info.plist`, `App/Info.plist`, `scripts/build-app.sh`, `scripts/install-app.sh` — product host/embedded extension, local model package, distinct product identity/group/kind/URLscheme, signed free-team build and canonical install location. Preserve existing non-sandboxed host config path or explicitly safe migration; do not silently lose existing routes by sandbox relocation. Extension sandboxed; no extension network/location entitlement. Team override documented.
- [ ] `README.md`, shared result contract and this plan — record storage/config projection, signing/build/install, native observations versus fixtures, limitations and local commit. Exercise current/previous/failure/empty/expiry/restart/handoff in controlled tests and native surfaces where accessible.

## Implementation Notes

Implemented shared versioned configuration separately from temporary results, atomic active-session discovery/expiry, authoritative consumer projection/formatting/transition dates, first-route menu/popover, and independently configured native small widget. Cached entries carry only identity/session and re-read files at rendering; absent sessions preserve selected route identity as unavailable. Maps links contain only identity/revision/session/request time; guarded host-only resolution uses the exact retained captured origin. Routes links are handled at app lifetime and create/reopen management without notification timing.

Added the distinct product Xcode project with local model package, embedded sandboxed widget, original non-sandboxed host persistence, matching product-specific App Group, native URL scheme, development-signature-preserving installation and team override. Debug builds target the selected Mac architecture. The original spike and existing route file were untouched.

Native observation found a startup stall when TimelineView was nested in MenuBarExtra’s label; a read-only process sample showed repeated SwiftUI status-button updates during launch. Replaced that label with ordinary views driven by a controller-owned clock. The final sampled process reaches the ordinary AppKit event loop. This is process evidence, not visual acceptance.


## Plan Change Log

## Review Triage Log

### Independent quick review and primary audit — 12 December 2026

| Finding | Verdict | Route | Evidence / resolution |
|---|---|---|---|
| Reviewer: future timeline rendering can erase a presently valid result | medium | patch | Verified future entry evaluation time was passed into persistent expiry cleanup. Separate wall-clock `readAt` from display projection; regression renders expiry without removing the current result or changing subsequent host currentness. |
| Reviewer: missing transit departure is silently omitted | medium | patch | An independently valid transit duration can have no departure. Current transit origin text now explicitly says Departure unavailable, retaining duration; regression passes. |
| Reviewer: native real-route delivery evidence remains unmet | medium | defer native verification | Confirmed CUA timeout/cgWindowNotFound blocks visual, real-route matching, widget registration/render, Maps and actual native failure/expiry observations. Empty signed-host diagnostic proves owning-process sharing only. Pending evidence is named explicitly; no native success is inferred from fixtures/builds. |
| Primary: invalid widget Maps links lack visible recovery outside the hidden popover | medium | patch | Verified rejected links only updated popover error state. Now reopen/create management and show a native sheet with a guarded refresh action; origin/revision/session/expiry checks remain intact. Native interaction itself remains unverified. |


## Design Notes

Use distinct product group `<actual-team>.de.cschlipf.CommutePeek`, host identity `de.cschlipf.CommutePeek`, extension `de.cschlipf.CommutePeek.widget`, URL scheme `commutepeek`, widget kind `CommutePeekSmall`. Put group identifier in both target Info.plists using the same build setting. Group URL absence is an error. Preserve original route persistence and mirror committed configuration into a separate atomic shared config file; results remain in backup-excluded group Library/Caches/CommutePeek/results.json. Never exclude the whole configuration container from backup. Shared config may contain selected fixed endpoints but never captured current coordinates. Read config and match route revision before displaying results.

Host defaults to first saved route for this slice. Widget may bind one explicit route via native configuration; deleting its identity must prompt replacement rather than silently use another. Later4.2 expands explicit independent selections. A cached timeline entry must not revive results after new session/invalidation. WidgetCenter reloads follow committed producer/config updates, and future entries request stale/expiry/departure transitions. Render-time revalidation cannot guarantee macOS redraw timing; state that limitation.

Maps deep links carry identity/version/session/request time only. For displayed current-origin success, host resolves the captured origin tied to that exact retained result; reject unknown/expired/changed-session binding and offer refresh instead of routing from the click-time origin. Fixed origins come from matching current configuration. Native interactions use cua_repl only; do not use osascript/System Events or alternate UI scripting. Native AppKit APIs within the product itself are ordinary implementation, not test UI automation.

## Verification

- `env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test` — all previous and new model/consumer/handoff tests pass.
- `env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift build -c release` — SwiftPM product compiles.
- `scripts/build-app.sh CODE_SIGNING_ALLOWED=NO` — unsigned Xcode host/embedded widget assembly compiles.
- `scripts/build-app.sh` — signed Personal Team product build; inspect extension embedding, signing identifiers, matching group entitlements, backup exclusion and absence of widget network/location access.
- `codesign --verify --deep --strict build/CommutePeek.app` and `git diff --check` — pass.
- Install canonical product build using the new script without touching the spike. Observe menu/empty state, one real public fixed-route estimate, current/failure/recovery, widget registration/Simulator or desktop where accessible, Maps handoff and restart/host-absent expiry. Do not overwrite personal routes to manufacture fixtures; use injected temporary fixtures explicitly labelled synthetic. Record unsupported native/runtime/signing/permission checks honestly, never infer visual rendering from successful build or container URL alone.

## Implementation verification — 12 December 2026

- `swift test` under Xcode: 24 model XCTest tests, 11 original Swift Testing tests, 3 app XCTest tests pass. Temporary synthetic fixtures cover freshness at600/just after, retention1799.999/1800, passed departure, hours/minutes and date change, first failure and retained failure, empty/missing snapshot, same-session revision/deletion, cached prior-session rejection and no-session selection preservation, backup exclusion, both travel modes/origin types and guarded obsolete/foreign/expired Maps bindings. Existing producer/model regressions remain intact. No Maps launch occurs in tests.
- SwiftPM release build, unsigned Xcode assembly and signed Personal Team Xcode assembly pass. `codesign --verify --deep --strict` passes. Host and embedded extension have teamHFK5RUX923 and matching groupHFK5RUX923.de.cschlipf.CommutePeek; extension is sandboxed without network/location entitlements. Signed app installed at `/Users/cschlipf/Applications/CommutePeek.app` without changing the spike or replacing signing with ad-hoc signing.
- Signed `--diagnose-sharing` runs before producer startup, reads without purging/rewriting and prints flags/counts only. Observed: containerResolved=true, configurationReadable=true, routeCount=0, resultsReadable=true, resultRouteCount=0, sessionPresent=true, snapshotValid=true, resultsExcludedFromBackup=true, producerStarted=false. This confirms host-owned actual shared empty config/snapshot read/write, not extension read/rendering. Direct shell reads are blocked by macOS container protection; no bypass/reset was attempted.
- Parent’s native CUA attempts initially timed out; after the label fix app lookup returns cgWindowNotFound rather than timing out. No native surface was visually verified. Real-route menu/widget matching, actual widget registration/rendering, Maps launching, failure/recovery/absent-host expiry on native surfaces, keyboard/VoiceOver, Dark Mode/system tint and permission recovery remain unverified. No personal routes were overwritten or synthetic estimates presented as live. The final documentation/native-evidence task remains unchecked and story is built with these native acceptance gaps still open.
- Apple display/cache applicability remains unresolved under explicit legal deferral. No release clearance or daily-use acceptance is inferred.

### Final primary verification and matrix audit

After review fixes, all 40 tests passed: 26 model XCTest, 11 original Swift Testing model tests, and three app XCTest tests. SwiftPM release, unsigned Xcode assembly, signed Xcode assembly, strict/deep signature verification and signed installation passed. The primary also re-ran the installed read-only owning-process diagnostic successfully. No push. A concurrent brief addition for future translations was preserved and excluded from this story commit.

| Matrix row | Executed passing evidence / limit |
|---|---|
| Empty/start/group failure | `testFirstFailureEmptyAndPreviousMapsBinding`, `testConfigAndSessionRevalidationIncludingCachedEntry`; signed empty host shared-file diagnostic; actual empty/Add Route UI pending |
| Same result/failure | `testFreshPreviousExpiryAndDepartureBoundaries`, `testFirstFailureEmptyAndPreviousMapsBinding`; real route rendering/failure/recovery pending |
| Time/format/departure | `testFreshPreviousExpiryAndDepartureBoundaries`, `testIndependentTransitDurationLabelsMissingDeparture`, `testFutureProjectionDoesNotExpireLiveSharedResult`; prior policy/snapshot boundary suite unchanged |
| Identity/session | `testConfigAndSessionRevalidationIncludingCachedEntry`, prior session/cleanup producer tests; native restart/timeline rendering pending |
| Maps | `testMapsBindingForModesOriginsFailureAndObsoleteLinks`, `testFirstFailureEmptyAndPreviousMapsBinding`; native launch/alert/actual endpoint observation pending |
| Packaging | Unsigned/signed product Xcode builds, embedded sandboxed extension entitlements inspected, development signature and canonical install verified; widget registration/extension read/render pending |

The unchecked final execution task now concerns remaining native evidence only; documentation, review, deterministic checks and local recording are complete. Built is implementation status, not acceptance. Deferred Apple display/cache applicability remains unresolved; no release clearance is claimed.

### Native widget follow-up — registration and route configuration observed

Observed directly through cua_repl in WidgetKit Simulator:

- The native widget chooser listed CommutePeek separately from CommuterSpike. Under CommutePeek it listed CommutePeek Route / CommutePeekSmall.
- Opening the product widget displayed a native timeline with the setup prompt, not a fabricated ETA. Info identified the product extension at the repository build/CommutePeek.app path, kind CommutePeekSmall, size systemSmall and RouteIntent. This is real product registration/rendering evidence for the setup state, not a real-route ETA render or desktop placement.
- Configure Intent opened the native route picker. It read both saved route names (Native verification — Library and K15t), establishing actual extension-side access to shared configuration. Selected the public test route and confirmed Done.
- Timeline was selected after configuration, but interruption occurred before observing a loaded configured result. On resume, WidgetKit Simulator and the installed host each returned cgWindowNotFound. Finder's desktop was observable; no claim that the screen was locked is made.

Remaining native evidence: configured real-route widget ETA/error/timestamp, matching host menu/popover, actual Maps launch/endpoints, native failure/recovery/absent-host expiry/restart, desktop placement, VoiceOver/tint and public-test-route cleanup. Widget registration, setup-state rendering and extension shared-configuration read are now observed and should no longer be described as entirely unverified. No real-result render or snapshot read is inferred solely from the intent route choices.
