---
type: technical
topic: German public transport APIs
decision: Select a simple transit API for Stuttgart with expansion across Germany
source: Official provider and public-sector documentation
status: complete
created: 2026-12-11
updated: 2026-12-11
verified_claims: 0
unverified_claims: 4
---

# Public transport data for CommutePeek

## Recommendation

Use **MobiData BW's TRIAS API as the first public transport candidate**, alongside the previously selected TomTom driving approach. It supplies journey planning from coordinates and available real-time predictions, without operating our own routing engine. Its current terms make access free until further notice. This is a recommendation for a Stuttgart pilot, not a claim that nationwide live coverage or production access has been validated. [1] [2] [3]

## Candidate comparison

| Candidate | Suitability | Reason / unresolved gate |
|---|---|---|
| MobiData BW TRIAS | Preferred Stuttgart pilot | Coordinate-based journeys, planned/live information; documented registration; regional live completeness requires testing. [1] [2] |
| MobiData BW EFA JSON | Secondary regional option | Same general data source, simpler JSON integration, but state portal calls it less stable. Current provider dataset page omits it; availability should be confirmed. [1] [4] |
| HERE Public Transit | Commercial runner-up | Managed journey planning with walking/transfers and location-dependent live information. Exact current cost and Stuttgart delay fields need confirmation. [7] [8] |
| Google Routes transit | Alternative requiring more checking | Transit routing is documented, but the inspected response does not establish a paired scheduled/predicted baseline for our rating. [9] [10] |
| Transitous | Exclude as default | Public service requires open-source/non-commercial use and coordination for automated requests. Possible later commercial distribution conflicts with that default. [11] |

Preference weights: integration simplicity 35%, Stuttgart fit 30%, Germany expansion 20%, cost 15% (analyst assumptions). Numeric vendor scores are deliberately deferred: unknown live coverage and request allowances would give false precision. TRIAS leads on documented regional access and free service; HERE becomes preferable if one managed provider with validated broader coverage outweighs cost.

DB and DELFI were screened as leads. No fully verified, self-service, free nationwide door-to-door live API was established in this bounded check. This is not a claim that none exists. Building a router from raw national timetable feeds would add operations and data work, contrary to the current simplicity goal.

## Rating and missing data

Do not build a historical tracking database for transit. Compare planned and predicted arrival information for the journey, and account for alternative connections after cancellations. This is a proposed interpretation to validate against actual API responses. Keep waiting time in the door-to-door estimate; do not label an ordinary wait for the next service as a disruption.

Proposed UI semantics:

- Normal: live predictions indicate no material additional journey delay.
- Elevated / red: additional arrival delay or a disrupted journey exceeds thresholds to be agreed; account for replacement routes rather than only adding individual train delays.
- Timetable only: no reliable live prediction for relevant legs. Never infer green solely from missing delay data.
- Unavailable / stale: no usable journey result or an old observation.

The factsheet exposes controls for estimated times, disruptions and timetable-only calculations. It does not by itself prove the exact cancellation/replanning behavior our UI needs. [2]

## Germany expansion and distribution

TRIAS is a reusable interface, not a guarantee of uniform data coverage. Another region, VRS, documents TRIAS access too; this supports a path to additional regional providers. Keep transit-provider integration separate from the rest of the app, but integrate only BW initially. Do not market nationwide live coverage until representative regions are validated. [1] [6]

MobiData's dataset uses dl-de/by-2-0, which permits commercial reuse with attribution. Service access has separate conditions: the assigned requestor key must not be shared and mass access may be restricted. Public distribution therefore needs confirmation of the access model; a protected backend or separate registration for each app user may be necessary. A private pilot still needs the developer's registered access; confirm whether its assigned key may be stored in the desktop app. [1] [3] [5]

Five-minute polling is a product target, not a verified provider entitlement. As an illustrative budget, five transit destinations at five-minute intervals for eight hours/day produce 480 journey refreshes/day, or 14,400 in 30 days, before extra requests. Paired timetable/live calls could increase this. Desktop and menu bar should share results instead of polling independently.

## Limits and next validation

No account was created, provider contacted, credentials obtained or live route query executed. All technical findings are documentary. Confidence is medium: primary sources support the shortlist, but independent corroboration and actual response checks remain incomplete.

Before implementation, obtain BW access and confirm expected polling, public-app credentials and out-of-state coverage. Test at least a Stuttgart U-Bahn, S-Bahn, bus and transfer journey, then a journey outside BW. Check planned and predicted arrivals, cancellations, missed connections, missing predictions and walking legs. Prefer an actual documented disruption example to guessing response semantics. If national coverage is required at launch, reconsider HERE after a coverage, pricing and response-field check.

## Sources

All accessed 2026-12-11. Undated pages were read live; an access date is not a publication date. Findings relying on one publisher have medium confidence and remain unverified in the independent-corroboration ledger.

| Ref | Supports | Publisher / source | Publication or update |
|---|---|---|---|
| [1] | TRIAS access, format, live-data limits, dataset license | [MobiData BW dataset](https://mobidata-bw.de/dataset/trias) | 2026-10-27 |
| [2] | Coordinate journeys, estimates, disruptions, timetable-only controls | [NVBW TRIAS factsheet](https://mobidata-bw.de/data/MobiData-BW-Factsheet-TRIAS.pdf) | 2026-05 |
| [3] | Free access, key protection, request restrictions | [NVBW service terms](https://mobidata-bw.de/data/Nutzungsbedingungen_Trias.pdf) | 2026-09 |
| [4] | EFA JSON tradeoffs | [State data portal](https://www.daten-bw.de/suche/daten/echtzeit-fahrplandaten-opnv-baden-wurttemberg) | Undated current page |
| [5] | Commercial reuse and attribution | [GovData license](https://www.govdata.de/dl-de/by-2-0) | Undated |
| [6] | Another regional TRIAS provider | [VRS Open Data](https://www.vrs.de/fuer-unternehmen/open-data-service) | Undated |
| [7] | Managed transit routing and conditional live data | [HERE API overview](https://docs.here.com/transit/reference/introduction-for-the-public-transit-api-v8) | Approximately 2026-09 |
| [8] | Pricing verification gap | [HERE pricing](https://www.here.com/get-started/pricing) | Undated |
| [9] | Transit route support | [Google transit routing](https://developers.google.com/maps/documentation/routes/transit-route) | Undated |
| [10] | Inspected response contract | [Google REST reference](https://developers.google.com/maps/documentation/routes/reference/rest/v2/TopLevel/computeRoutes) | Undated |
| [11] | Community-service restrictions | [Transitous API policy](https://transitous.org/api/) | Undated |

## Freshness

Recheck access, price, licensing and API fields before integration and before public distribution. Dated technical material is older than this research method's one-month freshness window; live documentation review does not prove a running deployment's behavior. The helper calculates recheck dates of 2026-11-27 for the dataset, 2026-06-01 for the factsheet, and 2026-12-01 for the service-price terms. All are already due by age, so confirm them when obtaining access. Month-only publication dates use the first day of that month conservatively. Undated sources need checking at the decision point, not a guessed publication date.
