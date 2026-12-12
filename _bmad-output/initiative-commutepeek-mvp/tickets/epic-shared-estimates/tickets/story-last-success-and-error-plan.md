---
title: Shared result and error model
type: feature
ticket: 1
created: 2026-12-12
status: done
baseline_revision: '98035b51e51ccb35d395ed4956a5c22520c52231'
route: full
route_source: pinned
risk: medium
review: thorough
review_source: pinned
lenses_ran: [blind-hunter, edge-case-hunter, verification-gap, intent-alignment]
review_loop_iteration: 0
context:
 - AGENTS.md
 - _bmad-output/initiative-commutepeek-mvp/tickets/epic-shared-estimates/tickets/story-last-success-and-error.md
 - _bmad-output/initiative-commutepeek-mvp/tickets/epic-shared-estimates/epic-shared-estimates.md
 - _bmad-output/brief-commutepeek/brief-commutepeek.md
 - _bmad-output/initiative-commutepeek-mvp/initiative-commutepeek-mvp.md
 - _bmad-output/initiative-commutepeek-mvp/mvp-implementation-plan.md
---

<frozen-after-approval reason="human-owned intent — do not modify unless human renegotiates">

## Intent

**Traces:** CAP-2; INV-1, INV-2, INV-3, INV-4, INV-5. No OKRs supplied.

**Problem:** A failed update must expose its error without erasing a comparable previous success or making it appear current. The disposable spike cannot provide this contract because its error and duration are mutually exclusive.

**Approach:** Build a pure Foundation-based Swift library with per-route result state, immutable accepted values, ordered attempt tokens and a shared presentation projection. Verify the approved story's complete controlled-event table without network or UI access. The caller supplies comparability invalidation and freshness; this library does not choose product policy thresholds.

## Boundaries & Constraints

**Always:** INV-1: use native tooling without paid services. INV-2: separate successful duration/request timestamp from latest attempt/error. INV-3: suppress current trend and actionable departure when failed, stale or missing. INV-4: retain only one success and one latest attempt per route, without a sample history. INV-5: isolate each route's state, including location errors. Preserve the approved story criteria; product policy defaults in the brief are authoritative for later integration.

**Never:** Change the spike or mock; build layouts, MapKit adapters, location access, persistence, snapshots or a host app. Story 3.2 owns TTL enforcement, moving-origin policy, trend calculation and result-sharing/session integration. Story 2.1 owns saved-route configuration; 4.1/4.2 own surfaces. Do not copy the spike's waiting-inclusive duration calculation or infer missing duration/departure/trend.

## I/O & Edge-Case Matrix

| ID | Scenario | Input / State | Expected Output / Behavior | Error Handling |
|----|----------|--------------|---------------------------|----------------|
| CAP-2, INV-2 | Success then failure | 42min success at08:00; failure08:05 | Preserve42min/08:00; expose attempt08:05 and error; non-current | No trend/actionable departure |
| CAP-2, INV-2 | Empty then failure | No accepted success | No successful duration/timestamp, before or after failure | Expose only actual error |
| CAP-2, INV-2 | Repeated failure then recovery | Failure08:10 then45min success08:15 | Failures preserve prior success; recovery replaces duration/time | Clear active error only on accepted success |
| CAP-2, INV-3 | Stale or incomplete data | Caller marks success stale, or optional data missing | Retain previous duration/time for stale; absent optional fields stay absent | Never invent a stable trend or departure |
| CAP-2, INV-3 | Departure boundary | Fresh success; departure equals evaluation time then precedes it | Equality usable; later evaluation suppresses departure | Other freshness checks still apply |
| CAP-2, INV-2 | Loading | Start another attempt after success | Keep success/time; expose loading without claiming a completed success | Start alone cannot clear accepted failure |
| CAP-2, INV-2 | Invalidation/foreign result | New comparison version, foreign route, or old-version response | Invalidation clears old success/error; irrelevant responses leave state unchanged | Old data cannot return |
| CAP-2, INV-2 | Response order | Younger attempt accepted before older success/failure returns | Preserve younger outcome, even with identical wall-clock timestamps | Ignore older completions |
| CAP-2, INV-5 | Two routes | Fixed-origin A succeeds; B gets location denied | A unchanged; B retains only its own comparable previous success | Error isolated to B |
| CAP-2, INV-3 | Two consumers | Same model and evaluation inputs | Identical duration/time/error/freshness/trend/departure projection | No consumer-specific calculation |

</frozen-after-approval>

## Code Map

