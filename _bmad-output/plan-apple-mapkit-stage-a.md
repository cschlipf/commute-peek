---
title: Apple MapKit Stage A probe
type: chore
ticket: ''
created: '2026-12-11'
status: built
baseline_revision: NO_VCS
route: oneshot
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
followup_review_recommended: false
context: [_bmad-output/prototype-plan-commutepeek-feasibility/apple-only-feasibility-plan.md]
warnings: []
deferred: []
---

<intent-contract>

## Intent

**Problem:** Apple-only route feasibility is unknown. The user authorized Stage A for home in Gäufelden to K15t Stuttgart.

**Approach:** Build a throwaway native Swift probe of at most 100 lines. Resolve the supplied addresses with MapKit, query departure-now car and transit ETAs sequentially, and print redacted operational results. Accept endpoint addresses as command arguments rather than retaining home coordinates. Bound execution with a timeout. Record errors honestly and supplement transit checks only if the primary query succeeds. No UI, history, third-party services, or Stage B.

</intent-contract>

## Implementation Notes

Created a 78-line native Swift probe. Compiled successfully with Command Line Tools; both native address matches and both ETA modes succeeded. Added separate request-to-arrival and until-departure values after observing that transit travel time excludes initial waiting. Apple Maps UI comparison is unavailable: computer-use access to Maps was denied. No coordinates or raw route responses were saved.

Oneshot: a single small native probe, no existing app code. macOS 27.2.1 / 26B131, Swift 6.4.2, Command Line Tools selected. No Git repository; baseline will be NO_VCS.

## Plan Change Log

## Review Triage Log

### 2026-12-11 — Review pass
- verdicts: 1 finding — high 0, medium 1, low 0, false 0, maybe-false 0
- findings:
  - `[medium]` `[patch]` Missing findings record — verified missing at review time; added apple-only-stage-a-findings.md with commands, measured observations, call counts and limits. Verified links and status afterward. No code change; no API repeat required.

## Verification

- Compile `spikes/commutepeek-feasibility/main.swift` with `xcrun swiftc`, then run with the two user-supplied addresses. Expect address verification and either genuine ETA values or structured service errors. A failure is an experimental finding, not a passing ETA gate.
- Verify timeout, no coordinate output, explicit requested mode and error domain/code. Record observed service failures without repeatedly retrying a throttled request.
- Save Apple-only findings next to the feasibility plan. Do not retain raw route responses or create a history dataset.

## Auto Run Result

Status: built

Implemented a throwaway native Swift probe; this status describes the probe, not full Stage A acceptance or the app.

Files: spikes/commutepeek-feasibility/main.swift; this execution record; prototype-plan-commutepeek-feasibility/apple-only-stage-a-findings.md; updated Apple-only feasibility plan outcome.

Verification: compiled successfully twice. Two genuine primary-route runs returned matched endpoints and car/transit estimates, exit 0. Missing-argument run exited 64 without calls. Unresolvable origin returned MKErrorDomain code 4, exit 2. No coordinates or raw route geometry persisted. Best-effort added-file diff inspected at /tmp/commuter-stage-a-review.diff; no version control available.

Review: one medium finding patched by adding the required findings record; zero deferred/rejected findings. Follow-up review recommended: false. Patch counts: high 0, medium 1, low 0.

Residual risks: visual Maps comparison and individual transit service coverage unavailable due to app-access denial; timeout/throttle paths inspected but not forced; no polling/reliability proof. Applicable Apple display/storage conditions require resolution before UI design. No Stage B work performed.
