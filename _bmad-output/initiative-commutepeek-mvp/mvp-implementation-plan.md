# MVP implementation sequence

Status: backlog split/order approved and registered, 12 December 2026. This update authorizes documentation and backlog commit only; do not start implementation. Parent: [CommutePeek MVP](initiative-commutepeek-mvp.md). No implementation dates or effort estimates promised; only the original model story has approved full criteria.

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
| 1 | Journey/result model and honest failure state: immutable last success plus latest attempt/error, per-journey identity, shared presentation | Success→error retains previous duration/timestamp; first failure has no duration; configuration change cannot reuse unrelated result | SC-9 settled; resolved movement/retention policy in brief; model receives explicit invalidation inputs |
| 2 | Native route setup and local persistence: search/select destination, name, mode, current/fixed origin; edit/confirmed removal; maximum five; drag and accessible keyboard reordering | Two distinct saved routes and order survive restart; edits bind correct endpoints; sixth is handled; denied location permits saving; reordering preserves selections | Slice1; mock 15 removal and reordering rules accepted |
| 3 | One multi-journey producer and shared snapshot: sequential requests, fixed/current independence, no overlapping refresh, latest error + last success, trend/departure | Mixed modes/origins; isolated failures; honest stopped/throttled state; consistent clocks/identity; same-response transit arrival minus departure on both surfaces and in trend samples | Slices1–2; apply resolved comparison/reset policy; track Apple permission dependency |
| 4 | Native up-to-five-route popover, star selection of one collapsed menu bar route, and Maps handoff | Direct switching without query or closing popover; persisted selection; next-in-order/wraparound deletion fallback; empty-state Add Route; honest old/missing values; keyboard/accessibility checks | Slice3; mock 15 selection/fallback accepted |
| 5 | Product WidgetKit surfaces: small one route, medium two distinct independently selected routes | Real data in accepted sizes; long names/durations/day changes; error/previous success fit; deleted selection requests replacement only in affected slot; no misleading arrows/departure | Slice3; mock 15 widget rules accepted; native WidgetKit configuration/rendering validation required |
| 6 | Installable personal-use build and daily-use verification | Same free team, app restart, five-minute awake target, widget system limits, offline/recovery, location/sleep regressions, user judgment | Slices1–5; actual usual second destination supplied for final evaluation |

The first thin vertical slice proves one saved route → real estimate → last-success/error rendering on both surfaces before expanding to all five. The table above describes delivery responsibilities; the [approved six-story backlog](implementation-backlog-proposal.md) and [active epic index](tickets/tickets.toml) now own the actual breakdown. Trend and minimal snapshot/session/expiry publishing belong to Real estimates before native First glance consumers; feature installation remains with its delivering story. Five entries are planned and require refinement; none has started.

## Accepted design to preserve — mock 15

