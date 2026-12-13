---
title: Save and manage usual routes
type: feature
ticket: 1
created: 2026-12-12
status: built
baseline_revision: '5bdc3272802d4158758929e2fe3087ed07bddab4'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
 - AGENTS.md
 - _bmad-output/initiative-commutepeek-mvp/tickets/epic-saved-routes/tickets/story-save-and-manage-usual-routes.md
 - _bmad-output/initiative-commutepeek-mvp/tickets/epic-saved-routes/epic-saved-routes.md
 - _bmad-output/initiative-commutepeek-mvp/initiative-commutepeek-mvp.md
 - _bmad-output/brief-commutepeek/brief-commutepeek.md
 - _bmad-output/initiative-commutepeek-mvp/implementation-backlog-proposal.md
 - _bmad-output/design-direction-commutepeek/DESIGN.md
 - _bmad-output/design-direction-commutepeek/current-mock.md
 - _bmad-output/design-direction-commutepeek/commutepeek-consolidated-15.png
 - _bmad-output/design-direction-commutepeek/commutepeek-errors-15.png
 - _bmad-output/design-direction-commutepeek/commutepeek-coverage-15.png
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** CAP-1; INV-1, INV-5. No OKRs supplied.

**Problem:** No product host or saved-route configuration exists. The user needs to configure usual journeys independently of location availability.

**Approach:** Add a native macOS route-management app with Apple place search, validated drafts, atomic local configuration persistence and stable identity/change contracts. Follow mock 15's route-management flow and the approved story's more specific name/mode/order requirements.

## Boundaries & Constraints

**Always:** INV-1 — native Apple services, no provider keys or paid membership. INV-5 — configuration and fixed origins work without current location. US English UI, real place names, native controls, separate keyboard-focusable neutral edit/trash icons; destructive action only in confirmation. Save only configuration, identities and order.

**Never:** Promote or modify the disposable spike. Calculate estimates, collect current coordinates, store comparison history or transient results, implement menu/widget selection or Maps handoff. Story 3.2 owns running-provider invalidation and estimates; stories 4.1/4.2 own glance surfaces and selection fallback. No permission-setting changes or external contact. Apple applicability/display/cache uncertainty remains unresolved; configuration work does not establish clearance.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| CAP-1 | Search ordering | Destination/fixed search, replacement, late completion | Addresses and concrete selections; active query owns state | Searching/no matches/retry; obsolete results ignored |
| CAP-1, INV-5 | Draft validation | Blank name, missing mode/place, denied location | Invalid required fields prevent save; otherwise valid current/fixed routes save without location | No location request required for configuration |
| CAP-1 | Identity and capacity | Duplicate names; five saved; edit/remove/reorder | Distinct stable IDs; append new; edit at capacity; replacement after removal | Sixth rejected without data loss |
| CAP-1 | Transaction boundaries | Cancel draft/removal; failed write; unreadable file | Cancel/failure leaves saved state and events unchanged; bad file preserved | Visible failure; no empty overwrite or success claim |
| CAP-1 | Consumer contract | Journey edit versus rename/order/delete | Semantic revision changes only for journey; deleted identity exposed | Publish only committed changes |

## Acceptance Criteria

Each clause refines CAP-1 and the accepted route-management flow. No additional product capability or numerical OKR is introduced.

