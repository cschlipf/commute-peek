# MVP implementation sequence

Status: planning draft, 12 December 2026. Parent: [CommutePeek MVP](initiative-commutepeek-mvp.md). No implementation dates or effort estimates promised; no production stories marked ready before their dependencies are settled.

## Spike close

The core feasibility objective is closed, with explicit sample limits. Keep throwaway diagnostics separate from the product; reuse verified policies and tests intentionally. Never treat five synthetic entries as five configured real routes.

| Evidence | Proven in the spike | Residual limit |
|---|---|---|
| [Desktop expiry](../prototype-plan-commutepeek-feasibility/expiry-transition-verification.md) | Fresh9:51, stale10:06 with corrected future entries | One sampled transition, not exact scheduling |
| [Sleep/wake](../prototype-plan-commutepeek-feasibility/sleep-wake-verification.md) | Actual sleep, stale state, automatic recovery | Maintenance dark wakes; one trial |
| [Location](../prototype-plan-commutepeek-feasibility/location-verification.md) | Allowed, denied isolation, re-enabled recovery; fixed-origin independence | Re-enable used explicit Refresh; physical movement/global disabled not live-tested |
| [Network](../prototype-plan-commutepeek-feasibility/offline-verification.md) | Real outage error and timer-only genuine recovery | Network switching user-reported; latency not continuously measured |
| [Transit departure](../prototype-plan-commutepeek-feasibility/transit-departure-verification.md) | Candidate matches sampled connection and walking access | No connection ID; approximate walk timing/documentation discrepancy |
| [Trend/capacity](../prototype-plan-commutepeek-feasibility/autonomous-feasibility-verification.md) | Deterministic boundaries, resets, five-entry fixture, desktop rendering | No real five-destination scheduler or everyday-use assessment |

Not blockers for planning: unmeasured broad accuracy, physical movement trial, global Location Services disabled and long-run reliability. Include relevant regression checks during MVP verification. Legal question stays a separate unresolved decision; do not call it cleared.

## Ordered delivery slices

| Order | Deliverable | Completion evidence | Dependency |
|---|---|---|---|
| 1 | Journey/result model and honest failure state: immutable last success plus latest attempt/error, per-journey identity, shared presentation | Success→error retains previous duration/timestamp; first failure has no duration; configuration change cannot reuse unrelated result | SC-9 settled; moving-origin retention policy recorded before implementing that edge |
| 2 | Native destination setup and local persistence: search/select place, name, mode, current/fixed origin; edit/remove; maximum five | Two distinct saved journeys survive restart, edits bind correct endpoints, sixth is handled, denied location still permits saving | Slice1; confirm removal/sorting behavior before dependent UI |
| 3 | One multi-journey producer and shared snapshot: sequential requests, fixed/current independence, no overlapping refresh, latest error + last success, trend/departure | Mixed modes/origins, one failed journey doesn't erase another, stopped/throttled state honest, clocks and identity consistent | Slices1–2; final comparison/reset policy |
| 4 | Native menu-bar popover and collapsed destination selection; Maps handoff | Direct switching without new query; old/missing values honest; keyboard and accessibility checks | Slice3; confirm selection control/fallback |
| 5 | Product WidgetKit surfaces and destination selection | Confirmed sizes render real data, long names/durations/day changes; error and previous success fit; no misleading arrows/departure | Slice3; widget UX decision, use current mock as draft |
| 6 | Installable personal-use build and daily-use verification | Same free team, app restart, five-minute awake target, widget system limits, offline/recovery, location/sleep regressions, user judgment | Slices1–5; actual usual second destination supplied for final evaluation |

First thin vertical slice should prove one saved journey → real estimate → last-success/error rendering on both surfaces before expanding to all five. Slice numbers are a proposed build order, not created or started tickets.

## Existing design to preserve and decisions to settle

Current design reference is consolidated mock10, not the older memory-derived mock6. Preserve confirmed corrections: concise native presentation; direct menu-popover switching; hours/minutes formatting; one origin choice group; transit origin and departure in one line, e.g. Ab Büro um12:34. Error+previous success is a new confirmed requirement and needs layout work in both surfaces. Star selection, small1/medium2 sizing and fallback after deleting selection remain proposals. No silent approval of every mock detail.

## Storage and freshness boundaries

Persist user-entered saved journey configuration for setup. That is distinct from Apple-derived latest results and the five-prior transient comparison buffer. Keep last-success timestamp separate from failed-attempt time. Do not carry comparisons across destination/mode/meaningful-origin changes. Last-success retention lifetime, location-movement invalidation and restart behavior remain open; the small count of records alone does not settle these policies or legal terms.

## Immediate next work

Define the per-journey result/failure contract and make it reviewable as the first story. Sally should resolve error/previous-value presentation and remaining widget/menu-bar interactions in a fresh design session; existing mock avoids starting over. Then refine only the next implementation story against those decisions. Product code has not been started by this plan.


## First story draft

[Letzten erfolgreichen Wert bei Fehlern nachvollziehbar erhalten](tickets/story-last-success-and-error.md) is registered as entry1, covering only the result/error contract of CAP-2. Its requirements and verification were approved on 12 December; it is ready to start but has not started. Freshness/invalidating comparison arrive as inputs; no open product TTL, moving-origin policy, restart retention or UI layout is decided. The later vertical integration still needs the remaining slices above. No product code was changed.
