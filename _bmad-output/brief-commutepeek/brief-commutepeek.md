---
title: CommutePeek — Product Brief
template: brief
version: 1.7.0
status: draft
created: 2026-12-11
updated: 2026-12-12
sources:
  - User discovery conversation in this project
  - ../design-direction-commutepeek/current-mock.md
  - ../research-german-public-transport-apis/research-german-public-transport-apis.md
---

# CommutePeek — Product Brief

Product name chosen by the user: **CommutePeek** (formerly Commuter). Initial exact-name web searches on 2026-12-12 found no obvious competing product; trademark, domain and App Store name availability remain unchecked.

## Product name and description

**Name:** CommutePeek

**Tagline:** Your commute, at a glance.

**Description:** Know how long it takes before you head out. See travel times, spot rising or falling estimates, and check when to leave for public transport—all from your desktop or menu bar. One click opens Apple Maps. You decide when to go.

## Executive summary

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

The MVP includes a stock-style directional indicator per destination: ↑ travel-time estimate increasing, ↓ decreasing, → stable; no indicator when comparison data is insufficient or stale. It describes recent observed estimates, not a forecast or a rating against usual traffic. For public transport, a change may reflect a different connection, walking access or transfers rather than a change in delays. Initial waiting before origin departure is excluded from both the displayed duration and its trend comparison.

Use a rolling Theil–Sen slope across the current estimate and five preceding valid, comparable estimates. Compute the median of all 15 pair slopes using actual request timestamps and unrounded durations, then multiply by the observed time span to summarize the change across that window. Let M be the median duration of the six estimates and T = max(120 seconds, 0.05 × M): ↑ for fitted change > T, ↓ for change < −T, otherwise →. Require a span of at least 20 minutes; at five-minute updates the six estimates span about 25 minutes. For transit, use arrival minus origin departure consistently and reset on duration-basis changes. This describes the whole recent window: 40,40,40,40,40,50 remains flat; the next value 45 produces a rising window trend even though the latest value fell. This algorithm supersedes the earlier current-versus-mean comparison under the user's implementation request on 14 December 2026.

Show no indicator until five preceding valid, comparable estimates are available. Reset the comparison after a destination, transport mode or meaningful origin change, and after a long gap. Use the freshness, comparison and movement rules in the resolved MVP policies below. Both surfaces use the same comparison result and timestamp. The median pair slope resists isolated spikes but can lag sudden changes or cancel a reversal within the window.

Keep only the short-lived comparison data necessary for this feature; no month-long baseline or additional provider. Confirm the applicable Apple terms for temporary retention before implementation. Missing or stale data must not produce a “stable” arrow.

The user selects car or public transport separately for each destination. Each destination has its own optional fixed origin. If that origin is empty, the default is the Mac’s current location. Saving a route does not require available location. Denied access offers “Open Location Settings” / “Edit Route”; temporary unavailability offers “Try Again” / “Edit Route”. Initial permission requests use the native system flow when the user chooses current location; the app cannot grant permission itself. Routes with a fixed origin continue working. A previous estimate is retained only while the route remains comparable under the resolved moving-origin policy below.

For public transport destinations, also display “Leave at …” for the selected connection. This is the time to leave the configured origin (or current location), including the walk to the first stop; it is not merely the vehicle’s departure time. Keep that time paired with the same connection as the displayed travel estimate. The user still decides whether to take that connection. A later refresh may select a different connection and must update both values together.

Transit duration is arrival time minus origin-departure time for the same connection and ETA response. It includes walking access and transfers, but excludes initial waiting before departure. For example, a request at 4:42 PM, origin departure at 4:48 PM and arrival at 5:30 PM yields 42 minutes, not 48 minutes. Both surfaces and the transit trend use this meaning; the popover/tooltip explains “42 min from departure”. Do not add a personal preparation or safety buffer. If a valid origin-departure time is unavailable, mark departure unavailable rather than substituting vehicle departure or deriving a time from incomplete data. An independently valid trip duration may still be shown, but request-to-arrival is not an acceptable fallback. Suppress past departures as actionable information and include the date across a day change.

Validate whether native MapKit transit ETA provides a usable origin-departure time for representative Stuttgart connections, including walking access. This feature is requested for the MVP. One sampled bus/S-Bahn/transfer journey provided positive origin-departure evidence including walking access; universal coverage and exact timing are not established. Do not silently add another provider if MapKit cannot support it; return the limitation for a product decision.

Selecting a journey opens Apple Maps directions. Maps may recalculate the journey, so identical routing and times are not promised.

Five minutes is the desired data refresh interval. The menu bar companion targets that interval while running and awake; the desktop widget follows system-controlled refresh scheduling. These are feasibility constraints from the analysis, to validate on the target macOS version. Show the last successful update on both surfaces and distinguish stale results from current results. Use per-route timestamps when successful results differ in age.