- **CAP-1 — Entry:** WHEN the user launches the app, CommutePeek shall provide access to route management.
- **CAP-1 — Empty state:** WHEN no routes exist, CommutePeek shall offer Add Route.
- **CAP-1 — Destination search:** WHEN the user searches for a destination, CommutePeek shall present matching places with identifying addresses.
- **CAP-1 — Search progress:** WHILE place search runs, CommutePeek shall indicate searching.
- **CAP-1 — No results:** IF place search returns no matches, THEN CommutePeek shall display the no-results state.
- **CAP-1 — Search failure:** IF place search fails, THEN CommutePeek shall offer retry.
- **CAP-1 — Search isolation:** WHEN an obsolete search completes, CommutePeek shall preserve the active search state.
- **CAP-1 — Concrete destination:** IF no concrete destination is selected, THEN CommutePeek shall prevent saving.
- **CAP-1 — Search replacement:** WHEN the user replaces a selected destination, CommutePeek shall require a new concrete selection before saving.
- **CAP-1 — Required name:** IF the route name is blank or whitespace-only, THEN CommutePeek shall prevent saving.
- **CAP-1 — Duplicate names:** WHEN another route has the same display name, CommutePeek shall permit saving under a distinct route identity.
- **CAP-1 — Route name:** WHEN the user saves a named route, CommutePeek shall retain its display name.
- **CAP-1 — Initial mode:** WHEN adding a route, CommutePeek shall leave Driving and Transit unselected until the user chooses.
- **CAP-1 — Mode:** WHEN the user saves a route, CommutePeek shall retain its selected Driving or Transit mode.
- **CAP-1 — Required mode:** IF no supported travel mode is selected, THEN CommutePeek shall prevent saving.
- **CAP-1 — Origin choice:** WHEN adding a route, CommutePeek shall initially select Current Location in one mutually exclusive origin group.
- **CAP-1 — Fixed origin search:** WHEN Fixed starting point is selected, CommutePeek shall show its place search within the same form.
- **CAP-1 — Concrete fixed origin:** IF Fixed starting point lacks a selected concrete place, THEN CommutePeek shall prevent saving.
- **CAP-1 — Current origin:** WHEN Current Location is saved, CommutePeek shall identify that origin as current-location based.
- **CAP-1 / INV-5 — Location independence:** IF current location is denied or unavailable, THEN CommutePeek shall permit saving an otherwise valid route.
- **CAP-1 — Create:** WHEN the user saves a valid new route below capacity, CommutePeek shall add it to the saved routes.
- **CAP-1 — New-route order:** WHEN a new route is saved, CommutePeek shall append it to the saved list.
- **CAP-1 — Stable identity:** WHEN a route is created, CommutePeek shall assign a distinct identity retained across edits, reordering and restart.
- **CAP-1 — Capacity:** IF five routes already exist, THEN CommutePeek shall prevent adding a sixth route.
- **CAP-1 — Full-list editing:** WHILE five routes exist, CommutePeek shall permit editing existing routes.
- **CAP-1 — Edit form:** WHEN the user edits a route, CommutePeek shall populate the form with its saved configuration.
- **CAP-1 — Edit:** WHEN the user saves an edited route, CommutePeek shall replace only that route's configuration.
- **CAP-1 — Cancel:** WHEN the user cancels creation or editing, CommutePeek shall preserve saved configuration and order.
- **CAP-1 — Removal confirmation:** WHEN the user requests removal, CommutePeek shall ask for confirmation identifying the route.
- **CAP-1 — Removal cancellation:** WHEN the user cancels removal, CommutePeek shall preserve the saved route.
- **CAP-1 — Remove:** WHEN removal is confirmed, CommutePeek shall remove only the identified route.
- **CAP-1 — Capacity restored:** WHEN a route is removed from a full list, CommutePeek shall permit adding a replacement.
- **CAP-1 — Drag order:** WHEN the user drags a route to another list position, CommutePeek shall update saved order.
- **CAP-1 — Keyboard order:** WHEN the user invokes Move Up or Move Down, CommutePeek shall move that route within list bounds.
- **CAP-1 — Persistence:** WHEN the app restarts, CommutePeek shall restore saved route fields, identities and order.
- **CAP-1 — Save failure:** IF configuration persistence fails, THEN CommutePeek shall report failure without claiming the change was saved.
- **CAP-1 — Load failure:** IF saved configuration cannot be read, THEN CommutePeek shall report failure without replacing it with an empty configuration.
- **CAP-1 — Changed journey:** WHEN saved destination, mode, fixed origin or origin type changes, CommutePeek shall expose the route's comparison invalidation.
- **CAP-1 — Cosmetic change:** WHEN only name or order changes, CommutePeek shall preserve the route's comparison identity.
- **CAP-1 — Deletion event:** WHEN a saved route is removed, CommutePeek shall expose its identity to dependent consumers.
- **CAP-1 — Producer input:** WHEN saved routes are read, CommutePeek shall supply each identity, selected endpoints, origin type, mode and saved order.
- **CAP-1 — Keyboard access:** WHEN operated by keyboard, CommutePeek shall expose search, selection, editing, saving, removal and reordering actions.
- **CAP-1 — Accessible actions:** WHEN assistive technology inspects edit or remove, CommutePeek shall provide an action name identifying its route.

</frozen-after-approval>

## Code Map

- `Package.swift`: existing pure model library/test target; extend with macOS platform and executable host, preserving library use.
- `Sources/CommutePeekModel/RouteResult.swift`: reuse RouteID/ComparisonVersion; add Codable conformances if needed, preserving existing behavior.
- `Sources/CommutePeekModel/RouteConfiguration.swift` (new): selected-place coordinates/name/address, origin enum, supported mode, saved configuration and semantic revision.
- `Sources/CommutePeekModel/RouteStore.swift` (new): validated transactions, maximum five, stable order, persistence abstraction and committed change/deletion observations.
- `Sources/CommutePeekApp/` (new): native SwiftUI host, routes window, draft editor, search controller and MapKit adapter. No existing product UI to extend.
- `Tests/CommutePeekModelTests/RouteResultTests.swift`: preserve all model regression checks.
- `spikes/commutepeek-feasibility/native/`: disposable Xcode host and scripts; leave untouched. Its estimate/persistence design is unsuitable for this product contract.