- `Package.swift` (new): product library and test target; no external dependencies or existing package to integrate.
- `Sources/CommutePeekModel/RouteResult.swift` (new): Foundation-only route identity/comparison version, attempt, success/failure and presentation value types; state transitions.
- `Tests/CommutePeekModelTests/RouteResultTests.swift` (new): Swift Testing controlled-event assertions for all matrix rows and the story verification table.
- `spikes/commutepeek-feasibility/native/Shared.swift`: inspected `Estimate`, `TrendHistory`, `SnapshotStore`; leave untouched. `Estimate.duration` rejects errors and derives arrival minus request, so it is unsuitable for reuse.
- `.gitignore`: already excludes `.build/`; no change needed. Existing native build scripts belong to the spike, not this model library.

## Tasks & Acceptance

**Execution:**
- [x] `Package.swift` — create a minimal Swift package exposing CommutePeekModel and its tests, independently runnable before app setup.
- [x] `Sources/CommutePeekModel/RouteResult.swift` — implement route/revision identity, ordered attempts, success/error retention, invalidation and deterministic presentation.
- [x] `Tests/CommutePeekModelTests/RouteResultTests.swift` — exercise every approved story case, including equal attempt timestamps, recovery, empty/loading and independent consumers/routes.

**Acceptance Criteria:**
- CAP-2: WHEN a comparable attempt succeeds, the model shall replace the last success with its supplied duration and result timestamp.
- CAP-2: WHEN a comparable attempt fails, the model shall expose its error and attempt time separately while preserving any last successful duration and time.
- CAP-2: WHEN further attempts fail, the model shall retain that success unchanged.
- CAP-2: WHEN recovery succeeds, the model shall replace success fields and clear the active error.
- CAP-2: WHEN no success exists, the model shall expose no success time, duration, trend or usable departure.
- CAP-2: WHEN an error or supplied stale state applies, the projection shall mark the value non-current and omit trend and actionable departure.
- CAP-2: WHEN optional trend/departure is absent, the projection shall keep that field absent.
- CAP-2: WHEN departure precedes evaluation time, the projection shall suppress it; equality shall remain usable if otherwise current.
- CAP-2: WHEN comparison version changes, the model shall remove previous success and error.
- CAP-2: WHEN a foreign or obsolete-version result arrives, the model shall remain unchanged.
- CAP-2: WHEN an older-started attempt completes after an accepted younger result, the model shall ignore it, irrespective of wall-clock timestamp ties.
- CAP-2: WHEN an attempt starts, the model shall preserve successful duration/time without asserting new success.
- CAP-2: WHEN one route fails, other routes shall remain unchanged.
- CAP-2: WHEN two consumers evaluate the same state and inputs, their presentation values shall be identical.

## Implementation Notes

- Implemented a standalone Foundation library with immutable success/failure payloads and shared presentation. Opaque tokens carry route/version, a generation identity and monotonic issuance order; invalidation revokes all old tokens even when a label is reused. No sample history or provider/UI integration was added.

## Plan Change Log

## Review Triage Log

### Review pass 1 — 12 December 2026

Four lenses ran (three concurrently, the fourth when a slot became available). All results were collected before triage. Findings were verified against source and the story boundaries. Verdicts: 4 medium, 3 low, 6 false; duplicate duration reports remain separate below. No unresolved intent gap or plan deviation was found.

| Finding | Verdict | Route | Evidence / disposition |
|---|---|---|---|
| Blind1: invalid duration | medium | patch | Public success initializer accepts negative/nonfinite duration and presentation exposes it. Add a documented finite/nonnegative precondition; provider validation/failure mapping belongs to the caller. |
| Blind2: cancelled attempt loading | low | patch | A caller abandoning the newest token leaves loading true. Scheduler/cancellation machinery is excluded; document required failure completion or invalidation, without adding API. |
| Blind3: copied mutable owners | low | patch | Copies share generation/sequence and can issue equivalent tokens. This value model requires serialized authoritative ownership; document copies as snapshots rather than independent issuance owners. No production concurrent owner exists. |
| Blind4: nonfinite dates | medium | patch | Nonfinite request/attempt times can be projected and positive-infinity departure passes the comparison. Constrain supplied dates at input boundaries with documented preconditions. |
| Blind5: consumer assertion overclaims | false | reject | The plan explicitly excludes native UI/integration and states same model plus same inputs. Equality checks correctly prove model projection determinism, not integration. Clarify test comment only. |
| Blind6: unissued-token test absent | low | patch | Existing cases cover other instances, not sequence greater than issued on a shared-generation copy. Add the precise rejected-token case. |
| Edge1: invalid duration | medium | patch | Independently confirms Blind1 at success initializer; same small validation patch, no new public surface. |
| Verification1: independent success/attempt timestamps | medium | patch | Existing successful projection assertions use equal timestamps. Add distinct input times, assert both fields immediately and after failure. |
| Intent1: actual consumers absent | false | reject | Frozen intent explicitly requires a pure library and excludes UI/snapshot integration; deterministic shared projection is the required surface. |
| Intent2: pending start timestamp absent | false | reject | Plan explicitly keeps the prior accepted outcome and timestamp during pending work. Story defines latest attempt as accepted update and requires loading not to replace successful time. |
| Intent3: fresh success remains current during loading | false | reject | Loading alone is not a failure/stale input or new success. Retaining still-fresh accepted data respects the story; no requirement suppresses it just because another request started. |
| Intent4: timestamp distinction | false | reject | Implementation separately uses success.requestedAt and accepted token.startedAt. The missing assertion is handled by Verification1; no code conflation exists. |
| Intent5: real policy/location behavior not exercised | false | reject | Freshness/invalidation are explicitly inputs. TTL, real location and provider validation are assigned to later integration; no such runtime claim is made. |


