---
title: CommutePeek native host and widget feasibility spike
type: feature
ticket: ''
created: '2026-12-11'
status: built
baseline_revision: NO_VCS
route: full
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
followup_review_recommended: true
context:
  - _bmad-output/prototype-plan-commutepeek-feasibility/apple-only-feasibility-plan.md
warnings: []
deferred: []
---

<intent-contract>

## Intent

**Problem:** Native ETA calls and WidgetKit compilation succeeded, but no host app/extension or shared data path has been built. The user installed and initialized Xcode and asked to continue the technical feasibility test.

**Approach:** Build the smallest native macOS host with menu bar UI and WidgetKit extension in the existing spike. Use home → K15t as two explicitly labelled car/transit entries, not two invented personal destinations. Demonstrate a single ETA producer and shared latest-result snapshot. Build and verify what the available signing/tooling permits, recording genuine runtime blockers. Legal uncertainty is recorded and deferred by explicit user instruction.

## Boundaries & Constraints

**Always:** Mark synthetic content as fixtures. Keep no history or raw route geometry. Use explicit timestamps, unavailable and stale states. Reuse Stage A's actual MapKit semantics including initial transit waiting. Use Xcode per process via DEVELOPER_DIR, not global xcode-select changes. Keep user location private. Treat a build, standalone self-check, and hosted-widget observation as distinct evidence levels.

**Never:** Install software, accept terms, enroll accounts, create signing identities, weaken protections, initialize Git, alter unrelated apps, or claim a sandboxed App Group works without evidence. Do not silently substitute an unshared directory if App Group entitlement access fails. No production settings/onboarding or polished UI; no background history collection or auto-start installation.

</intent-contract>

## Code Map

- `spikes/commutepeek-feasibility/main.swift`: existing working geocode/ETA CLI probe, preserve it; reuse ideas rather than making it an app entrypoint.
- `spikes/commutepeek-feasibility/WidgetCompileCheck.swift`: standalone compile fixture, preserve and exclude from app targets.
- `spikes/commutepeek-feasibility/native/`: new isolated Xcode project, shared model/store, menu bar host, WidgetKit extension, build/check scripts and README.
- `_bmad-output/prototype-plan-commutepeek-feasibility/technical-readiness.md`: previous tool findings. Xcode is now `/Applications/Xcode.app` 27.2 (27B52), first-launch check exits 0. Global developer directory still CLT. No VCS. Previously zero valid signing identities.

## Tasks & Acceptance

**Execution:**
- [x] `spikes/commutepeek-feasibility/native/` — create minimal reproducible Xcode host/embedded-widget project without external generator dependency.
- [x] Shared Swift model/store — latest snapshot via App Group with explicit unavailable-container error, expiry, atomic replacement and deterministic fixture checks.
- [x] Host source — native menu bar/window with car/transit, single refresh owner, no overlapping requests, five-minute awake refresh request, data age, refresh/quit controls, fixed-origin Maps handoff and explicit location fallback behavior. A current-location path may remain untested if permission is unavailable; do not prompt silently for new permission.
- [x] Widget source — reads the same snapshot, never makes route queries, displays age/availability, requests system refresh, and includes Maps/app handoff.
- [x] README and runtime findings — exact commands, signing and App Group assumptions, reproducible artifact path, observed versus pending checks.

**Acceptance Criteria:**
- WHEN built with the installed Xcode SDK, the project shall produce a host app containing its WidgetKit extension, or record the exact build/signing blocker after fixing code errors.
- WHEN a result is expired or unavailable, the shared display model shall distinguish it from a current estimate.
- WHEN the shared group is inaccessible, the store shall report that condition rather than claim successful sharing.
- WHEN a Maps link is generated, the link shall preserve fixed origin, destination and selected transport mode.
- WHEN five fixture entries are loaded, the shared model shall retain each entry's identity and mode.
- WHEN runtime hosting is unavailable, the findings shall leave widget rendering, refresh lag and cross-process sharing explicitly unverified.

## Implementation Notes

## Plan Change Log

## Review Triage Log

### 2026-12-11 — Review pass
- verdicts: 2 findings — high 0, medium 2, low 0, false 0, maybe-false 0
- findings:
  - `[medium]` `[patch]` Maps handoff followed editable fields, not displayed result — verified from Host.swift; refresh now captures both strings before await and retains only in-memory resultEndpoints. Loaded snapshots have no fabricated link. Compiled successfully after fix.
  - `[medium]` `[patch]` Geocoding throttling escaped the request-stop flag — verified outer catch omitted classification; it now recognizes MapKit loadingThrottled and stops future requests, preserving unavailable/error output. Compiled successfully after fix.

## Design Notes

Use a small plain Xcode project and native frameworks only. Signing may be ad hoc for build exploration; do not imply this proves App Group access or widget registration. Prefer a separate deterministic self-check of store/model/link semantics to tests mirroring view code. A standard app window for diagnostics alongside the menu item is acceptable for this disposable probe.

