---
title: Autonomous feasibility verification
date: 2026-12-12
status: complete-with-explicit-limits
---

# Autonomous feasibility checks

User authorized all steps needing no further user interaction. Work extends the disposable spike, not a released product. Free Personal Team, native frameworks, team-prefixed sharing and sandbox preserved. Legal review stays deferred; no OS/network/power/security changes or location prompts.

## Trend — SC-7

Implemented host-memory history bounded to five prior samples per route. Mean excludes current value; comparisons use unrounded request-to-arrival duration. Tolerance max120seconds/5percent, equality stable. Deterministic executable verified both directions and equality, 5percent branch, warmup, current excluded, failures/staleness, route/mode isolation, reset, gap, TTL and bounded sample count. Latest snapshot shares only optional arrow, no history/endpoints. Host restart resets warmup. No 25-minute real-traffic dataset was collected or accuracy inferred from fixtures.

Provisional spike rules: samples at most35min old; gap>10min resets; any fixed endpoint string edit resets. Moving-origin threshold remains undefined and untested. These values are assumptions for a reversible experiment, not final product policy. Exactly35min and10min are retained by the code's strict greater-than rule.

Independent quick review found a pre-reset car arrow could survive endpoint editing during the transit await. Final publish guard now clears all computed arrows if endpoints changed; original result's Maps binding remains intact. Inspected correction, reran deterministic checks and signed build. One medium finding patched, none deferred. The address-change race was inspected, not induced against live MapKit.

## Departure — SC-8

Producer stores departure/arrival from the same ETA response. Shared model suppresses departure on stale/error, and reports unavailable if missing, outside request/arrival bounds or in past. Old snapshots decode optional fields. Widget schedules departure+1second and data-age expiry transitions. See transit-departure-verification.md for Maps walking-access evidence and its limits.

Actual desktop test: stopped the verified old CommutePeekWidget extension before writing the new labelled fixture so the new code was loaded. Five-entry fixture showed ↑ and ↓, future Leave at, relative age and +3more. Companion showed all five: ↑ ↓ →, missing departure and synthetic service error. Medium screenshot confirmed layout fit for the first two; no claim that five fit this widget size.

With host stopped, at observed fixture age1:39 the desktop automatically replaced the elapsed Leave at with Leave at unavailable. Fixture departure was age1:30, transition scheduled age1:31. No exact transition second measured. A separate labelled unavailable fixture propagated to desktop with neither arrow nor Leave at. These are synthetic rendering tests, not a real network outage.

Restored genuine home→K15t results at11:29 Europe/Berlin: car52min, transit107min including initial waiting, Leave at11:43. Host and desktop matched at about6/5sec data age. No arrow after restart/warmup, as required. Quit host; inventory confirms CommutePeekSpike and WidgetKit Simulator stopped. No synthetic data or route-polling test host left active. MenuBarExtra uses this same HostView; new menu-popover rendering was not independently inspected in this run.

## Supplemental public journey

Supplementary public route, 12 December 2026 11:24:25 Europe/Berlin:
Arnulf-Klett-Platz -> Charlottenplatz. Unique native geocodes. Car: 215 s. Transit: expected departure 11:24:44, arrival 11:32:41, travel 477 s, request-to-arrival about495 s. Two ETA calls sequentially, no retries.
Maps inspected around11:26: explicitly same public endpoints. Display9 min with first access walk150m/about3min, 2-stop train ride2min; offered U5/U6/U7/U12/U15. Confirms U-Bahn service for this public pair; near-time API estimate8:15 from request and Maps9min are not an accuracy claim or proof of identical selected departure.


Together with home→K15t's observed bus790, S1 and bus40 transfer, this gives representative small-sample bus/S-Bahn/U-Bahn/transfer evidence. It is not coverage, punctuality, cancellation or accuracy certification. The 11:24:25 API and near11:26 Maps readings were not simultaneous and may select different departures.

## Remaining work requiring user input or a separate product slice

- Real network outage/recovery remains untested. No host network changes made; synthetic failure does not settle it.
- Current-location implementation, allowed/denied/unavailable permission tests and moving-origin comparability are still absent. User permission interaction is needed for an actual allowed-location trial; fixed origins work in current spike.
- Second usual destination is not specified. Five identities/two destination labels are fixtures, not a five-route scheduler or saved-destination editor. Existing product configuration still needs implementation after feasibility decisions.
- Everyday usefulness requires user's evaluation; no numerical reliability/accuracy target agreed.
- Widget sizes/selection, final trend reset thresholds, product UX and legal assessment remain open. No paid membership or alternative provider introduced.

Checks: check.sh passed twice; final signed existing-path build passed. Standalone unsigned self-check's live container-unavailable message is expected; signed actual desktop sharing was observed separately. No version control exists, so immediate before/after source diff was used; no commit created.