## Design Notes

Keep a per-route value state rather than a global route store: persistence and route management are later work. Use attempt tokens issued at start with monotonic sequence and comparison identity; ordering must not depend on Date equality. A completion may be accepted only for its route/version and eligible issued attempt; repeated completions cannot rewrite an accepted attempt. Invalidation must invalidate outstanding tokens, including when a previously used comparison label is supplied again.

Success holds caller-supplied duration, request timestamp and optional trend/departure. Do not derive transit duration here. The pure presentation method takes evaluation time and caller freshness; failed latest accepted outcome overrides freshness immediately. Pending work must not erase the previous accepted error or success. Future adapters serialize mutations; this package introduces no asynchronous scheduler or concurrency guarantees.

## Verification

**Commands:**
- `env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test` — all deterministic model tests pass; no provider/network fixtures.
- `swift build -c release` — library builds in release configuration.
- `git diff --check` — no whitespace errors.

Review against every original story verification row and confirm that spike/design files are unchanged. No native UI/runtime or real outage claim is made by these model checks.

### Implementation verification — 12 December 2026

- `env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test` — passed: 10 Swift Testing tests, including a two-case parameterized ordering test, cover every original story verification row plus duplicate completion, clock reversal and reused comparison labels.
- `swift build -c release` — passed with the default command-line toolchain (it emits a missing framework search-path warning).
- `git diff --check` — passed. Spike and design files remain unchanged.
- Environment limitation: plain `swift test` under the selected CommandLineTools toolchain cannot find the TestingMacros plugin. `swift test --build-system native` also fails there because it cannot find the Testing module. Selecting the already installed full Xcode through the command-local `DEVELOPER_DIR` above runs the tests successfully; no global developer-directory setting was changed.
- These deterministic model checks make no native UI, provider, TTL-policy, real-outage or integration claim.

### Final verification and matrix audit — 12 December 2026

- Re-ran `env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test` after all patches: all 11 tests passed, including both parameterized ordering cases.
- Re-ran `swift build -c release`: passed; selected CommandLineTools still emits its missing framework search-path warning.
- `git diff --check`: passed. Diff contains only package manifest, model, tests and this plan; no spike/design/ticket changes.
- Patched numeric/date input contracts, documented serialized authoritative ownership and cancellation completion, and added independently supplied timestamp and unissued-sequence verification. No findings deferred and no unresolved intent gaps. Input precondition traps are programmer-contract enforcement; provider payload validation belongs to the future adapter and is not claimed as exercised by these tests.

| Matrix row | Executed passing test(s) |
|---|---|
| Success then failure; repeated failure/recovery | successFailuresAndRecovery |
| Empty then failure | emptyFirstFailureAndInitialLoading |
| Stale or incomplete data | staleRetainsSuccessAndOptionalFieldsStayAbsent |
| Departure boundary | departureBoundary |
| Loading | loadingPreservesAcceptedSuccessAndError; olderCanFinishWhileYoungerIsPending |
| Invalidation/foreign result | invalidationRevokesOutstandingAndPreviouslyUsedLabels; foreignAndUnissuedTokensCannotChangeState |
| Response order | youngerOutcomeWinsWithTiedTimestamps (both cases); olderCanFinishWhileYoungerIsPending |
| Two routes | routesAreIndependentAndProjectionIsDeterministic |
| Two consumers / identical model inputs | routesAreIndependentAndProjectionIsDeterministic (model determinism only) |
| Independent success and attempt timestamps | successRequestTimestampIsIndependentOfAttemptTimestamp |

Built is an implementation/review result, not user acceptance or product integration. No install or provider request was performed.

### User acceptance — 12 December 2026

The user accepted the remaining walkthrough with “Looks good. Let's finish the walkthrough and proceed with refining story 2.1.” Story3.1 is done. Walkthrough notes remain uncommitted by explicit request.
