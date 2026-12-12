---
title: CommutePeek — Apple-only feasibility test
template: prototype-plan
version: 1.3.0
status: draft
created: 2026-12-11
updated: 2026-12-11
sources:
  - ../brief-commutepeek/brief-commutepeek.md
  - stage-a-findings.md
  - User-selected home to K15t route in this conversation
  - https://developer.apple.com/documentation/mapkit/mkdirections/etaresponse
  - https://developer.apple.com/documentation/mapkit/mkdirections/etaresponse/expectedtraveltime
---

# CommutePeek — Apple-only feasibility test

> **User direction, 2026-12-11:** Record the unresolved legal/display/cache question but defer it during technical feasibility work. This is a user-directed deferral, not a confirmed legal exception. Continue technical readiness checks; do not treat legal clarification as a prerequisite for those checks.

## Ask and goal

Can native Apple MapKit provide useful current car and transit estimates for the user's commute without provider accounts, keys, or a routing backend?

This plan replaces the TomTom/TRIAS test. Traffic ratings, historic comparisons, and delay/cancellation validation are no longer feasibility gates. No background collection is included for a future learned baseline.

Primary journey: Pirolweg 4, Gäufelden → K15t, Ostendstraße 110, Stuttgart. Use the fixed home origin first; location permission is a separate check.

## Timebox

[ASSUMPTION: Start with a two-hour Stage A timebox after the native toolchain is available. If required tooling or transit support prevents progress, record the exact blocker rather than adding a provider.]

## Where to build

Disposable probe: `spikes/commutepeek-feasibility/`. Findings belong beside this plan, in a new Apple-only findings file. Keep the previous Stage A findings as history.

The earlier run found no Git repository. Recheck before execution; do not initialize version control or create a branch merely for the test. Avoid persisting private coordinates or raw route geometry.

## Platform and technology

Use native Swift and MapKit on the user's Mac. First verify installed macOS, Swift, SDK, signing and execution prerequisites. The brief's OS version remains a prior observation until rechecked.

Use `MKDirections.calculateETA` with explicit origin, destination, departure-now and transport mode. Apple documents an ETA response with travel time, departure, arrival, distance and transport type. Confirm transit behavior on the installed SDK and actual service; Apple Maps showing transit routes is not proof of API support.

Use native address resolution and verify both address matches. Previous OpenStreetMap geocoding provides a cross-check, not evidence that native geocoding works.

No MapKit JS or Apple Maps Server API, custom backend, third-party SDK, provider signup, or persistent history is part of this test.

## Existing ground truth

The [updated brief](../brief-commutepeek/brief-commutepeek.md) selects Apple-only estimates and explicitly removes TomTom/MobiData access as a prerequisite. It retains two usual destinations, five maximum, per-destination mode/origin, Apple Maps handoff, and system-controlled widget refresh.

The [old findings](stage-a-findings.md) establish address-level geocoding matches, but contain no journey estimates. Their credential blocker applies only to the superseded provider approach.

Apple's [ETA documentation](https://developer.apple.com/documentation/mapkit/mkdirections/etaresponse) describes the returned travel information. [Expected travel time](https://developer.apple.com/documentation/mapkit/mkdirections/etaresponse/expectedtraveltime) considers expected traffic; it does not supply a comparison against normal conditions or establish transit punctuality.

## Options to compare

Compare car versus transit estimates on the selected commute. Do not compare vendors or rating algorithms. If Apple transit is unsupported or unhelpful, report that limitation and return to the product decision.

## Validation

### Stage A — smallest data check

| Check | Evidence to collect | Result interpretation |
|---|---|---|
| Native execution | Toolchain versions, build/run command and any capability/signing errors. | No provider-key setup required; native prerequisites may still block execution. |
| Endpoints | Native geocoder matches the supplied street, house number and municipality for each endpoint. | Reject ambiguous/wrong matches before calculating ETA. |
| Driving | One actual departure-now ETA response for home → K15t. Record mode, request/completion times, duration, departure/arrival and distance where returned. | Positive usable duration establishes one working query, not measured driving accuracy. |
| Transit | One actual departure-now transit ETA response for the same pair; preserve errors and returned mode. | Unsupported/empty transit is a finding, not a reason to silently substitute car or walking. |
| Waiting-time meaning | Compare departure, arrival, duration and query time against Apple Maps for the same endpoints/mode near the same time. | Record whether time until departure appears included; if unclear, leave interpretation open. Do not call ordinary waiting a delay. |
| Representative services | Supplement with public Stuttgart pairs only for bus, U-Bahn, S-Bahn or transfer cases not covered by the commute. Verify actual service composition in Apple Maps or returned detail. | An aggregate transit ETA alone cannot prove which services were used. Mark service coverage unverified if detail is unavailable. |
| Failure honesty | Deliberately test no result/offline or inject an explicitly synthetic failure into the probe output. | Show unavailable with last-success age, never a current ETA fabricated from the previous result. Synthetic failures prove output handling only. |

