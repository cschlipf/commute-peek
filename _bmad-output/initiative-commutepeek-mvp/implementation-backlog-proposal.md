# CommutePeek implementation backlog

Prepared by Sofia, 12 December 2026. **Split and order approved by the user on 12 December 2026.** This is a repository planning artifact, not an instruction to start implementation. The active board now has four unrefined epic envelopes and six entries: the approved model story plus five planned entries requiring full criteria. No estimates or delivery dates are invented.

## Owning inputs

- [Initiative](initiative-commutepeek-mvp.md): CAP-1 through CAP-4, INV-1 through INV-6 and initiative completion checks.
- [Brief](../brief-commutepeek/brief-commutepeek.md#resolved-mvp-policies--12-december-2026): resolved product policies and SC-1 through SC-9; external dependency section remains authoritative.
- [Implementation companion](mvp-implementation-plan.md): spike evidence and residual checks.
- [Accepted interactions](../design-direction-commutepeek/current-mock.md#confirmed-decisions--december-12-2026), [design study](../design-direction-commutepeek/DESIGN.md), [overall mock 15](../design-direction-commutepeek/commutepeek-consolidated-15.png), [errors](../design-direction-commutepeek/commutepeek-errors-15.png) and [coverage](../design-direction-commutepeek/commutepeek-coverage-15.png).
- [Existing approved model story](tickets/epic-shared-estimates/tickets/story-last-success-and-error.md): preserve its criteria and model-only boundary. It receives freshness/invalidation as inputs; it does not implement policy thresholds, persistence or native UI.
- [Active epic index](tickets/tickets.toml): approved capability ownership and provider declarations; story indexes pin the precise dependencies.

The brief and initiative now resolve the former three open product questions. Older open/proposal labels in historical design prose are superseded by the confirmed interactions and resolved brief policies. No EXPERIENCE.md or architecture spine was found; do not cite nonexistent artifacts. Personal-use stakes and the accepted design allow this capability split without another discovery session. Detailed shared contracts must still be written at refinement, against the code, before dependent implementation.

## Approved capability owners

The user approved Sofia's cut; it is not a verbatim PRD epic map. One existing capability has one owner.

| Epic | Owns | Done when | Boundary |
|---|---|---|---|
| Save and manage usual routes | CAP-1; SC-2 | Two distinct routes and order survive restart; five can be saved, sixth handled; edit, cancel, confirmed removal, drag and keyboard reordering work with current/fixed origin. Saving works without location. | Owns configuration and stable identities, not result retention or surface-specific selection fallback. |
| Get comparable estimates with honest failure state | CAP-2; SC-3/7/8/9 | Real car/transit estimates feed the shared model; failures are isolated; all exact policy boundaries, transit duration semantics and temporary sharing/session checks pass. | Owns producer, location comparability, transient trend/result state and snapshot contract; no native surface layouts or long-term history. |
| Inspect routes in the menu bar and desktop widgets | CAP-3; SC-1/4 | Small one-route and medium two-distinct-route widgets match the up-to-five-route popover; star switching, Maps handoff, deletion fallbacks, long names and accessible native states work. | Owns selection persistence/WidgetKit configuration, rendering and consumer-side expiry/session rejection, consuming CAP-1/2 contracts. |
| Establish personal daily-use suitability | CAP-4; SC-5/6 | Installed real-route matrix and recovery evidence are recorded, and the user judges the two usual routes after daily use. | This is the existing evidence/acceptance capability, not a separate setup or go-live phase. Delivery, installation and feature tests stay with the feature stories. |

No numerical OKRs or baselines were agreed. All SC checks have an owner above; no new metrics or target bands are introduced.

## Approved story scopes in actual build order

The scopes and order below are approved and registered as entries. Apart from the existing model contract, each still needs refinement and approval of its full acceptance criteria; planned entries are not ready to start. Local permanent references are: model 3.1, Save routes 2.1, Real estimates 3.2, First glance 4.1, Several routes 4.2 and Daily-use judgment 5.1.

| Order / handle | Owner | User outcome and completion evidence | Prerequisites |
|---|---|---|---|
| 1 — Model (existing) | Shared estimates | Preserve the last comparable success with its own timestamp on failure; ignore foreign/late results and suppress non-current trend/departure. Run the existing controlled-event verification table unchanged. | None; already approved, unassigned and not started. |
| 2 — Save routes | Saved routes | Search/select a destination and optional fixed origin, name a route, choose car/transit and save it. Edit/cancel, confirmed removal, five-route capacity, persistent drag/Move Up/Move Down order and stable identities work after restart; denied location does not block saving. | Owns the initial product host/project and configuration schema it needs. It does not depend on result or widget implementation. |
| 3 — Real estimates | Shared estimates | A saved route gets a real car or same-response transit estimate with honest previous-value/error state, recovery and no overlapping requests. Verify 4:42 PM request → 4:48 PM departure → 5:30 PM arrival = 42 minutes; absent departure has no invented fallback. Fixed-origin routes remain independent of current-origin failures; stale callbacks cannot restore edited/deleted routes. Recent trend uses exactly five prior comparable samples, the resolved tolerance and all reset boundaries; the atomic backup-excluded snapshot publishes minimal session/expiry data without raw history or current coordinates. | Model + Save routes; resolve/surface Apple dependency before affected live integration. Owns provider/location adapter, awake refresh scheduling, trend policy and snapshot/session contract. Controlled producer and consumer-read fixtures prove the contract before native consumers integrate. |
| 4 — First glance on both surfaces | Glance surfaces | One saved route's real estimate appears in a native menu bar/popover and small widget; both show the same success timestamp, freshness, previous/error state and Maps endpoints/mode. Verify real failure/recovery, first launch/Add Route and host-absent expiry, including restart rejection of old sessions. | Real estimates. Consumes the already verified producer snapshot/session contract; this story owns native consumer rejection and requested timeline transitions. Trend rendering uses the supplied shared result, with no second calculation. Installable free-Personal-Team host/widget setup is included here, not a separate setup ticket. |
| 5 — Several routes at a glance | Glance surfaces | The user inspects up to five independent routes, star-selects/persists one menu bar route without a new request or closing the popover, and selects one/two distinct routes per small/medium widget independently. Reorder preserves identities; deleting menu selection chooses next/wraparound, deleting widget selection requests replacement only in that slot, and no routes yields Add Route. Verify mixed modes, per-route ages/errors, keyboard/VoiceOver, long strings, hours/minutes, day changes, Dark Mode and actual system tint. | First glance; extends the same producer/presentation/selection lane. Five real configured routes exercise the scheduler; synthetic fixtures remain labelled as synthetic. |
| 6 — Daily-use judgment | Daily-use acceptance | With the installed app, evaluate representative Stuttgart car, bus, U-Bahn, S-Bahn and transfers, plus the two usual routes. Record unsupported cases, actual permission/offline/recovery/sleep-wake/restart/movement behavior and the user's daily-use judgment. | Several routes at a glance; user supplies/confirms the actual usual second route and performs personal judgment (human participation required). Existing feature verification is reused, not replaced by a count of passed stories. |

The first tracer is **one saved route → real estimate → last-success/error rendering on both surfaces**, before expanding to all five-route surface behavior. Trend is part of the comparable-estimate outcome in Real estimates, not a later shared-code change that would create a dependency back from the producer epic to the surface epic. Native rendering of the supplied trend is verified in First glance. Minimal snapshot/session publishing and its fixture-based read checks belong to Real estimates; First glance owns the native consumers. No story spans epic ownership and no cross-epic cycle is introduced.

## Shared contracts and dependency mechanics

- Saved routes owns stable route identity, saved endpoints/mode/order, semantic change notifications and deletion events. Shared estimates consumes them; rename/reorder/selection must not invalidate comparable results.
- The approved model story remains independent and may run before saved-route work. It accepts identifiers and invalidation inputs; it does not need the persistence schema. Do not copy the epic-level prerequisite onto this independent story or add a whole-epic gate to its envelope.
- Shared estimates owns request ordering, captured-origin comparison, same-response departure/duration, freshness/retention evaluation and the minimal session/version/expiry snapshot contract. Save routes and real estimates establish these before native consumers integrate.
- At refinement, Real estimates records the shared contract in `tickets/epic-shared-estimates/result-sharing-contract.md` (a future artifact, not an existing file). It specifies route/revision/session identity, ordering, successful-request time, attempt/error fields, optional departure/duration basis, invalidation and expiry; native consumers reference that one contract rather than copying a schema.
- Glance surfaces owns menu selection persistence, native widget selection and route-deletion fallback. The route-management check proves deletion events; integrated selection behavior is completed here.
- The product work is one ordered shared-code lane. No implementation parallelism is claimed for host, model, producer, snapshot or surface changes. Independent fixture/observational evidence can be collected once its corresponding behavior exists.
- Apple Maps is a consumed handoff service owned by glance surfaces; MapKit and CoreLocation are consumed services owned by shared estimates (place search also used by saved routes); WidgetKit and free Personal Team/App Group setup are consumed/configured by glance surfaces. No provider backend is added.
- No architecture spine exists. A fresh chat with Winston can document the shared contracts against the spike before story refinement; this proposal does not invent an architecture decision or assume that invitation was declined.

## Policy checks carried into the implementation contracts

Use the brief's exact rules, not approximate minute labels:

- Fresh through age 600 seconds from successful request start, stale just after; failed latest attempt makes previous success non-current immediately. Negative/invalid time is never fresh.
- Remove last success at age 1800 seconds, including duration/trend/departure; repeated failures do not extend expiry. Test just before/at and absent-host reads.
- Five-prior arithmetic mean excludes current and uses unrounded values; tolerance max(120 seconds, 5% of mean), equality stable. Prior age 2100 seconds and gap 600 seconds are inclusive; just beyond resets/excludes as specified. Non-increasing time, failure, stale state and basis changes reset warmup.
- Exactly 250m is comparable, above invalidates previous success against its captured origin and resets trend against its fixed anchor. Repeated small moves must not evade the anchor check. Unknown/unreliable origin only permits labelled non-current previous data before expiry; valid next fix applies the movement rule.
- Persist configuration/order/explicit selections only across host relaunch. New session rejects old results, attempts, anchors and comparisons. The atomic temporary store is backup-excluded and contains no raw buffer, captured current coordinates, geometry or history. Purge on replacement/invalidation/deletion/normal quit/relaunch/expiry; when suspended, delete next execution and reject expired data on every read. Request timeline transitions without promising punctual macOS rendering.
- Native UI text is US English; preserve real place names and use actual locale/time preferences. Transit times across day changes include the date; no stale/past actionable departure, no generic-error claim of no connection.

## External dependencies and deferred scope

- **Apple permission:** carry forward the brief's documented applicability/display/cache uncertainty. No permission is inferred from TTL or this backlog. At affected provider/sharing/display integration, surface the unresolved dependency before relying on it; supported-release acceptance cannot claim clearance. Legal assessment remains deferred; no external contact, provider swap or layout change is authorized.
- **Real routes:** final evaluation needs the actual usual second route. Missing input blocks that evaluation, not the pure model or configuration work.
- **Native feasibility:** existing free-team sharing and transit samples are bounded spike evidence. A native limitation on the installed target, unsupported essential route or incompatible widget configuration returns for a product decision; do not silently substitute another provider or alter selection behavior.
- Out: iOS (BL-1), public distribution/launch, alternative providers, learned long-term baseline, ratings, notifications, accounts/cloud sync and embedded navigation.

## Approval and migration

- Decision: 2026-12-12 user approved the split/order and instructed Sofia to proceed. This authorizes creating and committing the backlog, not implementation, install, runtime permission changes or unattended builds.
- Four thin unrefined epic envelopes now own CAP-1 through CAP-4, with six registered scope entries. The original model story was moved with `tickets.py move`; its criteria and verification are unchanged, its parent/source mapping is updated, and its original id 1, refined approval and `after: []` are preserved.
- The active initiative index contains epics only. The original initiative leaf ID stays reserved; epic IDs are 2 through 5. Thin future entries retain `refine = true`; full acceptance criteria require refinement before execution.
- Provider declarations live in the initiative index; exact consuming stories have precise leaf prerequisites. No whole-epic gate delays the independent model.

## Validation record

- Parsed the draft TOML: four unique epic IDs, CAP-1 through CAP-4 owned exactly once, INV-1 through INV-6 represented, all epic dependencies resolve to preceding providers and no cycles. All local Markdown target files exist.
- Ran the active initiative's `tickets.py status`: the original approved model story remains unassigned in backlog, ready to start, with no dependency problems and zero open product questions.
- Ran `tickets.py trace` on the active initiative: CAP-1, CAP-3 and CAP-4 are still uncovered there, as expected before adopting this proposal; no dangling coverage, invariant, context or OKR references. This is not a claim that the active board is complete.
- Independent Tree/Dependencies check found a snapshot handoff mismatch and a potential backwards producer-to-surface dependency. Corrected both by putting snapshot/session/expiry publishing and trend into Real estimates, leaving First glance as native consumers. Candidate scope now has six stories. Coverage, exact policies, accepted mock behavior and external dependency treatment were confirmed.
- Independent recheck confirmed both fixes and no residual blockers for approval of the draft split/order. Inspected ticket-tool dependency handling: initiative-level dependencies declare providers, while precise leaf dependencies pin actual consumers; a whole-epic envelope gate is separate. This allows the model story to remain independent while producer integration waits for saved routes.
- On adoption, rerun status/next/trace on the migrated active tree. Confirm the model story retains its empty dependency list, refined approval and ready-to-start state; pin only actual consumer stories to provider outputs. Do not equate this proposal's structural checks with validation of uncreated story acceptance criteria or product behavior.

## Adoption validation — 12 December 2026

- `tickets.py status`: four unrefined epics, six entries (one approved model in backlog, five planned); no unpinned/undeclared prerequisites, ordering conflicts or drift, and zero open product-policy questions.
- `tickets.py next`: model 3.1 is unassigned and ready to start with `after: []`; route-management 2.1 is ready to refine. Real estimates waits for model/routes, first glance waits for saved routes/producer, several routes waits for first glance, and daily-use acceptance waits for integrated surfaces/producer evidence.
- `tickets.py trace`: initiative and all four epics report `clean: true`, with no uncovered capabilities, dangling IDs/invariants, coverage drift, unmapped OKRs or missing context. This verifies planning coverage, not implementation acceptance.
- `spec_lint.py`: seven Markdown files checked, zero findings. No product test/build/runtime trial was run for this documentation change.
- Independent active-tree validation read the four envelopes, all six entries and moved model and confirmed the expected readiness and prerequisite waits. The model's Description through Verification sections were also compared byte-for-byte before/after migration and are unchanged.
- The approval is for backlog structure and commit. New epics remain unrefined and five scope entries still require full verification contracts; no new entry is marked ready through capability coverage alone.
