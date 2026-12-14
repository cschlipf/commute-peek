---
title: Robust recent travel-time trend
created: 2026-12-14
status: built
baseline_revision: e18005b871c7dc2ab949a897d4942b0d210a195b
route: oneshot
route_source: auto
risk: low
review: quick
review_source: pinned
lenses_ran: [quick]
context:
  - _bmad-output/research-travel-time-trends/research-travel-time-trends.md
---

<frozen-after-approval reason="User requested implementation of the recommended algorithm">

## Intent

Replace latest-versus-average comparison with the researched rolling Theil–Sen slope, so gradual changes can produce arrows without isolated spikes doing so. Use current plus five prior unrounded comparable durations and actual timestamps. Multiply the median pair slope by the observed span. Classify above/below max(120 seconds, 5% median duration), equality stable. Require at least 1200 seconds of observed span; insufficient evidence yields no arrow. Preserve existing stale/failure/gap/basis/origin resets and five-prior in-memory retention. No forecasts, provider changes, persistent history, new dependencies or installation.

Success: six five-minute samples 40,40.5,41,41.5,42,42.5 minutes yield increasing; their reverse yields decreasing; isolated latest spike on an otherwise constant window yields stable. Rapid manual samples yield no arrow. Menu/widget help accurately describes the observed trend.

</frozen-after-approval>

## Implementation Notes

Oneshot: one small calculation plus semantic text, tests and synchronized documentation. Existing dirty brief has an unrelated translation-backlog addition; preserve and exclude that hunk from the change commit. Existing untracked UX research remains untouched. User's instruction authorizes implementing the just-researched algorithm with these surrounding working documents retained.

Modify EstimatePolicy.swift, policy/producer/presentation tests and GlancePresentation.swift. Update the brief and sharing contract to reflect the user-approved replacement; preserve prior notes and unrelated work. Stage only this change. No ticket status edits. No app relaunch/install authorized or needed.

## Verification

- DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test --filter EstimatePolicyTests
- DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test --filter EstimateProducerTests
- DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test --filter GlancePresentationTests
- DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test (shared model/presentation regression)
- Quick independent diff review; git diff --check.

Implemented median pair slopes over six points with the proposed 20-minute minimum span. Preserved all reset checks and the five-prior buffer. Added gradual/noise/spike/reversal, unrounded absolute/relative boundary and irregular-time tests plus producer-to-snapshot/failure-recovery coverage. Updated shared help text and product documents. No installed app changes.

## Review Triage Log

- medium / patch: reviewer found stable help text claimed “stayed about the same” despite deliberate spike rejection. Changed it to “No clear overall travel-time trend” and updated the presentation assertions. This keeps the arrow from claiming equal durations.

## Verification Result

- Policy tests: 9 passed; producer tests: 6 passed; presentation tests: 11 passed.
- Full Swift test suite passed after review patch, including existing model/app tests and Swift Testing checks. Log: /private/tmp/commutepeek-theil-sen-tests.log.
- Native app and WidgetKit extension compiled successfully with signing disabled in isolated temporary build directories. Log: /private/tmp/commutepeek-theil-sen-build.log. Compile validation is not an installed-app runtime check.
- git diff --check passed. Quick review's one finding patched; nothing deferred.
- Existing translation backlog edit and UX-review artifacts preserved and excluded from commit. App not installed/relaunched; no live Apple requests added.
