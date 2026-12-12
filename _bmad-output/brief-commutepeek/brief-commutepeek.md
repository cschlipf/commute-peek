---
title: CommutePeek — Product Brief
template: brief
version: 1.5.0
status: draft
created: 2026-12-11
updated: 2026-12-12
sources:
  - User discovery conversation in this project
  - ../research-german-public-transport-apis/research-german-public-transport-apis.md
---

# CommutePeek — Product Brief

Product name chosen by the user: **CommutePeek** (formerly CommutePeek). Initial exact-name web searches on 2026-12-12 found no obvious competing product; trademark, domain and App Store name availability remain unchecked.

## Product name and description

**Name:** CommutePeek

**Tagline:** Your commute, at a glance.

**Description:** Know how long it takes before you head out. See travel times, spot rising or falling estimates, and check when to leave for public transport—all from your desktop or menu bar. One click opens Apple Maps. You decide when to go.

## Executive summary
<!-- open -->

CommutePeek is a sleek, modern, minimal macOS utility that keeps current travel times to multiple saved destinations visible on the desktop and in the menu bar. The primary decision is “Should I leave now or wait?” Users typically watch two destinations, with a maximum of five saved destinations. Each destination has a car or public transport icon and an estimate for travelling there now. Each destination has its own optional fixed origin; when left empty, CommutePeek uses the Mac's current location.

The first version prioritizes current travel times, a simple recent-trend indicator and minimal setup. The user decides when to leave. The originally requested three-level traffic/delay rating is deferred while we evaluate whether Apple-only estimates are sufficient. Clicking a destination opens Apple Maps directions with the corresponding origin, destination and transport mode.

The first version starts in greater Stuttgart, for the user's own use, with possible distribution later and a path to other German regions. Native Apple MapKit is the selected starting point for both driving and public transport estimates. Keep it simple, with as few dependencies as possible: no TomTom or MobiData integration, user-supplied provider keys, or own routing backend in this first evaluation. Long-term historical tracking and a time-dependent normal-traffic rating are outside the MVP. A short-term comparison of recent estimates is included for the trend indicator. For a later version, the user prefers investigating an own learned baseline rather than adding a data provider. Remaining product decisions appear below.

## Problem

The user wants to decide whether to leave now or wait while using their Mac. They need to see how long travelling to their destinations would take now. Whether current estimates alone provide enough context is the question for the first evaluation. A future “unusually slow” rating must compare with typical conditions for that time rather than ideal road conditions; that rating is not promised in this version.

[ASSUMPTION: Repeatedly opening a route planner for individual destinations is the main inconvenience this product should remove.]

## Solution

The initial target is the version installed on the user’s Mac: macOS 27.2.1 (build 26B131), verified locally with `sw_vers` during brief refinement. Support for older versions is not yet a requirement.

A standard desktop widget and a menu bar item provide two views of the same saved destinations. Each entry presents a destination label, transport icon, current duration, recent trend and data availability. The interface should feel at home on macOS and remain useful at a glance, prioritizing the typical two-destination case while accommodating up to five.

CommutePeek provides Apple’s current travel-time estimates. It does not label these as normal or unusually delayed without a supported comparison baseline. The decision when to leave belongs to the user. The first version does not recommend waiting for better traffic or compare future traffic scenarios. For public transport, it does show the departure time required by the displayed connection; this is schedule information, not a recommendation to optimize traffic.

The MVP includes a stock-style directional indicator per destination: ↑ travel-time estimate increasing, ↓ decreasing, → stable; no indicator when comparison data is insufficient or stale. It describes recent observed estimates, not a forecast or a rating against usual traffic. For public transport, a change may reflect departure schedules, waiting or a different connection rather than a change in delays.

Compare the current successful estimate with the arithmetic mean of the five preceding valid, comparable estimates; exclude the current estimate from that mean. Let B be that mean and Δ the current estimate minus B. Use a tolerance T = max(120 seconds, 0.05 × B): ↑ when Δ > T, ↓ when Δ < −T, otherwise →. Calculate from unrounded durations, not displayed minutes. At regular five-minute updates, the five preceding observations span approximately the last 25 minutes relative to the current observation; use actual timestamps when intervals vary.

Show no indicator until five preceding valid, comparable estimates are available. Reset the comparison after a destination, transport mode or meaningful origin change, and after a long gap. The maximum comparison age, definition of a long gap and origin-distance threshold remain for feasibility/design. Both surfaces use the same comparison result and timestamp. The average reduces isolated fluctuations but responds more slowly to a reversal.

Keep only the short-lived comparison data necessary for this feature; no month-long baseline or additional provider. Confirm the applicable Apple terms for temporary retention before implementation. Missing or stale data must not produce a “stable” arrow.

