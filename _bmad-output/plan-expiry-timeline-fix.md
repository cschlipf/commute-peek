---
title: Preplan widget expiry transitions
type: bugfix
ticket: ''
created: '2026-12-12'
status: built
baseline_revision: NO_VCS
route: oneshot
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
followup_review_recommended: false
context:
  - _bmad-output/prototype-plan-commutepeek-feasibility/expiry-transition-verification.md
warnings: []
deferred: []
---

<intent-contract>

## Intent

**Problem:** A real desktop trial kept showing a normal estimate after ten minutes, until a later timeline reload. Relative age advanced but stale status used one fixed timeline entry date.

**Approach:** Preserve the ten-minute threshold and current five-minute data-refresh request. Supply future timeline entries at each still-valid estimate's expiry, plus the current entry. Deduplicate and sort future dates; ignore unavailable/missing-arrival/already-expired entries. Respect the existing strictly-greater-than threshold by scheduling a transition one second after it. Use one shared age constant to prevent display/planner drift. No new route queries, accounts, membership, history, settings or provider changes. Build with the existing Personal Team and same Xcode DerivedData path as the desktop extension. Repeat the two-minute aging fixture with host stopped, observe the actual desktop transition, restore genuine estimates and stop the host. Record observed timing without a second-precise WidgetKit guarantee.

</intent-contract>

## Implementation Notes

Added a shared maximumAge constant, a pure planner for sorted unique future expiry dates, and WidgetKit entries reusing the same snapshot at those dates. Already expired, failed and missing-arrival records are excluded. Boundary tests at 600/601 seconds, fractional already-expired input, staggered expiry and duplicates pass. Signed desktop-path build succeeds. The timed repeat fixture started at 00:14:31 Europe/Berlin; expiry boundary 00:16:31, planned state entry one second afterward. Fresh desktop fixture confirmed at age 8:07. That first repeat was excluded because the pre-build extension was still resident. After restarting only the verified test extension, the corrected actual desktop was fresh at age 9:51 and stale at 10:06. Genuine route values were restored and directly matched in the widget; the host and simulator are stopped.

Oneshot: under 100 changed source/test lines across Shared.swift, Widget.swift and SelfCheck.swift. Immediate pre-edit baseline saved at /tmp/commuter-expiry-fix-baseline.json because no Git repository exists. The existing diagnostic --fixture-aging leaves two minutes until expiry and makes no service calls.

## Plan Change Log

## Review Triage Log

### 2026-12-12 — Review pass
- verdicts: 1 finding — high 0, medium 0, low 0, false 1, maybe-false 0
- findings:
  - `[false]` `[reject]` Runtime evidence incomplete in staged plan — reviewer read the in-progress record while recovery was running. Direct desktop observations now establish fresh at 9:51, stale at 10:06 and genuine recovery; final inventory confirms host/simulator stopped. Report updated. No code defect identified.


## Verification

- Run spikes/commutepeek-feasibility/native/check.sh. Include boundary tests at age 600/601, staggered expiries, duplicate expiry dates, nil snapshot, expired and unavailable/missing-arrival records. Expect existing store/link checks and new timeline-state checks to pass.
- Build/sign using Xcode 27.2 and the existing desktop extension's Xcode DerivedData path. Expect BUILD SUCCEEDED with both targets.
- Set --fixture-aging with the signed host from that same path. Confirm fresh actual desktop output and no producer/simulator running; read near and after expiry without manual reload. Then refresh the real fixed route through the host and verify actual desktop recovery. Quit host and record residual system-timing limits.

## Auto Run Result

Status: built

- Implemented shared age constant and future expiry dates in Shared.swift, timeline entries in Widget.swift, and boundary/staggered/deduplication checks in SelfCheck.swift. README and expiry-transition report updated.
- Review: quick; one finding rejected with the completed live evidence, zero patches and zero deferred items. Patched counts: high 0, medium 0, low 0. Follow-up review recommended: false.
- Verification: native/check.sh passed; signed Xcode desktop-path build reported BUILD SUCCEEDED. Corrected extension process start verified. Actual desktop fresh at 9:51, stale at 10:06 without manual reload. Genuine values restored (42 min car / 183 min transit at this request), desktop confirmed; host and simulator stopped.
- Residual risks: one sampled desktop trial, macOS scheduling remains variable. Current location, real offline failure and sleep/wake remain untested. Legal assessment remains explicitly deferred; no paid membership used. NO_VCS: no commit possible.
