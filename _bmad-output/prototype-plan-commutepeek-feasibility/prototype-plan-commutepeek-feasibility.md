---
title: CommutePeek — smallest feasibility test
template: prototype-plan
version: 1.3.0
status: draft
created: 2026-12-11
updated: 2026-12-11
sources:
  - ../brief-commutepeek/brief-commutepeek.md
  - ../research-german-public-transport-apis/research-german-public-transport-apis.md
  - ../research-german-public-transport-apis/brief.md
  - ../research-german-public-transport-apis/claims.md
  - ../research-german-public-transport-apis/digests/provider-screen.md
  - https://docs.tomtom.com/routing-api/documentation/tomtom-maps/v1/calculate-route
  - https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date
  - https://www.k15t.com/legal/legal-notice
  - User-selected route and supplied home address in this conversation
---

# CommutePeek — smallest feasibility test

> **Replacement plan:** Use the [Apple-only feasibility plan](apple-only-feasibility-plan.md) for all new execution. The provider-specific steps below are historical and must not be executed for the current MVP.

> **Scope changed:** The user subsequently chose native Apple MapKit for the initial evaluation, prioritizing simplicity and minimal dependencies. The [current brief](../brief-commutepeek/brief-commutepeek.md) supersedes this document’s TomTom/TRIAS approach. Preserve the findings as history; revise the test plan before further execution. Missing TomTom/MobiData keys do not block the new Apple-only evaluation.

## Ask and goal

Determine whether available journey data can support an honest “travel now, compared with normal” display in Stuttgart before implementing CommutePeek.

Run the data test first. Only if it passes, build a disposable native shell to test macOS constraints. A full app, architecture specification, or vendor comparison would add work before resolving the main risk.

[ASSUMPTION: Stop the current provider approach if it cannot distinguish typical driving conditions or live transit information from missing data. This does not automatically mean abandoning CommutePeek.]

## Timebox

[ASSUMPTION: Allow one engineering day after access and tools are available: approximately four hours for data evidence and four for the conditional native test.]

Registration waiting time is separate. Stop at the time limit and report pass, fail, or inconclusive per gate. Do not expand into a fallback integration or wait indefinitely for a real disruption.

## Where to build

Keep this plan and the eventual findings here. If execution is authorized, place disposable code under `spikes/commutepeek-feasibility/` in this repository. Inspect the working tree before creating a branch; this plan creates neither code nor a branch.

Keep credentials outside tracked files. Redact home/current-location coordinates from saved response evidence; retain only the origin label and necessary route semantics.

