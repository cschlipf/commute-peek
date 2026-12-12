---
title: CommutePeek Stage A — access readiness and endpoint check
status: blocked
date: 2026-12-11
---

# Stage A findings

> **Current next step:** Execute the [Apple-only feasibility plan](apple-only-feasibility-plan.md). The blocked status below belongs to the old provider run.

> **Scope changed:** The user subsequently chose native Apple MapKit for the initial evaluation, prioritizing simplicity and minimal dependencies. The [current brief](../brief-commutepeek/brief-commutepeek.md) supersedes this document’s TomTom/TRIAS approach. Preserve the findings as history; revise the test plan before further execution. Missing TomTom/MobiData keys do not block the new Apple-only evaluation.

**Verdict: blocked on provider credentials.** Readiness and geocoding checks ran; authenticated routing did not. No claim about live journey feasibility is established. Stage B has not started.

## Checks performed

| Check | Observed result |
|---|---|
| Local access | No environment variable names containing TOMTOM, TRIAS, or MOBIDATA; no root `.env` files; no existing spike directory. This does not establish whether the user has provider accounts elsewhere. No unrelated credential stores were searched. |
| Version control | Project is not a Git repository. No branch or commit created. |
| Home geocoding | One Nominatim result matched house 4, Pirolweg, Öschelbronn, municipality Gäufelden, postcode 71126. Home coordinates were deliberately neither printed nor persisted. |
| Office geocoding | Building match at house 110, Ostendstraße, Stuttgart, postcode 70188: latitude 48.7817148, longitude 9.2076158. Two additional POIs at the same address are not the office entrance. Address-level match is established; exact entrance is unverified. |
| Calls | Two successful public Nominatim address-search requests. Zero TomTom routing calls; zero TRIAS calls; no registrations or provider messages. |

Geocoding used `https://nominatim.openstreetmap.org/search`, `format=jsonv2`, `addressdetails=1`, `limit=3`, with the two addresses from the plan and more than one second between requests. Results are OpenStreetMap-derived address matches, not provider routing validation. Re-resolve the private origin in memory when executing the journey query.

## Refreshed documentary evidence

- [TomTom routing reference](https://docs.tomtom.com/routing-api/documentation/tomtom-maps/v1/calculate-route): `computeTravelTimeFor=all` requests historic, no-traffic, and live travel-time summaries. Candidate comparison: current best-estimate duration against `historicTrafficTravelTimeInSeconds` on the returned route. `trafficDelayInSeconds` measures delay against free-flow conditions and cannot serve as our “more than usual” measure. Actual route values and data freshness remain untested.
- [TomTom pricing](https://docs.tomtom.com/pricing): public page currently lists 20,000 free monthly Routing API requests. Five destinations, eight hours/day, five-minute intervals, 30 days gives 14,400 calls at one call per refresh; two calls gives 28,800. These are illustrative all-car totals. Account eligibility, rate limits, extra calls, attribution, and direct-client terms remain unconfirmed. Public pricing alone does not pass the account gate.
- [MobiData access instructions](https://mobidata-bw.de/dataset/trias): application by email results in an individually assigned endpoint and authentication. The published generic endpoint is not a substitute for assigned access. Available real-time data depends on upstream suppliers.
- [MobiData service terms](https://mobidata-bw.de/data/Nutzungsbedingungen_Trias.pdf), sections 3, 5, and 6: assigned keys must be protected and not shared; access is free until further notice; request rate/count can be restricted. No numerical five-minute entitlement was established. Direct private-client use and requested polling allowance need confirmation through the assigned access conditions.
- [TRIAS factsheet](https://mobidata-bw.de/data/MobiData-BW-Factsheet-TRIAS.pdf): coordinate journeys and controls for estimates, disruptions, and timetable-only calculations are documented. Use timezone-aware UTC conversion for request timestamps. No response was obtained to verify actual prediction, cancellation, or connection semantics.

All linked documents were read during this run. Documentary support does not replace authenticated response evidence.

## Gate status and next action

| Gate | Status | What unlocks it |
|---|---|---|
| Provider access and account budget | Blocked | TomTom routing-enabled key; assigned TRIAS endpoint, requestor key and any additional authentication; applicable account allowances. |
| Same-route driving baseline | Inconclusive | One successful route-now response for home → K15t with all travel-time summaries. |
| Representative transit journeys | Inconclusive | Authenticated home → K15t query; supplementary pairs only for uncovered bus/U-Bahn/S-Bahn/transfer cases. |
| Missing/partial live and disruption semantics | Inconclusive | Actual response fields and an authentic or documented disruption example. Synthetic fixtures alone cannot pass this gate. |

The smallest next step is supplying existing access locally, or obtaining it. Do not paste secrets into the findings or chat. No account registration, legal acceptance, provider outreach, substitute integration, or UI implementation was performed.

## Auto Run Result

Status: blocked

Blocking condition: provider credentials are absent from the checked project environment. TomTom key and assigned MobiData endpoint/authentication are required for Stage A's authenticated tests.

Readiness findings are retained above. No probe implementation or mocked success was substituted for missing live evidence.
