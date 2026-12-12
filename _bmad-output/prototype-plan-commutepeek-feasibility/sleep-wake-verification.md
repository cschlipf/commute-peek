---
title: CommutePeek — desktop sleep and wake verification
date: 2026-12-12
status: complete
---

# Desktop sleep / wake test

## Scheduled preparation

The scheduled continuation ran at approximately 04:40 Europe/Berlin on 12 December. The account usage tool confirmed the natural five-hour reset: primary window usedPercent 0, ordinaryUsageAllowed true. No reset credit was redeemed and nothing purchased.

The preceding expiry-transition verification and current Host.swift were inspected. The host refreshes every 300 seconds while awake; no explicit wake handler was found. Whether its timer and WidgetKit recover correctly after actual sleep remains unverified.

No sleep command, power/network/security setting change, synthetic snapshot write, or new polling host was started in this preparation. The prior genuine cached snapshot was left untouched. A current fresh desktop baseline and an actual user-controlled sleep cycle are still required; this is not a passed runtime test.

## Smallest test procedure

1. When the user is present, launch the same Xcode DerivedData host used by the installed widget. Enter the already authorized fixed home and K15t endpoints, refresh, and read the actual CommutePeek desktop widget. Record request timestamps, values and observation time. Keep the host running for this test.
2. Ask the user to put the Mac into actual system sleep via the Apple menu, leave it asleep for at least 12 minutes, then wake and unlock it. Do not equate display sleep or screen locking with system sleep. Do not alter power settings or synthesize the sleep action.
3. Immediately after the user reports waking, inspect only the CommutePeek widget and record stale/fresh state and request timestamp. Before clicking Refresh, observe automatic recovery for up to one normal five-minute host interval plus a separately recorded widget-render allowance. Read the host only if needed to distinguish producer delay from widget delay. Do not infer the immediate wake state if observation was late.
4. Confirm a genuinely newer request timestamp propagated to the desktop without a manual refresh. If it does not, record the failure and only then manually refresh to restore genuine values. Quit the test host afterward and verify it stopped.
5. Report observed sleep/wake times, first observation delay, stale handling and automatic recovery separately. One trial cannot establish a universal timing guarantee. If actual sleep or early observation cannot be verified, explicitly mark that portion inconclusive.

## Constraints and result

Free Personal Team only; legal assessment remains deferred. No paid membership, new permissions, network changes or history retention. No runtime sleep/wake result yet. The one-time reset automation is removed after this preparation; continuation requires the user's presence for the manual sleep cycle.

## Live trial baseline — 12 December, 10:26 Europe/Berlin

User reported ready. Launched the existing Xcode DerivedData host and refreshed the authorized fixed route. Host and actual desktop widget both show request time 10:26, car 46 minutes and transit 90 minutes. Desktop observation ages were 7 and 6 seconds. No synthetic data used. Host remains running intentionally for the sleep/wake timer test. User is asked to use Apple menu → Sleep for at least 12 minutes, then wake/unlock and report immediately without pressing Refresh. Sleep/wake and automatic recovery remain pending.

## Observed sleep/wake result

**Passed in this single trial: stale display after actual sleep and automatic recovery with the host running.** No manual Refresh or host relaunch was used between baseline and recovery.

Read-only power-event inspection confirmed Software Sleep at 10:26:54 and user-activity Wake from Deep Idle at 10:41:03 Europe/Berlin on 12 December (14 minutes 9 seconds elapsed). Several brief system maintenance DarkWake events occurred in between; this was not uninterrupted deep sleep. No power settings were changed.

The first desktop read after the user's wake report showed both genuine 10:26 estimates as `Stale — refresh required`, age 15:18. A following clock read was 10:41:27, so the first observation was within about 24 seconds of the logged wake, not at the exact wake instant. The host also still held the old snapshot. Subsequent desktop samples at ages 16:33 and 17:32 remained stale.

The next actual desktop sample showed new request time 10:43, car 48 minutes and transit 72 minutes, ages 40/39 seconds. The host matched both values and timestamp. Thus the producer resumed automatically and the new genuine snapshot reached the desktop without a click. From minute-only request timestamp and displayed ages, the last stale observation was around 10:43:35 and fresh output was observed before the subsequent clock reading at 10:44:57: roughly 2.5–3.9 minutes after the logged wake. These are conservative sampled bounds, not a measured exact latency; automatic recovery occurred inside the planned five-minute observation window.

After confirming recovery, the host was quit. App inventory confirmed both CommutePeekSpike and WidgetKit Simulator not running. The widget was left with genuine values; no synthetic fixture, network change, sleep command, paid membership or new permission was used. The existing timer recovered in this trial; this does not prove immediate wake refresh or recovery under every network/power condition. Real offline behavior and current-location permissions remain untested. Legal assessment remains deferred.
