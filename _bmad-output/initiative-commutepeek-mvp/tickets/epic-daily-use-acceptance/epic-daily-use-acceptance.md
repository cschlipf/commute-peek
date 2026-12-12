---
type: "epic"
title: "Establish personal daily-use suitability"
parent: "initiative-commutepeek-mvp"
covers: ["CAP-4"]
okrs: []
invariants: ["INV-1", "INV-2", "INV-3", "INV-4", "INV-5", "INV-6"]
sources: ["_bmad-output/initiative-commutepeek-mvp/initiative-commutepeek-mvp.md", "_bmad-output/brief-commutepeek/brief-commutepeek.md"]
companions: ["_bmad-output/initiative-commutepeek-mvp/implementation-backlog-proposal.md", "_bmad-output/initiative-commutepeek-mvp/mvp-implementation-plan.md"]
after: []
refined: false
risk: "medium"
---

# Establish personal daily-use suitability

## Description

The user receives evidence for representative Stuttgart connections, installed-app recovery and the two usual routes, and records a daily-use judgment. It consumes the working app; ordinary feature verification and installation remain with the delivering stories.

## Outcome

The user receives evidence for representative Stuttgart connections, installed-app recovery and the two usual routes, and records a daily-use judgment. It consumes the working app; ordinary feature verification and installation remain with the delivering stories.

## OKRs

No numerical OKRs or baselines agreed. Owns SC-5/6. These are validation checks, not invented target bands.

## Capabilities

| ID | Scope inherited from the initiative | Source |
|---|---|---|
| CAP-4 | Validate the installed personal-use app across restart, failures, permissions and the user's usual journeys. | _bmad-output/initiative-commutepeek-mvp/initiative-commutepeek-mvp.md, CAP-4 |

This scope mapping preserves parent IDs for the approved model and planned entries; it is not a refined Requirements section.

## Invariants

- **INV-1:** CommutePeek shall use native Apple services without provider-key setup or a paid Apple Developer membership.
- **INV-2:** When an estimate fails, CommutePeek shall distinguish its last successful duration and timestamp from current results.
- **INV-3:** When data is stale or unavailable, CommutePeek shall not display an actionable departure time or trend as current.
- **INV-4:** CommutePeek shall exclude long-term baseline collection and keep only short-lived trend comparison data.
- **INV-5:** When location is denied, CommutePeek shall continue updating destinations with fixed origins.
- **INV-6:** CommutePeek shall let macOS schedule widgets without promising five-minute desktop refreshes.

## Done when

- Representative Stuttgart car, bus, U-Bahn, S-Bahn and transfer journeys record observed ETA/departure behavior and unsupported cases; synthetic fixtures are never counted as real-route coverage.
- The installed integrated app records restart, permissions denied/allowed/re-enabled, fixed/current independence, offline/recovery, sleep/wake and physical-movement behavior, using prior feature evidence where appropriate.
- The actual two usual routes are confirmed and tried in daily use; the user records whether Apple-only estimates are useful. A missing second route or absent user judgment remains incomplete.
- Failures and limitations are reported without adding a provider, asserting reliability from a single trial or claiming Apple permission/legal clearance. Feature installation/tests remain owned by their delivering stories.

## Boundaries

Owns evidence and personal acceptance for the existing CAP-4, not a generic go-live phase. Consumes the installed product and feature verification. No public release, iOS work, extra provider, rating, legal review or invented numerical reliability target.

## References

- [initiative-commutepeek-mvp.md](../../../../_bmad-output/initiative-commutepeek-mvp/initiative-commutepeek-mvp.md)
- [brief-commutepeek.md](../../../../_bmad-output/brief-commutepeek/brief-commutepeek.md)
- [implementation-backlog-proposal.md](../../../../_bmad-output/initiative-commutepeek-mvp/implementation-backlog-proposal.md)
- [mvp-implementation-plan.md](../../../../_bmad-output/initiative-commutepeek-mvp/mvp-implementation-plan.md)

## Notes

- Decision: 2026-12-12 user approved the four-capability split and six-story build order. This envelope remains unrefined; planned entries need full criteria before implementation.
- Waits on confirmation of the actual usual second route and the user’s daily-use judgment at evaluation; this is a human acceptance input, not a new product-policy question.
- Decision: Full story-level requirements are refined against the approved brief and this envelope before new stories are marked ready; existing model approval is preserved.
