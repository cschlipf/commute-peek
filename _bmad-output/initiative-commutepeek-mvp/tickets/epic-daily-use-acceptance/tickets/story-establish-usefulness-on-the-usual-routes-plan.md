---
title: Establish usefulness on the usual routes
type: validation
ticket: 1
created: 2026-12-13
status: in-progress
baseline_revision: '43196cf2916720c0c0707050690aed95eb350d12'
route: oneshot
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
 - AGENTS.md
 - _bmad-output/initiative-commutepeek-mvp/tickets/epic-daily-use-acceptance/epic-daily-use-acceptance.md
 - _bmad-output/brief-commutepeek/brief-commutepeek.md
 - _bmad-output/initiative-commutepeek-mvp/tickets/epic-shared-estimates/result-sharing-contract.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** CAP-4; INV-1, INV-2, INV-3, INV-4, INV-5, INV-6. No numerical OKRs.

Validate the existing installed personal-use app, representative Stuttgart journeys and the actual usual routes; reuse feature verification without relabelling fixtures as live evidence. Record actual behavior and unsupported/inconclusive outcomes. Daily-use acceptance belongs to the user and cannot be inferred from compile/tests or a single ETA.

The user confirmed Pirolweg4, Gäufelden → K15t, Stuttgart, using public transport, and explicitly answered that the app has not yet been tried in daily use. A second usual route is not confirmed. The Library route is a generated test fixture, not a usual route. Validate confirmed transit endpoints through the existing adapter without changing stored configuration; note any saved-mode discrepancy. Do not invent a return route or a positive usefulness judgment.

Use native Apple services/free Personal Team. Retain success/error separation, freshness/departure suppression, bounded transient data and fixed/current isolation. Do not change global location/network/appearance settings, overwrite personal routes, add providers, create long-term result history or claim Apple legal/display/cache clearance. Native interactions use cua_repl only. Actual restart, sleep/wake, physical movement, permissions and outage trials require observed evidence; do not infer them from the spike or deterministic tests.

</frozen-after-approval>

## Tasks & Acceptance

- [x] Load actual story/epic requirements and prior feature evidence; identify acceptance inputs and incomplete checks.
- [x] Ask user for usual routes and daily-use judgment; record one confirmed transit route and Not tried in daily use yet.
- [x] Run bounded one-shot product MapKit adapter checks for the confirmed usual route and public representative candidate endpoints; retain outcome flags only, no ETA history or geometry.
- [ ] Observe installed host/widget/native recovery when accessible. Product app and WidgetKit Simulator currently return cgWindowNotFound; do not bypass UI access or alter global settings.
- [ ] Confirm the actual second usual route (or explicit scope revision to one route), complete remaining real recovery/movement/service-coverage checks, and obtain the user's daily-use judgment.
- [ ] Mark acceptance only when actual evidence and user judgment meet CAP-4; leave this plan in-progress otherwise.

## Implementation Notes

No product feature change is planned. A temporary diagnostic executable will compile the unmodified product AppleEstimateProvider against the current release model library, read selected endpoints without modifying saved data, request one result per case with no automatic retries and a global deadline, validate via the product duration rules, and emit only counts/flags/outcome labels. Transit ETA aggregate success does not prove bus/U-Bahn/S-Bahn/transfer routing; route-service identification remains unverified without corresponding Maps detail. Overnight samples do not establish usual commute-time behavior.

Prior feature evidence: 48 automated tests and signed host/extension packaging passed at the baseline. Unlocked native checks observed real place selection/save/cancel/keyboard Move Up and small-widget registration/setup/route choices. Configured real-result render, actual Maps handoff, drag, VoiceOver/tint and public-test-route cleanup remain pending. Current native access retry returns cgWindowNotFound for host and WidgetKit Simulator. Apple display/cache permission remains deferred, not cleared.

## Verification

- Strict/deep codesign verification of the installed app and read-only --diagnose-sharing flags; no producer started by diagnostic.
- One bounded live diagnostic using existing product adapter/model. Record invalid/unsupported/ambiguous results honestly and stop on throttling. Delete temporary diagnostic source/binary after collecting flags.
- Inspect documentation diff against actual outputs and user answers; independent quick evidence review before committing the record. No push.

## Review Triage Log

