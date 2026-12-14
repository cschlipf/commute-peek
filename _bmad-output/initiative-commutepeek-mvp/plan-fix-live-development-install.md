---
title: Stop obsolete CommutePeek processes during development installation
type: bugfix
created: 2026-12-14
status: built
baseline_revision: 3f458d7ca7d8e7fb7e92a9dcd04ddec3bc0c0d07
route: oneshot
route_source: auto
risk: medium
review: quick
review_source: pinned
lenses_ran: [quick]
context: []
---

<frozen-after-approval reason="user authorized fixes without routine approvals">

## Intent

The re-added widget showed a gray placeholder. Two host copies were running from the build and installed paths, and an extension process survived the prior bundle replacement. Stopping the build host and extension restored Small content and its real Maps handoff. The gallery still advertised the previous two-family description although the installed signed binary contains Large.

Make development installation stop only the exact build/installed host and widget executables before replacing the bundle, and register the installed extension explicitly. Increment the shared build number so WidgetKit can discover the changed family metadata. Preserve saved routes, placements and unrelated processes. Success means one installed host, readable native widget content and Small/Medium/Large gallery discovery; record any remaining native limitation honestly.

</frozen-after-approval>

## Implementation Notes

Small native content recovered and opened driving directions Pirolweg 4 to K15t in Maps. Root cause of every placeholder is not established; duplicate hosts and stale gallery metadata are directly observed. Existing unrelated brief/UX changes are excluded. This narrow installation correction uses the user's standing authorization to continue without approval at each step.

## Plan Change Log

## Review Triage Log

Quick independent inspection reported no bugs or unmet implementation intent. Skipped thorough/adversarial lenses for this narrow installer correction. Runtime verification followed separately.

## Verification

- `bash -n scripts/install-app.sh`
- Signed build and staged installation; strict signature validation.
- Native gallery family discovery, widget content and Maps click through CUA. No route changes or global cache reset.

## Results

- `bash -n`, signed build 6, staged installer and installed strict/deep signature validation passed. Only one host process remains, from the installed path. Installer successfully stopped the previous installed host/helper; the duplicate build host had already been stopped during diagnosis.
- Native size menu now lists Small, Medium and Large, with no Edit Widget route chooser. Actual Small displays the first route; Medium displays both saved routes; Large displays a 2 routes header and exactly the two saved rows with unused space below. Inspected native screenshots in the current muted desktop appearance.
- Small click opened Pirolweg 4 → K15t driving directions with an active 48-minute route. Large second-row click changed Maps to Captured current location → K15t, Drive selected, and completed with an active 47-minute route. Medium first-row click changed Maps back to Pirolweg 4 → K15t, Drive selected. No Routes editor appeared during these interactions; no default editor scene exists. This does not claim exhaustive window enumeration or spoken VoiceOver testing.
- Switching sizes briefly produced native placeholder content, then actual content appeared. Restored the existing widget to its original Small size and confirmed actual content. No placements removed or added by this run; saved route order/modes were untouched.
- Full five-route native content, other appearance modes and spoken VoiceOver remain untested; earlier synthetic five-route renders and policy/controller tests are separate evidence. No Swift behavior changed, so the existing 51-test suite was not repeated for this installer/build-number change.
