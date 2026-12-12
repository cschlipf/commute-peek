---
type: "epic"
title: "Inspect routes in the menu bar and desktop widgets"
parent: "initiative-commutepeek-mvp"
covers: ["CAP-3"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-3", "INV-5", "INV-6"]
sources: ["_bmad-output/initiative-commutepeek-mvp/initiative-commutepeek-mvp.md", "_bmad-output/brief-commutepeek/brief-commutepeek.md"]
companions: ["_bmad-output/initiative-commutepeek-mvp/implementation-backlog-proposal.md", "_bmad-output/initiative-commutepeek-mvp/mvp-implementation-plan.md", "_bmad-output/design-direction-commutepeek/current-mock.md", "_bmad-output/design-direction-commutepeek/DESIGN.md"]
after: []
refined: false
risk: "medium"
---

# Inspect routes in the menu bar and desktop widgets

## Description

The user inspects matching results in the popover, selected menu bar route and independently configured small or medium widgets, then opens the intended route in Maps. Explicit selections survive reordering and follow the accepted deletion rules.

## Outcome

The user inspects matching results in the popover, selected menu bar route and independently configured small or medium widgets, then opens the intended route in Maps. Explicit selections survive reordering and follow the accepted deletion rules.

## OKRs

No numerical OKRs or baselines agreed. Owns SC-1/4. These are validation checks, not invented target bands.

## Capabilities

| ID | Scope inherited from the initiative | Source |
|---|---|---|
| CAP-3 | Present the same results in one-route small and two-route medium widgets, plus an up-to-five-route popover and one selected menu bar route. Include independent widget selection, direct star switching, Maps handoff and accepted deletion fallbacks. | _bmad-output/initiative-commutepeek-mvp/initiative-commutepeek-mvp.md, CAP-3 |

This scope mapping preserves parent IDs for the approved model and planned entries; it is not a refined Requirements section.

## Invariants

- **INV-1:** CommutePeek shall use native Apple services without provider-key setup or a paid Apple Developer membership.
- **INV-2:** When an estimate fails, CommutePeek shall distinguish its last successful duration and timestamp from current results.
- **INV-3:** When data is stale or unavailable, CommutePeek shall not display an actionable departure time or trend as current.
- **INV-5:** When location is denied, CommutePeek shall continue updating destinations with fixed origins.
- **INV-6:** CommutePeek shall let macOS schedule widgets without promising five-minute desktop refreshes.

## Done when

- One saved real route first works in the native menu bar/popover and small widget, with matching duration, identity, per-route successful-request timestamp, freshness, previous/error state, trend and paired departure.
- The popover handles five routes; star selection changes and persists the menu bar route without a new query or closing the popover. Other row clicks open the intended origin/destination/mode in Maps.
- Small widgets show one route and medium widgets two distinct independently selected routes. Reordering preserves explicit selections; deleted widget routes request replacement only in the affected slot.
- Deleting the selected menu bar route chooses the next in saved order with wraparound; no routes shows the app icon and Add Route. Retry is disabled in flight; no generic MapKit error is relabelled as a proven connection outage.
- Consumers reject expired and prior-session snapshots; requested timeline transitions remove current trend/actionable departure after the agreed boundaries without promising exact macOS render times.
- The installable free-Personal-Team app and widgets pass keyboard/VoiceOver, full-name access, long strings, hours/minutes, day changes, Dark Mode and actual system-tint checks. UI text uses US English and system locale/time preferences.

## Boundaries

Owns native menu bar/popover, WidgetKit configuration/rendering, explicit selections, Maps handoff and consumer-side session/expiry rejection. Consumes the provider/snapshot contract rather than independently calculating estimates or trends. Includes free Personal Team/App Group installation needed for first-glance delivery, not a standalone setup task.

## References

- [initiative-commutepeek-mvp.md](../../../../_bmad-output/initiative-commutepeek-mvp/initiative-commutepeek-mvp.md)
- [brief-commutepeek.md](../../../../_bmad-output/brief-commutepeek/brief-commutepeek.md)
- [implementation-backlog-proposal.md](../../../../_bmad-output/initiative-commutepeek-mvp/implementation-backlog-proposal.md)
- [mvp-implementation-plan.md](../../../../_bmad-output/initiative-commutepeek-mvp/mvp-implementation-plan.md)
- [current-mock.md](../../../../_bmad-output/design-direction-commutepeek/current-mock.md)
- [DESIGN.md](../../../../_bmad-output/design-direction-commutepeek/DESIGN.md)

## Notes

- Decision: 2026-12-12 user approved the four-capability split and six-story build order. This envelope remains unrefined; planned entries need full criteria before implementation.
- Decision: Full story-level requirements are refined against the approved brief and this envelope before new stories are marked ready; existing model approval is preserved.
