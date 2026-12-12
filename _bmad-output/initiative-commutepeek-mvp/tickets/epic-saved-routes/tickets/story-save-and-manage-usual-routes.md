---
id: 1
type: story
title: "Save and manage usual routes"
parent: epic-saved-routes
covers: [CAP-1]
okrs: []
invariants: [INV-1, INV-5]
context: [_bmad-output/initiative-commutepeek-mvp/tickets/epic-saved-routes/epic-saved-routes.md, _bmad-output/initiative-commutepeek-mvp/initiative-commutepeek-mvp.md, _bmad-output/brief-commutepeek/brief-commutepeek.md, _bmad-output/initiative-commutepeek-mvp/implementation-backlog-proposal.md, _bmad-output/design-direction-commutepeek/DESIGN.md, _bmad-output/design-direction-commutepeek/current-mock.md, _bmad-output/design-direction-commutepeek/commutepeek-consolidated-15.png, _bmad-output/design-direction-commutepeek/commutepeek-errors-15.png, _bmad-output/design-direction-commutepeek/commutepeek-coverage-15.png]
after: []
refined: true
hitl: false
risk: medium
---

# Save and manage usual routes

## Description

The user configures up to five routes in a native macOS app and manages them without requiring current location. Saved identities, endpoints, modes and order survive restart and supply later estimate and display stories.

## Requirements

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

## Invariants & Boundaries

- INV-1 — Native services and free Personal Team.
- INV-5 — Fixed-origin independence.
- Location unavailability does not block configuration. Actual estimate updates are verified in story3.2.
- Includes the initial product host/project needed to run route management on the target Mac. Do not turn the disposable spike into the product implicitly.
- Native Apple place search applies to both destination and fixed origin. Typed text alone is not a selected place. Switching to Current Location prevents use of a fixed origin for that route.
- Persist configuration only: selected places, user-entered names, mode, origin type, identities and order. Do not persist transient estimates, captured current coordinates or comparison history.
- This story supplies change/deletion information for later consumers; it does not calculate estimates or implement invalidation of running provider requests.
- Menu-bar and widget selection, deletion fallback and Maps handoff remain in stories4.1/4.2. Stable route identities/order support those later behaviors.
- Use US English, native controls and the accepted mock15 management flow. Preserve real place names; separate keyboard-focusable edit/trash actions from other row actions.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| Start / CAP-1 | Launch with no saved configuration | Route management reachable; Add Route available | Native app smoke check |
| Search / CAP-1 | Search destination and fixed origin; searching, results, no matches, failure, retry | Identifying addresses; correct state and retry; only active search responses shown | Controlled search tests and native search check |
| Selected place / CAP-1 | Typed text without selection; replace selected place; fixed origin without selected place | Save blocked for incomplete selections; valid selection permits saving when other required fields are valid | Form tests and keyboard check |
| Name and mode / CAP-1 | New form; blank/whitespace name; duplicate names; neither mode selected | No initial mode selected; blank name or missing mode blocks saving; duplicate names save with distinct IDs | Automated form/store tests and native form check |
| Origin / CAP-1, INV-5 | Current Location; fixed selected place; current-location permission denied/unavailable | One selected origin type; valid routes save without a location fix | Controlled permission inputs and native form check |
| Create/restart / CAP-1 | Save two distinct routes, one per mode and origin type; restart app | New routes appended; same names, places, modes, origin types, IDs and order restored | Persistence tests and native restart check |
| Capacity / CAP-1 | Save five routes; attempt sixth; edit existing; remove one; add replacement | Maximum five; no existing data lost; editing and replacement work | Automated store/form tests and native check |
| Draft cancellation / CAP-1 | Modify new/edit draft; cancel | Saved data, comparison identity, order and change observations unchanged | Automated transition tests |
| Edit identity / CAP-1 | Change destination, mode, fixed origin, current/fixed origin type separately | Only selected route changes; stable route ID; each semantic change exposes invalidation | Controlled change-observer tests |
| Cosmetic edit / CAP-1 | Rename; drag; Move Up/Down; restart | Identity/comparability retained; new name/order persists | Store/event tests and native keyboard/drag check |
| Remove / CAP-1 | Cancel confirmation; confirm removal; remove final route | Cancel preserves all; confirmation removes only selected ID; empty state offers Add Route | Event tests and native confirmation check |
| Failure safety / CAP-1 | Inject write failure or unreadable saved configuration | Error visible; unsuccessful write not claimed saved; unreadable data not silently replaced | Deterministic failure-injection tests |
| Configuration contract / CAP-1 | Observe saved routes before/after changes and relaunch | IDs/endpoints/origin type/mode/order available; semantic/cosmetic changes distinguishable; no transient estimates, captured current coordinates or comparison history persisted | Public-contract tests; inspect persisted payload |
| Accessibility / CAP-1 | Keyboard navigation and accessible action inspection | Visible focus; named edit/remove; selection, cancel/save, confirmation and reordering reachable | Native accessibility/keyboard check |

Verify: Launch the product host, create two routes through real place selection, restart, edit one, reorder them, and confirm removal. Repeat capacity and failure cases with controlled fixtures. Record native observations separately from synthetic evidence; retain the existing model regression checks.

## References

- parent — _bmad-output/initiative-commutepeek-mvp/tickets/epic-saved-routes/epic-saved-routes.md, Capabilities and Done when
- scope — _bmad-output/initiative-commutepeek-mvp/implementation-backlog-proposal.md, Approved story scopes and Shared contracts
- brief — _bmad-output/brief-commutepeek/brief-commutepeek.md, Accepted mock15 decisions and Resolved MVP policies
- design — _bmad-output/design-direction-commutepeek/DESIGN.md, Startpunkt: gemeinsame Radiogruppe and Verbindliche Zielsprache
- interactions — _bmad-output/design-direction-commutepeek/current-mock.md, Erhaltene Designrichtung, Zielverwaltung: Iconaktionen and Confirmed decisions
- mock — _bmad-output/design-direction-commutepeek/commutepeek-consolidated-15.png
- coverage — _bmad-output/design-direction-commutepeek/commutepeek-coverage-15.png

## Notes

- Decision: 2026-12-12 The user requested refinement only. No product implementation is started by this draft.
- Risk: medium; incorrect persistence or route identity can lose configuration or associate estimates with the wrong journey.
- Decision: The accepted backlog gives this story no prerequisites. The completed model story is continuity context, not a new dependency.
- Decision: Known Apple applicability/display/cache uncertainty remains deferred under the brief. Place-search/configuration work does not establish legal clearance.
- Decision: 2026-12-12 User requires a route name and permits duplicate names. Whitespace-only input does not supply a name.
- Decision: 2026-12-12 User requires explicit travel-mode selection and appending new routes to the end of the saved list.

- Validation: 2026-12-12 Independent Ticket review found no missing capability/dependency. Corrected launch expectation, added explicit missing-mode verification, and clarified persisted-data exclusions. The user approved the full requirements and verification on 12 December 2026.

- Decision: 2026-12-12 User approved the draft requirements and verification, authorizing refinement and its local commit. No implementation start requested.