The user selects car or public transport separately for each destination. Each destination has its own optional fixed origin. If that origin is empty, the default is the Mac’s current location. If current location is unavailable or access is denied, affected destinations show “Set an origin or enable location access.” Destinations with a fixed origin continue working.

For public transport destinations, also display “Leave at …” for the selected connection. This is the time to leave the configured origin (or current location), including the walk to the first stop; it is not merely the vehicle’s departure time. Keep that time paired with the same connection as the displayed travel estimate. The user still decides whether to take that connection. A later refresh may select a different connection and must update both values together.

[PROPOSAL: Do not add a personal preparation or safety buffer in the MVP. If a valid origin-departure time is unavailable, show it as unavailable rather than substitute the station departure time or infer it from incomplete data.]

Validate whether native MapKit transit ETA provides a usable origin-departure time for representative Stuttgart connections, including walking access. This feature is requested for the MVP. One sampled bus/S-Bahn/transfer journey provided positive origin-departure evidence including walking access; universal coverage and exact timing are not established. Do not silently add another provider if MapKit cannot support it; return the limitation for a product decision.

Selecting a journey opens Apple Maps directions. Maps may recalculate the journey, so identical routing and times are not promised.

Five minutes is the desired data refresh interval. The menu bar companion targets that interval while running and awake; the desktop widget follows system-controlled refresh scheduling. These are feasibility constraints from the analysis, to validate on the target macOS version. [PROPOSAL: Show the last successful update on both surfaces and distinguish stale results from current results.]


When a refresh fails, show the error and retain the last successful duration for that same saved journey, if one exists. Clearly label it as a previous, non-current estimate and show its successful update timestamp; the failed attempt must not replace that timestamp. Without a previous success, show unavailable only. Do not retain a trend arrow or a past/stale origin-departure time as actionable current information. A change to destination, mode or meaningful origin must not silently reuse the previous journey’s estimate. This is a user requirement added on 12 December 2026; the spike currently replaces success with an error and does not implement this behavior.

## What makes it different

The intended advantage is focus: several saved journeys, their transport modes and current estimates without provider-key setup in a minimal Mac interface. Apple Maps remains the next step for journey details. This is a convenience and presentation proposition; no unique market position or advantage over an existing commute-widget competitor has been established.

## Who it serves

Initially, the user on their own Mac in greater Stuttgart, watching journeys by car and public transport. The desired experience is a quick glance that supports deciding whether to leave now or wait, usually across two destinations. Potential later users are Mac users elsewhere in Germany with the same need. Their demand and willingness to pay have not been researched.

## Success criteria
<!-- open -->

Proposed checks for the first working version, pending user confirmation:

- **SC-1 — Useful glance:** The user can identify each saved destination, its mode, current duration, recent trend and data availability from the desktop widget or menu bar popover.
- **SC-2 — Simple setup:** Car and public transport estimates can be used without creating TomTom/MobiData accounts, entering provider keys or operating a routing backend.
- **SC-6 — Everyday usefulness:** [PROPOSAL: After trying the two usual destinations in daily use, the user judges whether Apple-only estimates are sufficient before adding another provider or a rating.]
- **SC-3 — Honest freshness:** Unavailable or stale estimates remain distinguishable from current results. Do not promise verified transit punctuality, cancellations or live prediction completeness from an ETA alone.
- **SC-9 — Failure with last success:** A failed refresh displays its error alongside the last successful duration for the same journey and its successful timestamp, clearly marked non-current. Without a prior success show unavailable only; do not present a trend or expired departure as current.
- **SC-4 — Working handoff:** Selecting an entry opens Apple Maps directions with the intended endpoints and mode.
- **SC-7 — Recent trend:** Compare the current estimate with the mean of five preceding valid, comparable estimates, excluding the current value. Show ↑ or ↓ only beyond the larger of two minutes and 5% of that mean; show → within or exactly at that tolerance. With fewer than five preceding values, stale data or a reset comparison, show no indicator. The indicator makes no prediction about future conditions.
- **SC-8 — Transit departure:** A transit entry displays when to leave its origin to reach the displayed connection, including the walk to the first stop. The departure and travel estimate refer to the same connection; absent departure data is not replaced with the vehicle departure time.
- **SC-5 — Validated journeys:** Representative Stuttgart car, bus, U-Bahn, S-Bahn and transfer journeys demonstrate usable Apple ETA estimates; record unsupported journeys rather than claim coverage.

No numerical accuracy, usability-time or reliability target has been agreed. These checks guide validation rather than constitute implementation acceptance criteria.

## Scope
<!-- open -->

