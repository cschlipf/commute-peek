---
type: initiative
title: CommutePeek macOS MVP for daily use
risk: medium
sources:
  - _bmad-output/brief-commutepeek/brief-commutepeek.md
  - _bmad-output/design-direction-commutepeek/current-mock.md
companions:
  - _bmad-output/initiative-commutepeek-mvp/mvp-implementation-plan.md
  - _bmad-output/initiative-commutepeek-mvp/implementation-backlog-proposal.md
---
# CommutePeek macOS MVP for daily use

## Description
Turn the disposable feasibility spike into a native personal-use application with saved journeys, shared desktop/menu-bar results and honest failure handling.

## Outcome
The user can configure their usual journeys once and inspect current or clearly marked previous estimates without reopening a route planner.

## OKRs
No numerical usability, accuracy or reliability targets agreed. Preserve SC-1 through SC-9 as validation checks, not invented numerical OKRs.

## Capabilities
| ID | Capability | Source |
|---|---|---|
| CAP-1 | Save and manage up to five routes with name, destination, mode and optional fixed origin; blank means current location. Include confirmed removal and locally persisted drag/keyboard reordering. | Brief Scope, Origins, SC-1/2 |
| CAP-2 | Produce shared current estimates, same-response transit departure, short-lived trend and separate last-success/error state. Transit duration and trend use arrival minus origin departure, including walking/transfers and excluding initial waiting. | Brief SC-3/7/8/9 |
| CAP-3 | Present the same results in one-route small and two-route medium widgets, plus an up-to-five-route popover and one selected menu bar route. Include independent widget selection, direct star switching, Maps handoff and accepted deletion fallbacks. | Brief SC-1/4; current-mock user corrections |
| CAP-4 | Validate the installed personal-use app across restart, failures, permissions and the user's usual journeys. | Brief SC-5/6; spike evidence |

## Invariants
- **INV-1:** CommutePeek shall use native Apple services without provider-key setup or a paid Apple Developer membership.
- **INV-2:** When an estimate fails, CommutePeek shall distinguish its last successful duration and timestamp from current results.
- **INV-3:** When data is stale or unavailable, CommutePeek shall not display an actionable departure time or trend as current.
- **INV-4:** CommutePeek shall exclude long-term baseline collection and keep only short-lived trend comparison data.
- **INV-5:** When location is denied, CommutePeek shall continue updating destinations with fixed origins.
- **INV-6:** CommutePeek shall let macOS schedule widgets without promising five-minute desktop refreshes.

## Done when
- User saves two different journeys and sees unchanged configuration after restarting the app; capacity and limit are exercised with five entries.
- Both surfaces show matching data identities, origin/mode and last-success timestamps; handoff preserves selected journey. Small/medium widgets show one/two independent routes; popover handles five.
- Reordering survives restart without changing selections; removal follows menu bar wraparound and per-widget-slot replacement rules, including the no-routes state.
- A request at 4:42 PM with departure 4:48 PM and arrival 5:30 PM yields 42 minutes on both surfaces and in transit trend samples, not 48 minutes. Walking access/transfers remain included; unsupported departure data is handled honestly.
- A real failure preserves the previous successful duration for the same journey and shows its age/error; a never-successful journey remains unavailable.
- Trend and departure satisfy SC-7/8, including failure/reset and stale states; no history is fabricated for warmup.
- Installed app passes fixed/current-origin, permission, offline/recovery and sleep/wake regression checks; user records daily-use judgment.

