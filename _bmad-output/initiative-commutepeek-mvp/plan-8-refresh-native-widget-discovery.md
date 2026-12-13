---
title: Refresh native discovery of the unified CommutePeek widget
type: bugfix
ticket: ''
created: 2026-12-13
status: built
baseline_revision: '878579546be61a0ec29e3a335da45cdab0eb542c'
route: full
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
review_loop_iteration: 0
context:
 - AGENTS.md
 - _bmad-output/design-direction-commutepeek/current-mock.md
 - _bmad-output/ux-review-2026-12-13/unified-widget.md
 - _bmad-output/ux-review-2026-12-13/native-widget-picker-verification.md
---

<frozen-after-approval reason="user requested the logged issue fixed and authorized autonomous implementation">

## Intent

Fix GitHub issue 8: the actual native macOS picker still presents old Small-only CommutePeek metadata despite the pending unified Small/Medium implementation. Preserve the user's approved single CommutePeek gallery entry, with Small one route and Medium two independent selections. Success requires actual picker visibility/add/configure/two-slot render evidence, not compiler symbols alone.

## Boundaries & Constraints

Keep existing small kind CommutePeekSmall, RouteIntent.route identity and current saved configuration; retain optional secondRoute/family-aware summary and same shared kind reload. Preserve all earlier error/freshness/selection/accessibility fixes. The existing pending unified-widget edits in README, ProducerController, widget source and current-mock are authorized starting work, not unrelated changes to discard. Preserve the separate brief edit and other Sally review artifacts; do not stage them. Only commit task-owned changes and its new plan.

Do not remove existing user widgets, saved routes or unrelated app registrations, reset system-wide caches, grant permissions or invent acceptance. Adding/configuring a CommutePeek Medium for the requested native acceptance is authorized; leave it usable afterward. Source/configuration may be correct while registration metadata remains old; report uncertainties. No push or remote issue messages/changes. All UI interactions use CUA; CLI bundle registration/build/sign diagnostics are service operations, not alternate UI automation.

## I/O & Edge-Case Matrix

| Scenario | Expected behavior |
|---|---|
| Fresh signed install/update | Host and extension carry one matching incremented build version; canonical installed app is force-registered through Launch Services without touching global caches. |
| Existing small widget | Retained kind/intent/property path; no deletion or silent new route selection. |
| Native gallery | One CommutePeek entry exposes Small and Medium with updated name/description. |
| Medium configuration | First and Second Route are separately available; choose two distinct saved routes, preserve per-slot identities/links. |
| Small configuration/resize | Small exposes first route only; optional second does not erase first selection. |
| Installation failure | Surface signing/registration error, do not claim installed/native acceptance. |

</frozen-after-approval>

## Code Map

- `Sources/CommutePeekWidget/CommutePeekWidget.swift`: pending single kind supports systemSmall/systemMedium and optional second route. Preserve this approved change; inspect extracted App Intents metadata. No redesign needed merely from stale gallery.
- `Sources/CommutePeekApp/ProducerController.swift`: pending reload of single kind is correct.
- `App/Info.plist`, `App/Widget-Info.plist`, `CommutePeek.xcodeproj/project.pbxproj`: both currently hardcode CFBundleVersion 1; add shared CURRENT_PROJECT_VERSION build setting (2 for this metadata update) and expand it in both plists. Verify the built values match. Do not alter app/group identifiers or signing.
- `scripts/install-app.sh`: currently ditto overwrites preserving metadata, verifies signatures, but never refreshes Launch Services registration. After signature verification, force-register canonical installed app with /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f. Its local help explicitly documents force update even unchanged moddate. Do not unregister other paths or add global cache/reset operations.
- `README.md`: existing unified-widget documentation should include build-version/registration update procedure, clearly distinguish code support from observed gallery acceptance. Keep old-medium migration caveat.

## Tasks & Acceptance

- [x] Preserve and verify pending unified widget implementation and its intent compatibility.
- [x] Make matching build version and targeted registration explicit in packaging/install workflow.
- [x] Build/test/sign and inspect generated host/extension version, one widget kind and family-specific intent parameters.
- [x] Coordinator installs/launches and performs native gallery/add/configure/render checks; investigate further if stale presentation persists.