Compare with Apple Maps visually where available; matching times are not mandatory because Maps can choose or recalculate a different route. Record differences and route ambiguity rather than inventing an accuracy tolerance.

Make only the few calls required for these checks, sequentially. If throttled, record the error and stop retries. A successful small batch does not establish a quota or five-minute entitlement.

Record operational findings and minimal necessary values only after checking applicable Apple storage/caching conditions. Do not build an ETA dataset or retain raw responses for later baseline training.

### Stage B — only after useful estimates are demonstrated

Build a minimal menu bar companion plus desktop widget to test shared results, data age, five-minute companion updates while awake, measured widget lag, location allowed/denied/unavailable, fixed-origin independence and Apple Maps handoff. Test with two destinations and a five-entry capacity fixture.

Use one request owner; both surfaces consume the same latest result. Verify applicable caching/sharing conditions before selecting the shared mechanism. Widget refresh remains system-controlled. No five-minute desktop guarantee follows from the test.

The second usual destination is not yet specified. It is not needed for Stage A; ask for it before the everyday-use evaluation. Public supplementary routes are sufficient for service checks.

## Decisions

Proceed to the native smoke test only if car and transit produce useful estimates, or the user explicitly accepts a documented reduction in supported use. Revisit the brief if either mode fails. Do not automatically add a third-party provider.

After the native test, evaluate the two usual destinations in daily use before adding traffic ratings or a learned baseline. The user decides whether the estimates are sufficient.

## Build

The instruction to continue Stage A carried forward to the revised data check. The user subsequently requested continued technical feasibility work with the legal question deferred; native widget readiness and compile checks now proceed. Full-app implementation remains outside this spike. Use the project's build workflow for disposable implementation; do not reuse the blocked provider run as if it were the Apple run.

Keep the probe throwaway and apply quick verification. Mock data cannot establish MapKit feasibility. Deliver a new findings record with pass/fail/inconclusive per check, commands, observed errors, call counts, source links and next action.

## Outcome

Stage A executed on 2026-12-11: native address resolution and both car/transit ETAs succeeded for home → K15t. See [Apple-only Stage A findings](apple-only-stage-a-findings.md). After the user installed Xcode 27.2, a native host and embedded WidgetKit extension built unsigned and deterministic model/store/link checks passed; see [Stage B findings](native-stage-b-findings.md). The user subsequently authorized Personal Team signing. The signed host writes and the extension renders a shared snapshot in WidgetKit Simulator through a team-prefixed macOS App Group. One five-minute host refresh and both Maps transport handoffs were observed. A subsequent [real desktop test](desktop-verification.md) demonstrated placement, automatic propagation from the live host, an actual invalid-input error, recovery and stale-fixture rendering. Exact latency, automatic expiry-boundary transitions, network outage and sleep/wake remain unverified. Test producers were stopped. A paid membership is explicitly excluded. Legal/display/cache questions remain recorded and are deferred by the user's instruction for technical work.

## Assumptions and open decisions

- Proposed two-hour timebox is a planning estimate, not a production estimate or approved acceptance threshold.
- Native transit ETA support, representative coverage, waiting-time semantics, throttling and execution prerequisites remain unverified.
- Freshness expiry and acceptable widget lag remain product decisions for the native smoke test.
- Any future retention for a learned baseline needs a separate permission and data-quality check; it is excluded here.
- The [targeted terms check](apple-only-stage-a-findings.md#targeted-terms-check--2026-12-11) found differing SDK/Program display wording and conditional temporary-storage allowances, but no explicit ETA-only exception. Applicable accepted terms and text-only display permission remain unresolved; the cache proposal is not an Apple-approved TTL.

## Timed expiry follow-up — 12 December

The [actual desktop experiment](expiry-transition-verification.md) observed an automatic fresh-to-stale transition after age 12:00 and by 13:21, despite a ten-minute threshold, with the host stopped. Genuine-data recovery propagated to the desktop at approximately five seconds data age. Test processes were then quit. Future expiry timeline entries need correction and repeat measurement; the original widget behavior was deliberately left unchanged during this test. The paid-membership exclusion remains binding.
