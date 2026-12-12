---
type: "epic"
title: "Save and manage usual routes"
parent: "initiative-commutepeek-mvp"
covers: ["CAP-1"]
okrs: []
invariants: ["INV-1", "INV-5"]
sources: ["_bmad-output/initiative-commutepeek-mvp/initiative-commutepeek-mvp.md", "_bmad-output/brief-commutepeek/brief-commutepeek.md"]
companions: ["_bmad-output/initiative-commutepeek-mvp/implementation-backlog-proposal.md", "_bmad-output/initiative-commutepeek-mvp/mvp-implementation-plan.md", "_bmad-output/design-direction-commutepeek/current-mock.md", "_bmad-output/design-direction-commutepeek/DESIGN.md"]
after: []
refined: false
risk: "medium"
---

# Save and manage usual routes

## Description

The user saves, edits, removes and reorders up to five routes, with configuration surviving restart. It supplies stable route identities and configuration changes to the estimates and display capabilities.

## Outcome

The user saves, edits, removes and reorders up to five routes, with configuration surviving restart. It supplies stable route identities and configuration changes to the estimates and display capabilities.

## OKRs

No numerical OKRs or baselines agreed. Owns SC-2. These are validation checks, not invented target bands.

## Capabilities

| ID | Scope inherited from the initiative | Source |
|---|---|---|
| CAP-1 | Save and manage up to five routes with name, destination, mode and optional fixed origin; blank means current location. Include confirmed removal and locally persisted drag/keyboard reordering. | _bmad-output/initiative-commutepeek-mvp/initiative-commutepeek-mvp.md, CAP-1 |

This scope mapping preserves parent IDs for the approved model and planned entries; it is not a refined Requirements section.

## Invariants

- **INV-1:** CommutePeek shall use native Apple services without provider-key setup or a paid Apple Developer membership.
- **INV-5:** When location is denied, CommutePeek shall continue updating destinations with fixed origins.

## Done when

- Two distinct saved routes, their stable identities and saved order survive host restart; five can be saved and a sixth is handled without losing existing routes.
- Destination and optional fixed-origin place search require a selected concrete place; current/fixed origin uses one mutually exclusive choice group. Save remains possible without current location.
- Create/edit/cancel/confirmed removal and drag/Move Up/Move Down reordering work with keyboard access. Semantic changes emit invalidation/deletion events; cosmetic edits preserve identities.
- Route configuration supplies producer endpoints and mode without storing transient estimates, captured current coordinates or comparison history.

## Boundaries

Owns configuration, stable IDs, order and change/deletion events. Shared estimates owns results and comparability; glance surfaces owns explicit selections and deletion fallbacks. Includes initial host/project setup needed for the working route-management journey. Consumes MapKit place search; no provider backend.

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
