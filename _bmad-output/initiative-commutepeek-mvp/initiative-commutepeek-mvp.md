---
type: initiative
title: CommutePeek macOS MVP for daily use
risk: medium
sources:
  - _bmad-output/brief-commutepeek/brief-commutepeek.md
  - _bmad-output/design-direction-commutepeek/current-mock.md
companions:
  - _bmad-output/initiative-commutepeek-mvp/mvp-implementation-plan.md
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
| CAP-1 | Save and manage up to five destinations with name, mode and optional fixed origin; blank means current location. | Brief Scope, Origins, SC-1/2 |
| CAP-2 | Produce shared current estimates, same-response transit departure, short-lived trend and separate last-success/error state. | Brief SC-3/7/8/9 |
| CAP-3 | Present the same results in native menu bar and desktop widget, with Maps handoff and direct menu-bar destination switching. | Brief SC-1/4; current-mock user corrections |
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
- Both surfaces show matching data identities, origin/mode and last-success timestamps; handoff preserves selected journey.
- A real failure preserves the previous successful duration for the same journey and shows its age/error; a never-successful journey remains unavailable.
- Trend and departure satisfy SC-7/8, including failure/reset and stale states; no history is fabricated for warmup.
- Installed app passes fixed/current-origin, permission, offline/recovery and sleep/wake regression checks; user records daily-use judgment.

## Boundaries
Personal macOS use first; no public distribution, iOS port, alternative providers, learned long-term baseline, delay/cancellation rating or embedded navigation. BL-1 iOS remains later backlog. Do not start a launch or legal review implicitly.

## References
- brief — _bmad-output/brief-commutepeek/brief-commutepeek.md
- design draft — _bmad-output/design-direction-commutepeek/current-mock.md
- implementation companion — _bmad-output/initiative-commutepeek-mvp/mvp-implementation-plan.md

## Notes
- Decision: 2026-12-12 user authorized brief update and concrete MVP planning; no production implementation started in this planning turn.
- Decision: Legal assessment remains explicitly deferred; no legal exception or launch clearance established.
- Assumption: Personal use remains the first delivery; distribution is later.
- Open question: Confirm widget sizes, destination selection and five-destination presentation; small1/medium2 remain mock proposals.
- Open question: Confirm final trend age/gap/distance thresholds; spike35min/10min/250m remain provisional.
- Open question: Confirm menu-bar selection control and deletion fallback; direct switching is requested, star/fallback mechanics are proposals.
- Open question: Set retention/reset behavior for a last successful current-origin estimate after movement and across restart; do not invent a TTL.

- Decision: 2026-12-12 Story1 is a model-only verification contract for the result/error part of CAP-2, explicitly requested by the user. Other capabilities remain unsliced; this is not a complete initiative breakdown.