Selected primary route: home, Pirolweg 4, Gäufelden → K15t office, Ostendstraße 110, 70188 Stuttgart. The user supplied the home address as an explicit origin; it is not a verified observation of the Mac's current location. The destination address was checked against [K15t's legal notice](https://www.k15t.com/legal/legal-notice). Geocode and verify both endpoints before querying. Use this fixed pair for driving and transit where available. Current-location behavior remains a separate Stage B check.

## Platform and technology

Stage A: a command-line HTTP probe and small response reader; no native UI required. Use TomTom routing and the assigned MobiData BW TRIAS endpoint.

Stage B, conditional: a minimal SwiftUI menu bar companion and WidgetKit extension on the target Mac. Verify installed macOS, Xcode/SDK, signing, and shared-storage capabilities before creating the test target. The OS version in the brief is a prior observation, not reverified here.

Do not select a starter, deployment model, backend, or production storage schema during this test.

## Existing ground truth

The [brief](../brief-commutepeek/brief-commutepeek.md) targets two usual destinations, five maximum, per-destination mode and optional fixed origin. It allows system-controlled widget refresh and does not promise identical Apple Maps routes.

The [research](../research-german-public-transport-apis/research-german-public-transport-apis.md) recommends TRIAS provisionally. It records no credentials, authenticated queries, or confirmed polling entitlement. Its four load-bearing claims remain unverified under its stated evidence standard.

TomTom's [routing reference](https://docs.tomtom.com/routing-api/documentation/tomtom-maps/v1/calculate-route) documents traffic-aware routing and historic travel-time output with `computeTravelTimeFor=all`. This suggests a testable baseline; it does not prove that the baseline matches the user's notion of a normal commute.

Apple documents [system-managed widget refresh budgets](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date). A short successful run cannot establish guaranteed five-minute desktop updates.

## Options to compare

Test only the current provider direction. Compare values and missing-data states, not multiple vendors. If a provider fails, record the missing capability before commissioning another comparison. Nationwide journeys and distribution architecture are deferred beyond the Stuttgart pilot.

## Validation

All thresholds below are proposed spike checks, not approved product acceptance criteria.

### Stage A — prove the data before any UI

1. Establish access and permitted use. Read current provider terms and account allowances. Confirm direct private-desktop credentials, attribution, and the proposed polling volume. Record unresolved interpretations; do not treat silence as permission. Do not contact providers or register accounts as part of this planning request.
2. Query the selected home → K15t journey for car and transit. Supplement with public Stuttgart pairs only as needed to cover bus, U-Bahn, S-Bahn, and a transfer. Record actual returned modes and legs; do not assume one route covers all four transit cases.
3. Capture one driving response and one live-enabled response per transit example. Make additional timetable-only calls only where needed to understand the response. Prefer scheduled and predicted values from the same journey; independently routed timetable results may be different journeys.
4. Record request time, departure time/time zone, endpoints, route/leg identity, duration, baseline source, planned/predicted arrival availability, disruptions, and observation age where supplied. Preserve unknown freshness as unknown.
5. Replay explicit missing-prediction, partial-live, timeout, and old-result cases. Use a recorded or provider-documented disruption if available. Synthetic fixtures test our interpretation only; they cannot establish real cancellation or replanning behavior.

| Gate | Proposed pass evidence | Fail / inconclusive response |
|---|---|---|
| Access and budget | Authenticated success for both providers; current terms/account evidence supports the private pilot and planned volume. | Stop affected integration if access is absent, restricted, or unclear. |
| Driving baseline | Same-route current and historic values have documented meaning for the requested departure weekday/time. The comparison does not use free-flow time as “normal.” | Revisit TomTom capability or rating scope; do not collect a month of history as a workaround. |
| Driving interpretation | Fixtures with 60-minute current/60-minute typical and 90/60 produce equal-to-typical and clearly slower evidence. Show raw difference/ratio without inventing three-color thresholds. | Resolve the baseline before implementing traffic colors. |
| Transit estimates | All four examples yield interpretable door-to-door journeys with walking, waiting, and transfer structure retained. | Record the uncovered mode or unusable pair; do not claim coverage from a different service. |
| Transit confidence | Predicted arrival can be compared with the scheduled arrival for the same service/journey where supplied. Missing or partial predictions remain explicit. | Timetable-only output proves routing, but leaves live status inconclusive. Never report normal from absent predictions. |
| Disruption semantics | Evidence establishes how delay/cancellation affects journey arrival or invalidates a connection. Ordinary waiting is not counted as delay. | Keep cancellation/missed-connection claims unvalidated if only synthetic cases exist. Do not sum leg delays blindly. |

For polling allowance, calculate calls before running: five destinations × 12 refreshes/hour × eight hours = 480 journey refreshes/day. At two calls per refresh, that becomes 960 requests, before lookup, retry, or manual requests. Use the actual car/transit split against each provider's allowance. Both surfaces share results.

### Stage B — conditional macOS smoke test

Use the captured Stage A results as fixtures. This isolates operating-system constraints without spending further API calls.

| Check | Smallest test and proposed pass evidence |
|---|---|
| Shared freshness | One companion writes one shared snapshot; the menu popover and desktop widget read its data timestamp. Neither surface independently polls providers. |
| Refresh while awake | Run without debugger for 30 minutes: initial write plus six scheduled five-minute writes. Log scheduled/actual times. Proposed tolerance: writes occur within 30 seconds of schedule while awake. Measure widget render lag separately; do not apply that tolerance to WidgetKit. |
| Stale and recovery | Stop updates and inject an expired timestamp. Both surfaces expose age/unknown status without a current green rating. Proposed expiry for this test: ten minutes. Verify after sleep/wake; no sleep-time polling is required. |
| Origin fallback | Test granted location, denied location, and unavailable location. Fixed-origin destinations remain usable; affected dynamic-origin destinations request an origin or permission. |
| Apple Maps handoff | Open car and transit directions, each with fixed and current-location origin. Visually confirm endpoints and mode. Log failures; matching ETA is not required. |
| Capacity sanity | Read a fixture with five destinations; no loss or mixing of origins/modes. A plain popover list is sufficient; do not settle widget sizing here. |

Widget freshness remains conditional on observed system scheduling. If it is unsatisfactory, record a product decision about acceptable lag before designing the desktop surface.

## Decisions

Proposed sequence: access → data semantics → native shell → implementation decision. Stop at an earlier failed gate.

Defer production UI, onboarding, persistence, nationwide coverage, public credential distribution, launch terms, and a backend. No historical tracking database. Public distribution requires a separate access decision even if private use passes.

Final traffic thresholds and transit color rules stay open until representative responses are available. This test proves inputs and failure visibility, not ETA accuracy or long-term reliability.

## Build

This is a plan for a disposable feasibility prototype. The user authorized Stage A execution on 2026-12-11. Stage B remains outside that execution request.

After execution is requested, use `bmad-build-auto` for the scoped prototype, with quick review. Stage A must use real authenticated responses for provider feasibility; Stage B may replay them. Do not replace unavailable provider evidence with mocks and declare success.

Deliver a short findings record here: each gate's verdict, redacted request/response references, field interpretation, actual call counts, native timestamps/screenshots, remaining unknowns, and a recommendation to proceed, revise, or stop. Link any retained probe from that record. Do not create the full app automatically.

## Outcome

Stage A readiness checks ran on 2026-12-11; authenticated tests are blocked on provider credentials. See [Stage A findings](stage-a-findings.md). Address matches were obtained for both endpoints. No route durations or live transit responses were obtained, and Stage B has not started.

Proceed to implementation planning only when access and the baseline are established, representative transit results are usable, and native constraints are acceptable. A limited pilot can proceed conditionally with explicit timetable-only/partial-live states, provided the product accepts the observed coverage gaps. A missing live example is inconclusive, not proof of no delays.

The spike's effort is not an estimate of the production build.

## Assumptions and open decisions

- Proposed one-day timebox, write tolerance, and ten-minute expiry require user acceptance before becoming build constraints.
- The primary route uses the supplied fixed home origin and does not require current-location access. Address-level geocoding matched both endpoints; the exact office entrance remains unverified. The executor can select supplementary public transit pairs and verify returned modes.
- The user supplies or obtains provider access before authenticated testing. No relevant credentials were found in the checked project environment; existing accounts elsewhere remain unknown.
- After the spike, the user decides whether the observed widget lag and partial-live coverage are useful enough. No numeric ETA-accuracy target is invented here.
