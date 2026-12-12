---
type: "epic"
title: "Get comparable estimates with honest failure state"
parent: "initiative-commutepeek-mvp"
covers: ["CAP-2"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-3", "INV-4", "INV-5"]
sources: ["_bmad-output/initiative-commutepeek-mvp/initiative-commutepeek-mvp.md", "_bmad-output/brief-commutepeek/brief-commutepeek.md"]
companions: ["_bmad-output/initiative-commutepeek-mvp/implementation-backlog-proposal.md", "_bmad-output/initiative-commutepeek-mvp/mvp-implementation-plan.md"]
after: []
refined: false
risk: "medium"
---

# Get comparable estimates with honest failure state

## Description

Saved routes receive isolated car or transit estimates, bounded recent trends and an explicitly non-current previous success on failure. Shared consumers receive one session-bound result with the resolved freshness and expiry rules.

## Outcome

Saved routes receive isolated car or transit estimates, bounded recent trends and an explicitly non-current previous success on failure. Shared consumers receive one session-bound result with the resolved freshness and expiry rules.

## OKRs

No numerical OKRs or baselines agreed. Owns SC-3/7/8/9. These are validation checks, not invented target bands.

## Capabilities

| ID | Scope inherited from the initiative | Source |
|---|---|---|
| CAP-2 | Produce shared current estimates, same-response transit departure, short-lived trend and separate last-success/error state. Transit duration and trend use arrival minus origin departure, including walking/transfers and excluding initial waiting. | _bmad-output/initiative-commutepeek-mvp/initiative-commutepeek-mvp.md, CAP-2 |

This scope mapping preserves parent IDs for the approved model and planned entries; it is not a refined Requirements section.

## Invariants

- **INV-1:** CommutePeek shall use native Apple services without provider-key setup or a paid Apple Developer membership.
- **INV-2:** When an estimate fails, CommutePeek shall distinguish its last successful duration and timestamp from current results.
- **INV-3:** When data is stale or unavailable, CommutePeek shall not display an actionable departure time or trend as current.
- **INV-4:** CommutePeek shall exclude long-term baseline collection and keep only short-lived trend comparison data.
- **INV-5:** When location is denied, CommutePeek shall continue updating destinations with fixed origins.

## Done when

- The existing approved model verification table passes unchanged, including success/error separation, independent routes, out-of-order attempts and invalidation.
- Saved routes receive sequential, non-overlapping real estimates with isolated location/provider failures, retry/recovery, honest throttling and the five-minute running/awake target.
- Transit arrival minus origin departure from the same response produces 42 minutes for request 4:42 PM, departure 4:48 PM, arrival 5:30 PM; missing departure never uses a request-to-arrival fallback.
- The brief’s exact 600s freshness, 1800s expiry, five-prior/2100s sample age/600s gap/250m movement policies pass controlled-clock and comparison tests, including equality, invalid time, repeated failures, small accumulating movement and unknown origin.
- One minimal atomic session/version/expiry snapshot is backup-excluded; no raw comparison buffer, captured current coordinates, geometry or history is shared. Relaunch rejects old sessions; expiry/purge and suspended-host reads follow the brief.
- The Real estimates story owns result-sharing-contract.md before native consumers integrate. Record unsupported provider behavior and surface the existing Apple applicability/display/cache dependency before relying on it.

## Boundaries

Owns the model, MapKit/CoreLocation integration, request ordering, in-memory comparisons, temporary snapshot publishing and its single shared contract. Saved routes owns configuration; glance surfaces owns native consumers. No long-term history, raw-coordinate sharing or surface layouts.

## References

- [initiative-commutepeek-mvp.md](../../../../_bmad-output/initiative-commutepeek-mvp/initiative-commutepeek-mvp.md)
- [brief-commutepeek.md](../../../../_bmad-output/brief-commutepeek/brief-commutepeek.md)
- [implementation-backlog-proposal.md](../../../../_bmad-output/initiative-commutepeek-mvp/implementation-backlog-proposal.md)
- [mvp-implementation-plan.md](../../../../_bmad-output/initiative-commutepeek-mvp/mvp-implementation-plan.md)

## Notes

- Decision: 2026-12-12 user approved the four-capability split and six-story build order. This envelope remains unrefined; planned entries need full criteria before implementation.
- Decision: The existing approved model remains independently ready with `after: []`; only producer integration waits for saved routes. Do not add a whole-epic gate.
- Decision: Trend and snapshot/session publishing belong to Real estimates, before native First glance consumers; no backwards producer-to-surface dependency.
- Waits on Apple applicability/display/cache clarification before relying on the affected permissions; legal assessment remains deferred, not cleared by the product TTL.
- Decision: Full story-level requirements are refined against the approved brief and this envelope before new stories are marked ready; existing model approval is preserved.