WHEN the gallery is opened after update, it shall expose both supported sizes under CommutePeek. WHEN Medium is configured, it shall support two independent valid route slots. WHEN installation completes, it shall preserve the signed bundle and register that canonical path explicitly.

## Implementation Notes

Native baseline reproduced by coordinator: category contains exactly one Small preview with old CommutePeek Route / One saved route text, no Medium. Existing desktop small has no selected route. PluginKit reports installed and build paths; duplicate paths alone are not proof of cause. Installed bundle version is 1. Registration date precedes latest update; force registration/build version is a bounded recovery hypothesis, not a proven root cause yet.

Risk medium because packaging metadata affects widget discovery and compatibility. User's instruction covers continuing existing authorized dirty unified work; no approval pause. Coordinator owns all installation/native actions; implementer must not install or launch.

## Plan Change Log

## Review Triage Log

Independent quick review reported no actionable findings. It checked retained Small identity, matching bundle versions, targeted signed registration and independent Medium slots.

## Verification

- `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test` — existing tests pass.
- `scripts/build-app.sh`; `codesign --verify --deep --strict build/CommutePeek.app` — signed app/extension build and verify.
- Inspect built host/extension CFBundleVersion equal 2 and generated App Intents metadata for preserved route plus optional secondRoute with family conditional.
- Coordinator: `scripts/install-app.sh`, CUA launch, actual picker Small/Medium, add/configure Medium and observe both slots. Preserve existing widgets/routes. Do not claim completion until observed or report a concrete blocker.

### Implementation progress

- Delegated implementer could not run because its usage allowance was exhausted; coordinator continued implementation directly. No independent review is claimed from that failed agent.
- Targeted force-registration of the existing installed version returned success. The following CUA refresh was inconsistent/delayed, so no recovery outcome is inferred from that step alone.
- Host/extension now share project build 2, and installer force-registers only the signed canonical installed app. Native acceptance remains pending.

### Native result after build 2 and targeted registration

- The actual gallery now contains Small and Medium previews under one CommutePeek heading, same retained kind CommutePeekSmall, with the new unified description. The context menu also exposes both sizes. This was observed through CUA, not inferred from symbols.
- Added Medium through its gallery preview. Initial native Medium showed First Route and Second Route setup prompts. Opened its Edit configuration: two independent fields were exposed. Chose two distinct existing saved routes and Done. Native AX exposed two separate Maps buttons with their own origins/status; screenshot showed both populated rows. No links were activated, no new route was saved and no permission was requested.
- Existing Small was observed with its original first route and one-field configuration; it was not removed, resized or reconfigured. The newly added Medium remains configured and usable. Existing route records and the menu selection were not edited.
- CUA occasionally returned the other widget window or a delayed tree; fresh full AX/screenshot resolved it. No result was claimed from a failed action alone.
- Cause is bounded to stale discovery metadata resolved by the versioned/re-registered update; exact attribution between version bump and registration is not independently established. No unrelated registration, widget or system cache was removed/reset.

### Final verification

- Full Xcode-toolchain `swift test` passed: 43 XCTest and 11 Swift Testing tests, no failures. Signed Xcode host/extension build passed. Installer signature checks and app-specific force-registration returned success; installed host was launched afterward.
- Built and installed host/extension bundle versions all equal 2. Extracted App Intents data contains RouteIntent with preserved optional route and optional secondRoute; Medium summary includes both, default/Small summary only route. Old MediumRouteIntent is absent.
- Native matrix audit: initial old Small-only baseline reproduced; updated native gallery shows both sizes; actual Medium add, two-field configuration and populated two-row rendering observed; existing Small first selection and one-field configuration observed unchanged. Failed installer subprocesses propagate via set -e; original signing guard remains in place.
- Native resize back/forth and legacy standalone Medium migration were not exercised. No automatic cross-kind migration is claimed. These limits do not invalidate observed gallery/add/configure/render acceptance for issue 8. Daily-use acceptance and unrelated verification gaps remain separate.
- No private screenshots or numeric ETA history were saved to Git. No saved routes, existing widgets or global caches were deleted. No push or remote issue edits.