When a refresh fails, show the error and retain the last successful duration for that same saved journey, if one exists. Clearly label it as a previous, non-current estimate and show its successful update timestamp; the failed attempt must not replace that timestamp. Without a previous success, show unavailable only. Do not retain a trend arrow or a past/stale origin-departure time as actionable current information. A change to destination, mode or meaningful origin must not silently reuse the previous journey’s estimate. This is a user requirement added on 12 December 2026; the spike currently replaces success with an error and does not implement this behavior.

## Accepted mock 15 decisions — 12 December 2026

The accepted [mock 15 decisions](../design-direction-commutepeek/current-mock.md#confirmed-decisions--december-12-2026) supersede earlier proposals for these interactions:

- A saved origin/destination/mode configuration is a **route**; **destination** means its endpoint. UI and mock annotations use US English; retain real place names and honor system locale/time preferences in implementation.
- Small widget: one route. Medium widget: two independently selected, distinct routes, independent of the menu bar selection. Popover: up to five saved routes. Menu bar: one selected route.
- A separate star button selects the menu bar route without a new routing request or closing the popover; the rest of the row opens its route in Maps. Persist the selection.
- Confirm removal. Deleting the selected menu bar route selects the next remaining route in saved order, wrapping to the first. With none left, show the app icon and an Add Route entry point. A deleted widget route requires replacement in that slot; no silent substitution, and other valid slots continue working.
- Support locally persisted drag reordering with accessible Move Up / Move Down alternatives. Reordering preserves explicit menu bar and widget route selections.
- Error presentation keeps the last comparable success clearly non-current with its successful timestamp, removes trend and actionable departure, and leaves other routes unaffected. The collapsed menu bar uses a warning plus “Last: …” or “Unavailable”; details and retry are in the popover. Disable retry during an in-flight request. Do not infer “No connection” from a generic MapKit error.
- Long names may truncate while duration and departure remain visible; provide full names to assistive technology and tooltips. Native sizing, keyboard/VoiceOver behavior, Dark Mode and actual system tint still require implementation validation; static mocks are not runtime evidence.

## What makes it different

The intended advantage is focus: several saved journeys, their transport modes and current estimates without provider-key setup in a minimal Mac interface. Apple Maps remains the next step for journey details. This is a convenience and presentation proposition; no unique market position or advantage over an existing commute-widget competitor has been established.

## Who it serves

Initially, the user on their own Mac in greater Stuttgart, watching journeys by car and public transport. The desired experience is a quick glance that supports deciding whether to leave now or wait, usually across two destinations. Potential later users are Mac users elsewhere in Germany with the same need. Their demand and willingness to pay have not been researched.

## Success criteria

Validation checks for the first working version; numerical policy boundaries are fixed below. Actual route coverage and usefulness still require observed evaluation:

- **SC-1 — Useful glance:** The user can identify each saved destination, its mode, current duration, recent trend and data availability from the desktop widget or menu bar popover.
- **SC-2 — Simple setup:** Car and public transport estimates can be used without creating TomTom/MobiData accounts, entering provider keys or operating a routing backend.
- **SC-6 — Everyday usefulness:** After trying the two usual routes in daily use, the user judges whether Apple-only estimates are sufficient before adding another provider or a rating. Record failures and unsupported connections; do not infer acceptance from the spike.
- **SC-3 — Honest freshness:** Unavailable or stale estimates remain distinguishable from current results. Do not promise verified transit punctuality, cancellations or live prediction completeness from an ETA alone.
- **SC-9 — Failure with last success:** A failed refresh displays its error alongside the last successful duration for the same journey and its successful timestamp, clearly marked non-current. Without a prior success show unavailable only; do not present a trend or expired departure as current.
- **SC-4 — Working handoff:** Selecting an entry opens Apple Maps directions with the intended endpoints and mode.
- **SC-7 — Recent trend:** Fit the Theil–Sen slope to current plus five preceding comparable estimates and classify its change across the observed span using max(two minutes, 5% median duration). Equality is stable. With insufficient samples, less than 20 minutes of observations, stale data or a reset comparison, show no indicator. The indicator describes the recent window, not future conditions or only the latest change.
- **SC-8 — Transit departure:** A transit entry displays when to leave its origin to reach the displayed connection, including the walk to the first stop. The departure and travel estimate refer to the same connection. Duration is arrival minus origin departure, including walking access/transfers and excluding initial waiting; absent departure data is not replaced with the vehicle departure time.
- **SC-5 — Validated journeys:** Representative Stuttgart car, bus, U-Bahn, S-Bahn and transfer journeys demonstrate usable Apple ETA estimates; record unsupported journeys rather than claim coverage.

No numerical accuracy, usability-time or reliability target has been agreed. These checks guide validation rather than constitute implementation acceptance criteria.

## Scope

| First version | Boundary |
|---|---|
| Saved routes | Typically two, maximum five saved routes; each has a destination, its own selected mode and visible transport icon. Small widget shows one route; medium shows two independently selected routes; popover shows up to five. Saved routes support edit, confirmed removal and persistent accessible reordering. |
| Origins | Each destination has its own optional fixed origin; otherwise use current Mac location. If unavailable, prompt to set an origin or enable location access; fixed-origin destinations remain usable. |
| macOS support | Initially target the user’s installed macOS 27.2.1 (build 26B131). |
| Driving estimates | Native Apple MapKit estimates. No normal/elevated/red traffic rating in the initial evaluation. |
| Public transport estimates | Native Apple MapKit transit ETA plus “Leave at …” for the same connection. Duration = arrival minus origin departure, including walking access/transfers and excluding initial waiting. Broader coverage remains to be validated. No independent delay or cancellation rating. |
| Recent trend | Theil–Sen fitted change across six estimates over at least 20 minutes. Tolerance: max(2 minutes, 5% median duration). Whole-window direction; no arrow when evidence is insufficient. |
| Desktop | Small: one route; medium: two distinct independently selected routes. Removed selections request replacement per slot; other valid slots remain usable. |
| Menu bar | One selected route with duration/mode/trend when valid; warning and previous value or unavailable on failure. Star selection in the up-to-five-route popover; deletion fallback follows saved order. |
| Updates | Five-minute target for the running companion; widget updates controlled by macOS, with freshness communicated. |
| Journey details | Open Apple Maps with the chosen journey endpoints and mode. |
| Geography and cost | Greater Stuttgart first; free service access and simple operation. A paid Apple Developer Program membership is explicitly excluded by the user. Wider Germany is a later expansion goal. |

Later: cycling and walking, expansion to other German regions and possible public distribution. Long-term travel-time collection and a time-dependent normal-traffic rating are excluded from the MVP. Only short-lived comparison data for the recent-trend indicator is in scope; do not collect a historical baseline in the background. Embedded navigation, accounts, cloud sync and notifications are outside this MVP; reconsider only through an explicit scope change.

Provider direction: native Apple MapKit for both modes. The app calls Apple services directly; no custom routing backend or third-party provider-key onboarding is planned. Validate actual estimates, throttling and shared widget/menu bar behavior before committing to implementation. Apple-only does not imply offline routing or guaranteed five-minute desktop refresh.

The [earlier transit research](../research-german-public-transport-apis/research-german-public-transport-apis.md) remains background for reconsideration only; its TRIAS recommendation no longer defines v1. The previous TomTom/TRIAS feasibility plan needs revision before execution. Provider-specific credential blockers from that test are no longer prerequisites for the Apple-only evaluation.

## Vision

If the Stuttgart version proves useful, extend the same minimal experience to other German regions and additional travel modes. For a later time-dependent rating, prefer investigating an own tracking-based baseline to avoid another provider dependency. This is a future direction, not an MVP commitment. Before collecting or retaining Apple-derived estimates, verify the applicable storage and derived-data permissions; long-term retention has not been established as permitted. A useful baseline would also need comparable origins, destinations, modes, weekdays and times, with enough independent observations. Add another provider only if a concrete shortcoming justifies the dependency. Preserve clarity about data availability and age as coverage expands. Public distribution is a possibility, not a launch commitment or monetization decision.

## Backlog

- **BL-1 — iOS-Portierung:** Das CommutePeek-Widget auf iOS portieren. Spätere Erweiterung, ausdrücklich außerhalb des macOS-MVP. Formfaktor, Funktionsumfang und technische Machbarkeit werden erst bei Aufnahme der Arbeit geklärt. Vom Nutzer am 2026-12-12 aufgenommen.

- **BL-2 — Translations:** Localize CommutePeek’s user-facing interface into additional languages. Later backlog, outside the current macOS MVP; US English remains the current UI language. Target languages, translation workflow and verification scope will be decided when this work is taken up. Added at the user’s request on 2026-12-12.

## Resolved MVP policies — 12 December 2026

John selected these bounded product defaults under the user's instruction to resolve the open questions. These are engineering/product decisions, not measured reliability guarantees or Apple-approved retention periods. Revisit only when verification shows a concrete problem.

| Policy | Decision and boundary |
|---|---|
| Freshness | Age is measured from the successful request start, never completion or the latest failed attempt. Current through exactly 10 minutes; stale after 10 minutes. A failed latest attempt makes the retained value non-current immediately. Negative age/invalid timestamps are not fresh. Transit departure is actionable only while the result is current and the departure has not passed. |
| Previous-success lifetime | Keep one last comparable success per route for less than 30 minutes from its request start. At age 30 minutes remove its duration, departure and trend from the displayable/shared result; show unavailable if no replacement exists. Repeated failures do not extend the deadline. Replacement, route deletion or invalidation removes it earlier. |
| Trend window | Fit current plus exactly five preceding valid comparable samples using Theil–Sen; require at least 20 minutes of observed span. Store at most five prior samples per route in host memory only; samples at most 35 minutes old qualify. A consecutive request-start gap greater than 10 minutes, non-increasing timestamp, failed/invalid sample or stale state resets warmup. Exactly 10-minute gaps and 35-minute ages are allowed. Use fitted change across the actual span with max(120 seconds, 5% of the six-value median) tolerance; equality is stable. |
| Meaningful origin change | Destination/mode/fixed-origin edits, switching fixed/current origin, or duration-basis changes invalidate the previous success and trend. Cosmetic name/order/selection edits do not. For current origin, compare a new valid fix with the last success's captured origin for value retention; movement greater than 250m invalidates that success. Compare with a fixed warmup anchor for trend; movement greater than 250m resets warmup, so small steps cannot accumulate unnoticed. Exactly 250m remains comparable. Coordinates/anchors remain in host memory. |
| Unknown current origin | Denied, unavailable or insufficiently reliable location cannot establish comparability. Retain the prior success only as explicitly non-current, with its captured-origin context, until the 30-minute deadline; hide trend/departure and offer the appropriate recovery action. Do not silently relabel it as an estimate from the present location. On the next valid fix apply the 250m rule before reuse. No continuous location tracking is added. |
| Restart | Persist saved configuration, order and explicit selections. Start a new producer session on host relaunch; discard previous results, attempt state, location anchors and comparison history and request fresh results. Widgets must reject snapshots from prior sessions once the new session is published. With the host absent, existing widget data ages under the same 10/30-minute rules; host death cannot be detected instantly. |
| Temporary sharing | Share only the minimal per-route last success/latest attempt and derived presentation fields through one atomically replaced local snapshot, with session/version identity and explicit expiry. No raw comparison buffer, captured current coordinates, route geometry, history, cloud sync, analytics or result backups. Exclude the temporary result store from backup. Purge on replacement/invalidation, expiry, route deletion, normal quit and relaunch. While all processes are suspended/dead, physical deletion cannot be guaranteed at the deadline: delete at next execution and reject expired data on every read. Widget transitions are requested, not guaranteed punctual renders. |

## External dependencies and validation

- **Apple terms:** Product storage policy is defined above, but permission is not established by its short TTL. The [Xcode/SDK agreement §2.11](https://images.apple.com/legal/sla/docs/xcode.pdf) and [Program agreement Attachment 6 §§2.4–2.5](https://developer.apple.com/support/terms/apple-developer-program-license-agreement/) were checked on 12 December 2026. They limit Map Data caching to specified temporary uses without a numeric safe harbor; the Program agreement also requires a corresponding Apple map when surfacing Map Data. Which accepted agreement governs this setup and whether text-only ETA display/shared trend data are permitted remain unverified. Keep the user's legal deferral explicit; do not claim clearance, change providers/layout or contact Apple automatically. Resolve applicability/obtain clarification before relying on these permissions for a supported release; if unresolved when affected integration is considered, surface the dependency rather than treating this document as permission.
- **Coverage/usefulness:** Keep Apple-only personal macOS scope. Validate the two actual usual routes, including relevant transit access/transfers, plus the five-route scheduler and regression scenarios. Record unsupported cases and seek a product decision if a core route fails; do not invent a successful result or add a provider. Daily-use acceptance belongs to the user after a working build. These are evidence tasks, not unresolved design choices.
- **Implementation status:** This policy resolution updates documents only. No product implementation, install, runtime permission change or external message is authorized or started.

## Feasibility close — 12 December 2026

The core spike objectives are complete with bounded evidence: native car/transit estimates, free Personal Team sharing, actual desktop updates, expiry, sleep/wake recovery, location allowed/denied/re-enabled, and real network outage with automatic recovery. Trend boundaries and five-entry capacity were tested synthetically; one actual desktop transit departure was compared with Maps walking access. See [MVP transition plan](../initiative-commutepeek-mvp/mvp-implementation-plan.md) for evidence and residual checks. This is not a production-readiness or reliability certification. The legal/display/cache question remains deferred by explicit user direction, not a confirmed exception.

Next: prepare the ordered MVP slices against accepted mock 15 and apply the resolved policies and track the external dependencies before dependent work. The result/error model story has approved requirements and verification, but implementation is not authorized by this document update. No implementation is started; the policies above settle product defaults but do not validate native behavior or establish legal permission.