## Tasks & Acceptance

**Execution:**
- [x] `Package.swift`, `Sources/CommutePeekModel/RouteConfiguration.swift`, `Sources/CommutePeekModel/RouteStore.swift`, `Tests/CommutePeekModelTests/RouteStoreTests.swift` — implement/test an end-to-end saved-route transaction and atomic persistence first, then widen to validation, capacity, edit, order, cancellation and failure safety.
- [x] `Sources/CommutePeekApp/PlaceSearch.swift`, `Sources/CommutePeekApp/RouteEditor.swift`, `Tests/CommutePeekAppTests/PlaceSearchTests.swift` — inject search service; test progress, results, no matches, retry and stale responses; require concrete selected places and explicit mode.
- [x] `Sources/CommutePeekApp/CommutePeekApp.swift`, `Sources/CommutePeekApp/RoutesView.swift` — launch into management; add/edit sheets, named confirmation, drag order and keyboard Move Up/Down; visible errors and retry on unreadable configuration.
- [x] `scripts/build-app.sh`, `App/Info.plist`, `README.md` — bundle the product executable as a separate runnable .app; document build/run/storage paths. No paid signing requirement or installation over spike.
- [x] `Tests/CommutePeekModelTests/RouteStoreTests.swift`, `Tests/CommutePeekAppTests/RouteDraftTests.swift` — cover every matrix row and approved story verification case, including public consumer events and persisted payload exclusions.
- [ ] This plan — record native smoke/search/restart/capacity/keyboard/drag/accessibility observations separately from synthetic tests; review, fix findings, verify and commit locally. Report any native check that cannot be completed without claiming acceptance.

## Implementation Notes

- 12 December 2026: Added the independent macOS 14 Swift package product host, draft/editor and injected MapKit search; preserved the disposable spike. Configuration uses one main-actor observable store and versioned atomic JSON. Consumer observations carry created configuration, old/new edits, deleted identity and saved order; no estimate integration is wired.
- Deterministic verification: `swift test` with the specified Xcode developer directory passed all 11 existing result tests and five new store/draft/search tests. Coverage includes atomic file restart, invalid file preservation, write failures without events, five-route capacity, duplicate names, semantic versus cosmetic revisions, committed deletion/order events, required fields and independent current/fixed origin validation, search progress/no matches/failure/retry/obsolete response/cancellation.
- `scripts/build-app.sh` passed release compilation, bundle creation and ad-hoc signing at `build/CommutePeek.app`. `git diff --check` passed.
- Native observations: not yet performed in this implementation pass. Live Apple place search, native app restart, five-route interactions, keyboard focus, drag ordering and accessibility inspection remain pending and must not be inferred from synthetic tests. No global permissions were changed; no server or watcher was started.

## Plan Change Log

## Review Triage Log

### Quick review — 12 December 2026

One independent quick lens reviewed the baseline diff and approved requirements. It reported no source defect, and one verification gap:

| Finding | Verdict | Route | Evidence / disposition |
|---|---|---|---|
| Required native acceptance observations are missing | medium | defer native verification | Confirmed. Computer Use could launch the app process but returned `cgWindowNotFound` for CommutePeek, Finder and Xcode; it supplied no usable window. This leaves real place selection, native restart, capacity interactions, dragging, keyboard focus and accessibility inspection unverified. Synthetic tests do not satisfy these native checks. No code change can be justified from the unavailable observation alone. |


## Design Notes

Use one authoritative main-actor store with immutable snapshots and explicit committed change values. Persist a versioned JSON configuration atomically under the product's Application Support directory; only a genuinely missing file means empty configuration. Decode/validate before enabling mutations; on read failure retain the file and offer retry. Write the candidate before replacing in-memory state or emitting events.

Reuse RouteID and ComparisonVersion from the accepted result model rather than introducing competing identities. Persist a comparison version per route; preserve it on rename/order and replace it on destination, travel mode or origin changes. Expose old/new route configuration and deletion identity for future consumers; do not wire result invalidation yet.

Use a new SPM executable plus a small bundling script as the minimal product host, initially macOS 14 or later for native SwiftUI APIs. Keep separate product identity/storage from the spike. The later WidgetKit story may add an Xcode host project when extension/signing integration requires it.

Keep destination and fixed-origin search instances independent. Query generations invalidate pending responses on edits, selection, cancellation and replacement; cancellation alone is insufficient. Search result selection captures concrete endpoint data, not typed text. Current Location is an origin enum case with no coordinates. Place search and draft validation require no CoreLocation authorization.

## Verification