## Accepted design contract — mock 15
- Use [mock 15’s confirmed decisions](../design-direction-commutepeek/current-mock.md#confirmed-decisions--december-12-2026). “Route” is the saved configuration; “destination” is the endpoint. UI uses US English.
- Persist route order and menu bar selection. Reordering by drag or accessible Move Up / Move Down preserves explicitly selected route identities on all surfaces.
- Removing the selected menu bar route selects the next remaining route in saved order, wrapping to the first; no routes means app icon and Add Route. Widget slots select independently of the menu bar; removal requests replacement only in the affected slot, with no silent substitution.
- Retain only a comparable last success on error, visibly non-current with its own timestamp; suppress trend/actionable departure and isolate other routes. Denied location offers Open Location Settings / Edit Route; temporary unavailability offers Try Again / Edit Route. Saving remains possible without location; fixed-origin routes remain independent.
- Transit duration = same-response arrival minus origin departure, not arrival minus request. Both surfaces and all trend samples share that basis; changing basis resets comparison. Missing departure permits only an independently valid trip duration, never a request-to-arrival fallback.

## Resolved product policies

The [brief’s resolved MVP policies](../brief-commutepeek/brief-commutepeek.md#resolved-mvp-policies--12-december-2026) are the authoritative boundary contract for freshness, retention, trend resets, origin comparability, session restart and temporary sharing. John selected these defaults under the user's request to resolve the questions; no implementation is started.

Verification must cover the exact 10-minute freshness, 30-minute retention, 35-minute sample age, 10-minute gap and 250m movement boundaries, unknown origin, repeated failures without expiry extension, new-session rejection and expiration while the host is absent. Product values are now decided; real route coverage, native behavior and daily-use acceptance remain validation tasks. The brief records the checked Apple terms and remaining applicability/display permission uncertainty; legal review remains deferred, without asserting clearance.

## Boundaries
Personal macOS use first; no public distribution, iOS port, alternative providers, learned long-term baseline, delay/cancellation rating or embedded navigation. BL-1 iOS remains later backlog. Do not start a launch or legal review implicitly.

Touch points: MapKit place search is consumed by saved routes; MapKit routing and CoreLocation by shared estimates; Apple Maps handoff, WidgetKit and free Personal Team/App Group setup by glance surfaces. These services are configured or consumed, not built as separate capabilities.

## Approved implementation backlog — 12 December 2026

The [approved backlog](implementation-backlog-proposal.md) records the six-story implementation order and policy checks. The [active index](tickets/tickets.toml) assigns one capability per epic:

| Epic | Capability | State |
|---|---|---|
| [Save and manage usual routes](tickets/epic-saved-routes/epic-saved-routes.md) | CAP-1 | Scope approved; unrefined |
| [Comparable estimates and honest failure state](tickets/epic-shared-estimates/epic-shared-estimates.md) | CAP-2 | Scope approved; existing model story refined, integration entry unrefined |
| [Menu bar and desktop widgets](tickets/epic-glance-surfaces/epic-glance-surfaces.md) | CAP-3 | Scope approved; unrefined |
| [Personal daily-use suitability](tickets/epic-daily-use-acceptance/epic-daily-use-acceptance.md) | CAP-4 | Scope approved; unrefined |

The model story remains independently ready with no prerequisites. Five later entries are planned with refinement required; producer integration waits for model and saved routes, native consumers wait for the producer contract, and daily-use acceptance waits for the integrated surfaces. No implementation is authorized by this backlog approval.

## References
- brief — _bmad-output/brief-commutepeek/brief-commutepeek.md
- design draft — _bmad-output/design-direction-commutepeek/current-mock.md
- implementation companion — _bmad-output/initiative-commutepeek-mvp/mvp-implementation-plan.md

## Notes
- Decision: 2026-12-12 user authorized brief update and concrete MVP planning; no production implementation started in this planning turn.
- Decision: Legal assessment remains explicitly deferred; no legal exception or launch clearance established.
- Assumption: Personal use remains the first delivery; distribution is later.
- Decision: Mock 15 widget sizes, independent selection, five-route popover, star switching, deletion fallback and accessible persistent reordering are accepted; native behavior still requires validation.
- Decision: Adopt five prior in-memory samples, maximum age35min, reset for gaps>10min and movement>250m from the fixed comparison anchor; the brief defines boundary behavior.
- Decision: Fresh through10min; non-current immediately on failure; last success expires at30min. Temporary sharing is bounded and backup-excluded; no result/history reuse after host relaunch. Apple permission remains an external dependency, not a TTL-based clearance.
- Decision: Movement>250m from the captured last-success origin invalidates that value; unknown origin permits only a labelled non-current previous value before expiry. Restart preserves configuration/selections only. See the brief for full rules.

- Decision: 2026-12-12 The original Story1 is a model-only verification contract for the result/error part of CAP-2, explicitly requested by the user. Its approved criteria remain unchanged under Shared estimates as story 3.1.

- Decision: 2026-12-12 user requested alignment of the brief, initiative and implementation plan only. No implementation is authorized or started by this update.
- Decision: 2026-12-12 user approved Sofia's four-capability split and six-story build order and instructed creation/commit of the backlog. Four epic envelopes and six entries are registered; full new story criteria remain unapproved. No product implementation is started.
- Decision: Saved routes owns configuration/identity/change events; shared estimates owns producer/trend/session-expiry publishing; glance surfaces owns consumers/selections/Maps; daily-use acceptance owns actual-route evidence and user judgment. Setup, installation and feature verification remain with delivering stories.
- Decision: The independent model may start first. Producer integration depends on model and saved routes; first native glance depends on the producer snapshot contract; multi-route selection follows first glance; acceptance follows integrated feature delivery. Exact prerequisites live on consuming entries, without a whole-epic gate on the model.
