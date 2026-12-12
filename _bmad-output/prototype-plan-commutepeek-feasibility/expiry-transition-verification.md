---
title: CommutePeek — automatic expiry transition and recovery
date: 2026-12-12
status: complete
---

# Automatic expiry transition and recovery

User authorized a direct real-desktop test with the host stopped, followed by recovery to genuine estimates. No paid membership or system/network/power change is included.

The host diagnostic now accepts `--fixture-aging`: two clearly labelled synthetic entries, requested eight minutes earlier, with a 30-minute estimate. This preserves the existing ten-minute stale threshold and gives a two-minute observation window. It changes test instrumentation only, not the widget's timeline or stale logic.

The signed build used the same Xcode DerivedData path as the desktop extension. The diagnostic confirmed one configured CommutePeek widget and exited. Computer-use inventory then confirmed both CommutePeekSpike and WidgetKit Simulator not running. No manual Reload is used during the aging observation.

All times below are Europe/Berlin on 12 December unless noted.

| Event | Time / observation |
|---|---|
| Fixture written | 00:02:28. Printed expiry boundary 23:04:28 UTC on 11 December, equivalent to 00:04:28 local. |
| Fresh baseline directly read from actual desktop widget | Both `SYNTHETIC aging test` entries displayed `30 min incl. waiting`, age 8 min 7 sec. |
| Expiry threshold | Stale condition is strictly greater than 600 seconds. |

Initial code inspection: the widget creates one timeline entry and requests another timeline after 300 seconds. Its stale label is evaluated at that entry's date, whereas the relative-age text advances independently. Whether the desktop changes the label near the age boundary must be established by the timed observations, not inferred from the advancing age text.

Recovery to genuine route data was performed after the aging observation; see final results below.

## First timed observations

- At age 9 min 46 sec, both entries still displayed the valid 30-minute estimate, as expected.
- At age 10 min 18 sec, both entries still displayed the same estimate, despite the strictly-greater-than-ten-minute stale condition.
- The isolated widget screenshot at age 10 min 25 sec confirmed that the relative age advanced while the estimate label remained unchanged. No producer or manual reload was running.

The original timeline requests another load after approximately 00:07:28, five minutes after the fixture's initial timeline. Continue observing that point to distinguish late automatic reevaluation from a permanently unchanged display.

## Original implementation result

**Automatic expiry: delayed. Recovery: demonstrated.** The actual desktop widget changed state with both the host and simulator stopped, but did not change near the configured ten-minute data age.

| Data age / event | Direct desktop observation |
|---|---|
| 9 min 46 sec | Both synthetic entries still show 30 min. |
| 10 min 18 sec, screenshot at 10 min 25 sec | Both still show 30 min; relative age advances. |
| 12 min 0 sec | Both still show 30 min. |
| 13 min 21 sec | Both now show `Stale — refresh required`, without any host or manual reload. |
| Later screenshot, 13 min 37 sec | Confirms stale text for both entries. |
| Host restarted and real route refreshed around 00:08 | Host displays genuine results and replaces the snapshot. Actual desktop widget shows matching real labels, timestamp and estimates at about five seconds data age. |

Sampling bounds the status transition to after age 12:00 and by age 13:21: roughly two to three minutes twenty-one seconds after the ten-minute threshold in this one trial. This is not a continuous or statistical latency measurement. The timing is consistent with the existing five-minute timeline reload request rather than a preplanned expiry entry; it does not isolate additional system scheduling effects.

The host was launched from the same Xcode DerivedData app used by the desktop extension. The correct home and K15t endpoints were supplied again because this throwaway host does not persist addresses. The restored desktop result contained genuine estimates (approximately 42 minutes car, 195 minutes transit at the late-night request), no synthetic labels or failure state. Both entries' timestamps matched the host. These are transient test observations, not current travel advice or accuracy validation.

The host was then quit. Final app inventory confirmed CommutePeekSpike and WidgetKit Simulator not running. The actual desktop widget remains with the latest real snapshot, so no route-producing test process remains active. No network, power, security, account-membership or system-clock changes were made.

## Original diagnosis and correction

The current Widget.swift publishes a single timeline entry, and `display(at: entry.date)` evaluates staleness at that fixed date. Relative age is independently dynamic. This combination explains why advancing age alone does not force the status text to reevaluate.

Before relying on the ten-minute rule, add future timeline entries for each relevant expiry boundary and verify the same test again. Apple's [TimelineProvider documentation](https://developer.apple.com/documentation/widgetkit/timelineprovider/) supports future entries for known state changes. Apple also cautions that [an entry's display time is not exact](https://developer.apple.com/documentation/widgetkit/timeline/init(entries:policy:)). Therefore a future-entry implementation would still need measured desktop validation, rather than a claim of second-precise guarantees.

No production expiry/timeline logic was changed in this test. Only the labelled `--fixture-aging` instrumentation was added and compiled; the observed delay is the original behavior. A later fix must preserve atomic snapshots, honest data age, single-producer requests, and the free Personal Team constraint.

## Corrected timeline: desktop repeat

The correction now supplies the current entry plus sorted, unique future entries at each valid estimate's request time + 601 seconds. The five-minute reload request remains. Failed, missing-arrival and already-expired estimates do not create future transitions. Boundary, staggered-expiry and deduplication self-checks pass; the signed desktop-path build succeeds.

An initial repeat at 00:14:31 was excluded: process inspection showed the widget extension had been resident since 00:02:05, before the corrected build. Only that verified CommutePeekWidget process was terminated; the system widget host was untouched. The subsequent extension started at 00:18:22 from the intended Xcode DerivedData path. A new aging fixture was used and its writer exited; no producer or simulator was used to drive the transition.

| Observation in corrected repeat | Actual desktop output |
|---|---|
| Age 9:51 | Both synthetic entries show 30 min. |
| Age 10:06 | Both show `Stale — refresh required`, without a manual refresh. |
| Normal host recovery, around 00:20 | Genuine Home → K15t values: car 42 min, transit 183 min. Desktop matches the host and new timestamp at ages 5/4 seconds. |
| After recovery | Host quit; app inventory confirms CommutePeekSpike and WidgetKit Simulator not running. |

This single sampled repeat establishes automatic stale rendering by age 10:06, rather than only after 12:00–13:21 as in the original trial. It does not measure the exact transition second or establish a universal latency guarantee. The scheduled expiry entry is at age 10:01; macOS still controls display timing. Real values are restored, and no synthetic fixture or route polling host was left active. Current-location permissions, genuine offline behavior and sleep/wake remain untested.