**Commands:**
- `env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test` — all existing result tests and new configuration, draft and controlled-search tests pass.
- `env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift build -c release` — product and library compile.
- `scripts/build-app.sh` — creates a runnable product app bundle independently of spike and paid signing.
- `git diff --check` — clean whitespace.

**Native checks:** Launch the product, search/select two real places and configure both modes/origin types; restart and inspect unchanged IDs/fields/order. Edit/cancel, reorder by drag and keyboard, cancel/confirm removal, remove final route, fill five/edit/remove/add replacement. Check keyboard focus, separate accessible route action names, fixed-origin inline search, and saving without location access. Use controlled fixtures for persistence/search failures and capacity; label those synthetic. Do not change global location permissions to manufacture a denied state. Native UI observations remain distinct from deterministic tests.

### Plan approval — 12 December 2026

The user approved this plan and requested implementation without further routine approval checkpoints.

### Final verification — 12 December 2026

- Re-ran the full test command after strengthening failure-safety coverage: 18 tests passed (11 existing result tests, five store tests, one draft test and one search-controller test; the result ordering test also has two parameter cases).
- Added explicit failed edit/reorder checks preserving disk state, in-memory configuration and observer events; read-failure/schema-version/duplicate-ID rejection; fixed-to-current invalidation; unaffected-route isolation; and reorder boundary/no-op checks.
- Release compilation and `scripts/build-app.sh` passed; `codesign --verify --deep --strict build/CommutePeek.app` passed. No provider, result, widget or spike implementation was modified.
- Computer Use inventory showed the product process running. Attempts to obtain its window, and windows for Finder/Xcode, returned `cgWindowNotFound`. Native UI verification remains pending; no visual, keyboard, VoiceOver, drag or live-search acceptance is claimed. No location permissions or global settings were changed.
- The implementation is built, not user-accepted. The remaining unchecked execution task concerns native evidence; code review, synthetic checks, packaging and local recording are complete. No additional product decision is needed to run it.

### Matrix test audit

| Matrix row | Executed passing evidence | Native limit |
|---|---|---|
| Search ordering | `testStatesRetryAndObsoleteCompletions` | Real Apple results and keyboard selection pending |
| Draft validation / INV-5 | `testRequiredFieldsAndOriginsWithoutLocationServices` | Native form operation pending; no location dependency exists in configuration code |
| Identity and capacity | `testTransactionsIdentityCapacityRestartAndEvents`, `testFailedEditAndReorderKeepDiskStateAndEvents` | Five-route UI, drag and keyboard actions pending |
| Transaction boundaries | `testFailureSafetyValidationAndDraftIsolation`, `testFailedEditAndReorderKeepDiskStateAndEvents`, `testReadErrorsAndInvalidFilesNeverBecomeEmptyConfiguration`, `testAtomicFileRoundtripAndCorruptionPreserved` | Native cancel/confirmation and visible errors pending |
| Consumer contract | `testTransactionsIdentityCapacityRestartAndEvents`, `testFailedEditAndReorderKeepDiskStateAndEvents` | No future provider integration claimed |

### Native verification follow-up — observed unlocked session

Observed directly through cua_repl on the installed product:

- Existing K15t route opened with saved destination/address, Driving mode and selected fixed origin. A changed display-name draft was cancelled; the original saved name and list remained intact.
- Command-N opened Add Route. Driving and Transit were unselected (the Choose a mode segment was selected); Current location was selected; Save was disabled.
- Real destination search for Stadtbibliothek Stuttgart returned a concrete place and identifying address. Selecting it, entering the clearly named public test route `Native verification — Library`, choosing Transit and Fixed starting point, then selecting Stuttgart Hauptbahnhof through real search enabled Save. Saving appended it after K15t. No current-location permission was requested.
- The second route's reorder menu exposed Move Up enabled and Move Down disabled. Down/Return selected Move Up and moved the public test route before K15t. Its saved name/mode/endpoints remained intact.
- Two native drag attempts (handle and selected row content) did not change order. This is an observed failed automation attempt, not yet proof that drag reordering cannot work for a human. Needs investigation/retest.
- The accessibility snapshot presented each list row as a combined element containing edit/remove labels rather than distinct action elements; coordinate clicking Edit worked. Full keyboard access and VoiceOver remain unverified; investigate grouping before claiming accessible controls pass.

After an interruption, current saved configuration was read without modification: order remains Native verification — Library, K15t. The user's K15t configuration was preserved. The public test route and changed order are intentionally recorded as unfinished cleanup: restore K15t first and remove only the generated public test route through the native confirmation flow when its window is accessible.

Capacity, native restart, removal confirmation/cancellation and final cleanup remain pending. A resumed CUA lookup returned cgWindowNotFound for the installed app; Finder desktop could be observed but did not provide an actionable app window. Do not equate this with a confirmed locked screen or a failed application launch.