## Verification

- Run the native README's exact Xcode build command with DerivedData in `/tmp/commuter-stage-b`, using DEVELOPER_DIR for Xcode 27.2. Do not suppress real code/build failures as signing issues.
- Run the self-check command from the README for expiry/unavailable transitions, snapshot replacement, inaccessible group, Maps link parameters and five-entry fixture capacity.
- Inspect the generated app and embedded extension bundles. If permitted, attempt a bounded host runtime check and read its diagnostic output. No OS permission/account changes.
- Report rendered UI only if observed through authorized computer-use tools. If unavailable, deliver buildable artifacts and exact manual steps rather than asserting visual success. Stop any diagnostic process before returning.

## Execution evidence

Implemented sources and reproducible scripts under `spikes/commutepeek-feasibility/native/`. See `prototype-plan-commutepeek-feasibility/native-stage-b-findings.md` for distinct unsigned-build, fixture, ad-hoc runtime and unverified hosted-widget evidence. Execution remains partial for runtime acceptance; no signing/profile/account changes were made.

## Auto Run Result

Status: built

Summary: implemented a disposable native host/menu and embedded WidgetKit extension, shared latest-result model/store, map links, reproducible build and deterministic self-check. This status refers to implementation and unsigned compilation, not a fully validated desktop integration.

Files: native/CommutePeekSpike.xcodeproj and plists/entitlements define targets and embedding; Shared.swift defines snapshot/store/link semantics; Host.swift owns route requests and menu/window; Widget.swift reads snapshots; SelfCheck.swift and check.sh verify fixture semantics; build.sh selects Xcode per process; README.md documents commands. Native files are under spikes/commutepeek-feasibility/. Findings are in [native-stage-b-findings.md](prototype-plan-commutepeek-feasibility/native-stage-b-findings.md). Technical readiness and feasibility plan outcomes updated.

Verification: parent repeated check.sh (pass) and unsigned build (BUILD SUCCEEDED). Parent confirmed host and embedded extension executables exist and inspected the added-file diff at /tmp/commuter-native-stage-b-review.diff. Standard signing build reports missing provisioning profiles for both targets; fresh security identity check reports zero valid identities. Actual standalone App Group lookup unavailable. Ad-hoc diagnostic aborted SIGABRT; exact cause unknown. No hosted UI success asserted. No processes remain running and no VCS exists.

Review: two medium patches, zero high/low patches, zero deferred/rejected findings. Follow-up review recommended: true per workflow threshold. Specific unverified risk: endpoint binding while editing/in-flight and throttle-stop behavior have code inspection/build evidence but no hosted runtime evidence; verify them after signing setup alongside actual App Group sharing.

Residual risks: signing/provisioning and App Group authorization are not configured. Desktop rendering, shared cross-process data, Maps/companion handoff, refresh timing, sleep/wake, location permissions and offline UI remain unverified. Current-location support is explicitly absent in this fixed-origin spike. Legal question remains deferred as authorized. No accounts/identities/security settings were changed.

## User-authorized signing follow-up

The user explicitly approved automatic signing for both targets and the disclosed reset of Code Sign Identity/Provisioning Profile settings, overriding the original no-identity-creation boundary for this setup only. User personally confirmed the keychain prompts. No paid membership is permitted.

Both targets now use the same actual Personal Team with automatic signing. The original group.-prefixed group was absent from managed-profile entitlements and denied writes. Replaced that identifier consistently in Shared.swift and both entitlement files with the actual team-prefixed macOS identifier. Apple's documented non-provisioned macOS group path is used; sandbox protection remains on. Signed build and deterministic self-check pass. Actual host write and WidgetKit Simulator read/render of matching snapshots were observed. One timer-triggered five-minute host refresh was observed; simulator Reload then read the updated snapshot. Both Maps mode handoffs preserved endpoints and mode in the actual Maps UI. Host and widget debugger were stopped afterward.

Runtime signing/sharing risk from the original result is resolved for this Mac and Personal Team. Desktop placement, autonomous widget timing, current-location behavior, longer reliability and the second personal destination remain open. See updated findings. No source changes beyond signing configuration and the consistent group identifier were needed in this follow-up.

## Bounded desktop follow-up

Added explicit synthetic stale/unavailable diagnostic writes and a read-only snapshot diagnostic to Host.swift. CLI writers wait for a WidgetKit configuration-query response with a ten-second timeout; this is not a render acknowledgement. Signed builds and deterministic self-check pass. Independent inspections of both small changes returned no findings.

The user added the desktop widget and supplied two scoped screenshots. The live Xcode host's real-data update, real geocoding error and final recovery automatically propagated to the actual desktop widget according to explicit user confirmations. Both CommutePeek host copies and simulator are stopped after restoring genuine values. See [desktop verification](prototype-plan-commutepeek-feasibility/desktop-verification.md). Exact scheduling, fresh-to-stale transition without a later timeline render, real offline and sleep/wake remain open. No settings/protection change or paid membership was used.