Use [current mock 15](../design-direction-commutepeek/current-mock.md#confirmed-decisions--december-12-2026), including its consolidated, error and coverage sheets. Earlier mock10 and proposal/open labels for the accepted interactions are superseded.

- Use “route” for saved origin/destination/mode configurations and “destination” for the endpoint. UI is US English; retain real place names and honor system locale/time preferences. Preserve native typography, hours/minutes formatting, and the single current/fixed-origin choice group.
- Small widget shows one route; medium shows two distinct independently selected routes. Popover shows up to five; menu bar shows one selected route. Star selection is persisted, leaves the popover open and triggers no routing query; other row clicks open Maps.
- Confirm removal. Deleting the selected menu bar route selects the next remaining route in saved order, wrapping to first; none left means app icon and Add Route. Deleted widget selections ask for replacement per affected slot, leaving other slots working without silent substitution.
- Persist drag reordering with accessible Move Up / Move Down alternatives; preserve explicit route selections across reordering.
- On error, label the comparable last success non-current with its successful timestamp, separate from the failed attempt. Suppress trend and actionable departure immediately; leave other routes unaffected. Menu bar warning plus previous duration/unavailable links to popover detail and retry. Prevent parallel retries. “No connection” requires actual connection-failure evidence, not a generic MapKit code.
- Saving remains possible without location. Denied permission offers Open Location Settings / Edit Route; temporary unavailability offers Try Again / Edit Route. Initial permission uses the native system flow; fixed-origin routes remain independent.
- Protect duration/departure from long-name truncation; full names remain available to assistive technology/tooltips. Native geometry, keyboard/VoiceOver, Dark Mode, actual system tint and dynamic strings still require implementation validation. Static sheets do not prove these behaviors.

## Transit duration and trend calculation

The accepted product duration is **arrival minus origin departure for the same connection and ETA response**, including walking access and transfers, excluding initial waiting before departure. The displayed departure is from the configured origin, not vehicle departure. A 4:42 PM request, 4:48 PM departure and 5:30 PM arrival produces **42 minutes**, not 48 minutes. Explain “42 min from departure” in popover/tooltip.

The disposable spike currently calculates arrival minus request. Do not copy that calculation into the product or claim its existing duration/trend tests verify the new semantics. Slice3 must verify the accepted basis with controlled examples plus representative real transit responses. Both surfaces consume the shared result; comparison uses unrounded departure-to-arrival duration for the current result and five preceding comparable samples. Reset comparison on a basis change; never mix the spike's waiting-inclusive samples with product samples. Retain the existing tolerance max(120 seconds, 5% of the five-prior mean), excluding the current result.

Missing departure is shown as unavailable; an independently valid trip duration may still display, but never substitute request-to-arrival or infer a departure from incomplete data. Suppress past/stale departures as actionable; include the date across day changes. No preparation buffer or new provider is added. Broader transit coverage and exact walking timing remain validation work.

## Storage and freshness boundaries

Persist user-entered saved route configuration, saved order and menu bar selection for setup. Widget route selection is independent and follows native WidgetKit configuration. That is distinct from Apple-derived latest results and the five-prior transient comparison buffer. Keep last-success timestamp separate from failed-attempt time. Do not carry comparisons across destination/mode/meaningful-origin changes. Apply the [brief’s resolved MVP policies](../brief-commutepeek/brief-commutepeek.md#resolved-mvp-policies--12-december-2026): fresh through10min; remove prior success at30min; no result reuse after host relaunch; trend samples in memory only, five prior values at most35min old, gaps>10min reset. Current-origin movement>250m invalidates last success against its captured origin and resets trend against its fixed anchor. Unknown origin permits only labelled non-current prior data before expiry. Configuration/order/selections persist; current coordinates and comparison anchors do not. Atomic temporary snapshots carry session identity/expiry, exclude backups and are purged at next execution when a deadline passed while suspended. Consumers reject expired/old-session data on read. Apple permission remains a separate external dependency; small record count and short TTL do not establish it.

## Immediate next work

The first model-only result/error story already has approved requirements and verification. Mock 15 now supplies the accepted UX decisions above, so another general design session is not a prerequisite. Freshness, trend thresholds, movement, retention and restart behavior are now resolved in the brief. Before later producer/storage integration, carry those rules into verification and surface any unresolved Apple applicability/display/cache dependency; legal assessment remains explicitly deferred. Refine later stories only as needed against this contract, including transit duration verification.

No product code, build, install or runtime trial is authorized by this planning update. Wait for an explicit implementation instruction before starting the first story.

## Approved first story

[Letzten erfolgreichen Wert bei Fehlern nachvollziehbar erhalten](tickets/epic-shared-estimates/tickets/story-last-success-and-error.md) is now story 3.1 under Shared estimates, covering only the result/error contract of CAP-2. Its requirements and verification were approved on 12 December and preserved through the move; its model-only scope remains ready for an explicit implementation instruction but has not started. Freshness/invalidating comparison arrive as inputs; product TTL, moving-origin policy and restart retention are decided in the brief but remain outside this model story's implementation scope. It does not implement the mock 15 UI layouts. The five other scope entries still require refinement. No product code was changed.

## Policy verification before affected integration

- Controlled-clock checks at age600s/just after and age1800s/just before; failure immediately suppresses current trend/departure and does not change successful request time or extend retention.
- Five-prior warmup and bounded memory; age2100s/just after, gap600s/just after, duplicate/backward timestamps, failure/stale resets and duration-basis changes.
- Movement250m/just above against both the last-success origin and fixed trend anchor; repeated small movement; unknown fix cannot claim a current estimate; route edits invalidate but rename/reorder/selection do not.
- Restart keeps configuration/order/selections, resets transient data, publishes a new session and rejects old snapshots. Host-absent widget reads obey expiry; verify requested timeline boundaries without claiming exact macOS render scheduling. Check backup exclusion and cleanup on next execution after suspension.
- Current Apple terms review identifies limited temporary caching and a Program-agreement corresponding-map clause, not blanket permission for this design. Track applicability/clarification as an external dependency under the existing legal deferral; do not silently mark it complete.

These are future verification requirements only. No implementation or test run against product code was started by resolving the policies.