| First version | Boundary |
|---|---|
| Saved destinations | Typically two, maximum five saved destinations; each has its own selected mode and visible transport icon. Capacity per widget size remains open. |
| Origins | Each destination has its own optional fixed origin; otherwise use current Mac location. If unavailable, prompt to set an origin or enable location access; fixed-origin destinations remain usable. |
| macOS support | Initially target the user’s installed macOS 27.2.1 (build 26B131). |
| Driving estimates | Native Apple MapKit estimates. No normal/elevated/red traffic rating in the initial evaluation. |
| Public transport estimates | Native Apple MapKit transit ETA plus “Leave at …” for the same connection, including walking access from the origin. Apple-only departure-time feasibility must be validated. No independent delay or cancellation rating. |
| Recent trend | Current ETA versus the mean of five preceding valid, comparable ETAs. Tolerance: max(2 minutes, 5% of the mean). ↑ above, ↓ below, → within tolerance. No indicator until five prior values exist or when comparison is unavailable. |
| Desktop | Standard macOS widget; supported sizes and destination selection remain open. |
| Menu bar | Menu bar access to the journeys; exact collapsed display remains open. |
| Updates | Five-minute target for the running companion; widget updates controlled by macOS, with freshness communicated. |
| Journey details | Open Apple Maps with the chosen journey endpoints and mode. |
| Geography and cost | Greater Stuttgart first; free service access and simple operation. A paid Apple Developer Program membership is explicitly excluded by the user. Wider Germany is a later expansion goal. |

Later: cycling and walking, expansion to other German regions and possible public distribution. Long-term travel-time collection and a time-dependent normal-traffic rating are excluded from the MVP. Only short-lived comparison data for the recent-trend indicator is in scope; do not collect a historical baseline in the background. [PROPOSAL: Keep embedded navigation, accounts, cloud sync and notifications outside the first version unless a concrete need emerges.]

Provider direction: native Apple MapKit for both modes. The app calls Apple services directly; no custom routing backend or third-party provider-key onboarding is planned. Validate actual estimates, throttling and shared widget/menu bar behavior before committing to implementation. Apple-only does not imply offline routing or guaranteed five-minute desktop refresh.

The [earlier transit research](../research-german-public-transport-apis/research-german-public-transport-apis.md) remains background for reconsideration only; its TRIAS recommendation no longer defines v1. The previous TomTom/TRIAS feasibility plan needs revision before execution. Provider-specific credential blockers from that test are no longer prerequisites for the Apple-only evaluation.

## Vision

If the Stuttgart version proves useful, extend the same minimal experience to other German regions and additional travel modes. For a later time-dependent rating, prefer investigating an own tracking-based baseline to avoid another provider dependency. This is a future direction, not an MVP commitment. Before collecting or retaining Apple-derived estimates, verify the applicable storage and derived-data permissions; long-term retention has not been established as permitted. A useful baseline would also need comparable origins, destinations, modes, weekdays and times, with enough independent observations. Add another provider only if a concrete shortcoming justifies the dependency. Preserve clarity about data availability and age as coverage expands. Public distribution is a possibility, not a launch commitment or monetization decision.

## Backlog

- **BL-1 — iOS-Portierung:** Das CommutePeek-Widget auf iOS portieren. Spätere Erweiterung, ausdrücklich außerhalb des macOS-MVP. Formfaktor, Funktionsumfang und technische Machbarkeit werden erst bei Aufnahme der Arbeit geklärt. Vom Nutzer am 2026-12-12 aufgenommen.

## Open questions
<!-- open -->

| Question | Who resolves it / when |
|---|---|
| What maximum comparison age and gap length apply, and when must an origin change reset the trend? | Design/technical validation before implementing the indicator. |
| Which widget sizes and menu bar display should v1 support? | User and design/technical specialists before implementation. |
| Are Apple car/transit estimates, throttling and supported journeys sufficient for the two usual destinations? Does transit ETA expose a useful time to leave the origin, including walking access, for the same connection? | Technical feasibility check followed by user evaluation. |

## Feasibility close — 12 December 2026

The core spike objectives are complete with bounded evidence: native car/transit estimates, free Personal Team sharing, actual desktop updates, expiry, sleep/wake recovery, location allowed/denied/re-enabled, and real network outage with automatic recovery. Trend boundaries and five-entry capacity were tested synthetically; one actual desktop transit departure was compared with Maps walking access. See [MVP transition plan](../initiative-commutepeek-mvp/mvp-implementation-plan.md) for evidence and residual checks. This is not a production-readiness or reliability certification. The legal/display/cache question remains deferred by explicit user direction, not a confirmed exception.

Next: implement the macOS MVP in ordered slices, resolving the recorded UX and policy questions before their dependent work. This brief remains an exploratory source, not a blanket approval of all design proposals.