Independent quick evidence review completed with no findings. The reviewer checked the record for unsupported claims, contradictions and misrepresented passes. Acceptance remains in progress; the review does not replace the pending native checks or user judgment.

## Acceptance evidence collected

| Check | Observation | Interpretation |
|---|---|---|
| Installed development signature | Strict/deep codesign verification passed | Signed installed bundle valid; not UI acceptance |
| Owning-process shared storage | Read-only diagnostic: configurationReadable=true, containerResolved=true, routeCount=2, resultsReadable=true, resultRouteCount=2, sessionPresent=true, snapshotValid=true, resultsExcludedFromBackup=true, producerStarted=false | Host can read shared configuration/results; not a new extension-render observation |
| Confirmed usual route, Transit | Existing selected Pirolweg4 fixed origin and K15t/Stuttgart destination passed endpoint guards; unmodified product adapter returned finite nonnegative validated transit duration with paired departure | One live out-of-hours aggregate ETA sample, not daily-use accuracy or service-type proof |
| Saved mode discrepancy | Saved K15t mode was Driving; only the diagnostic value copy was changed to Transit | Saved configuration was not changed; intended Transit setup still needs alignment before daily trial |
| Public driving candidate | Stuttgart Hauptbahnhof → Flughafen Stuttgart returned a valid product-adapter driving result | One sampled real driving ETA, not a reliability target |
| Bus candidate | Stuttgart Westbahnhof → Stuttgart Feuersee: unique native search results and valid transit aggregate/departure | Bus identification not confirmed by aggregate ETA |
| U-Bahn candidate | Stuttgart Charlottenplatz → Stuttgart Ruhbank Fernsehturm: unique native search results and valid transit aggregate/departure | U-Bahn identification not confirmed |
| S-Bahn candidate | Herrenberg Bahnhof → Stuttgart Hauptbahnhof: unique native search results and valid transit aggregate/departure | S-Bahn identification not confirmed |
| Transfer candidate | Gäufelden Bahnhof → Flughafen Stuttgart: unique native search results and valid transit aggregate/departure | Actual transfer/legs not confirmed |
| Native app / WidgetKit Simulator | Current CUA lookups both return cgWindowNotFound | No new visual, Maps, permissions, outage, sleep/wake or movement pass |
| User acceptance | User says Not tried in daily use yet | CAP-4/SC-6 remains incomplete |
| Second usual route | User will provide a different second route | Await exact origin/destination/mode; do not infer reverse journey or count generated Library fixture |

The temporary diagnostic compiled the existing Sources/CommutePeekApp/AppleEstimateProvider.swift against the baseline release CommutePeekModel library. Six sequential ETA cases returned valid results; no retries, throttling or errors were observed in this run. A 90-second watchdog/100-second outer deadline bounded execution. Only outcome/mode/validity flags were printed; no numeric ETAs, provider dates, geometry or comparison history were retained. Temporary source and executable were removed; probe exit0 and cleanup were observed. No producer/configuration write, location permission request, network setting or sleep action was performed.

These are overnight samples, not evidence for the normal commute time. Native service identification still requires fresh corresponding Maps details. The prior spike's bus/S-Bahn/transfer observation is historical feasibility only and is not promoted into current product acceptance. The 48 baseline automated tests/signing/build evidence are reused because no product code changed; they are not rerun or relabelled as real recovery evidence.

## Remaining acceptance work

- Receive the user's different second route and validate its exact selected endpoints/mode.
- Align the saved K15t setup with the confirmed Transit intention through the native configuration flow; current window access prevented that operation. No saved mode was silently changed.
- Observe matched real host/widget values and Maps journeys; native configuration, affected-slot deletion, keyboard/VoiceOver/tint/long strings and earlier drag behavior remain open.
- Complete real permission denial/re-enable and fixed/current isolation, actual outage/recovery, restart, sleep/wake and physical movement trials with the user available. Do not change global settings under a generic continue instruction.
- Restore original order and remove only the generated Native verification — Library route through native confirmation; it remains a test fixture.
- Obtain the user's usefulness judgment after daily use of the actual routes. Apple display/cache permission remains deferred, not passed or replaced by TTL limits.

**Current result:** in progress, not accepted. The missing route input, absent daily-use judgment, current native-access limitation and recovery/service-coverage gaps prevent completion. No release clearance or numerical accuracy/reliability claim is made.
