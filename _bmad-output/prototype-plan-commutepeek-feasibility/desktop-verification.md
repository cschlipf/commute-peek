---
title: CommutePeek — real desktop widget verification
date: 2026-12-11
status: complete
---

# Real desktop widget verification

Scope: permanent desktop placement, host termination, stale/unavailable display and recovery, using the free Personal Team. No paid membership, network-settings change or forced system sleep is allowed in this test.

The user added the medium CommutePeekSpike widget to the actual desktop. General Notification Center screenshots/accessibility inspection were rejected by automatic privacy review because unrelated calendar/notification data could be exposed. A user-supplied image of only the CommutePeek widget is used instead.

| Check | Evidence | Result |
|---|---|---|
| Real desktop placement | User reports widget added and supplies a screenshot of that widget. | Pass. |
| Host stopped | Prior bounded host and debugger runs were stopped. Synthetic diagnostic invocations exit immediately and make no route requests. | No continuous producer required for cached display; ordinary running-host recovery still to check. |
| Expired-data display | Signed host writes a labelled synthetic snapshot aged 601 seconds. User image shows both entries as `SYNTHETIC test`, `Stale — refresh required`, age 10 min 15 sec. | Pass for rendering expired data after a widget read. This does not prove that an already-rendered fresh widget independently changes status precisely at expiry. |
| Service-unavailable fixture | At 23:49:36 Europe/Berlin, signed diagnostic writes an unavailable fixture; signed read confirms it. User reports the desktop still shows the earlier state. | CLI-triggered update not demonstrated; do not infer a production failure from this path alone. |
| Actual offline/sleep-wake | No network changes or forced sleep performed. | Untested; fixture output must not be presented as a real outage/recovery test. |

Screenshot: [user-supplied stale widget](desktop-stale-user-screenshot.png). It contains synthetic data only.

## Diagnostic mechanism

The disposable host adds explicit `--fixture-stale`, `--fixture-unavailable`, and read-only `--diagnose-snapshot` modes. Writers use the same authorized App Group and atomic latest-file replacement, label both entries synthetic, request WidgetCenter reload and exit. They do not call MapKit or create a history. Reads print only entry identifiers and interpreted state. Signed build and the existing deterministic self-check passed. A focused independent inspection reported no findings.

The CLI reload request is not a completion acknowledgement from WidgetKit. Actual desktop rendering must be observed separately. Restore genuine results through the normal host refresh after the fixture checks.

## First observed update delay

After the unavailable fixture was written at 23:49:36, the user twice reported the previous stale display. A second supplied screenshot still shows the stale fixture with age 12 min 53 sec. The shared store independently reads as unavailable. This is a real store-versus-render mismatch; the running relative-age text does not establish a fresh data read.

The first diagnostic exited immediately after requesting WidgetKit reload, leaving IPC completion uncertain. The helper now awaits getCurrentConfigurations with a ten-second timeout. At 23:52:36, it rewrote the unavailable fixture and received acknowledgement of one CommutePeekSpike widget configuration. This confirms service contact and matching configured widget, not completed desktop rendering. The reload request remains system-controlled.

Screenshot of delayed content: [second user-supplied image](desktop-delayed-user-screenshot.png).

## Clarified manual refresh and normal-host recovery

The user clarified that the manual Refresh was in the CommutePeek diagnostic window, not directly on the desktop widget or in WidgetKit Simulator. It therefore is not evidence that a manual desktop-widget reload picked up the unavailable fixture.

Computer-use app selection exposed two registered copies with the same bundle identifier (Xcode DerivedData and /tmp). For the next runtime check, the actual running Xcode DerivedData host was used consistently. The independent effect of duplicate registration versus short-lived CLI reload IPC versus WidgetKit scheduling was not isolated; do not assign a single root cause.

Around 23:54, the running Xcode host was given the real endpoints and refreshed successfully. The user confirmed that the real desktop widget automatically adopted the genuine values and new timestamp without a dialog reload. This establishes normal-host recovery and an actual desktop update in this bounded observation; exact latency was not instrumented.

Around 23:56, an intentionally invalid synthetic origin was submitted through that same live host. Native geocoding returned MKErrorDomain code 4. Both host entries became unavailable, replacing the prior estimate. This tests a real provider error from invalid input, not a network outage. The subsequent observations below establish desktop propagation and final restoration.

## Final desktop observations

- User confirmed that the real desktop widget automatically displayed the actual MKErrorDomain code 4 failure for both entries, replacing genuine minute values. No manual dialog reload was needed for this normal-host path.
- Around 23:57, the correct home origin was restored in the same live Xcode host. Both modes returned usable estimates, the shared snapshot was replaced, and the user confirmed that the actual desktop widget again showed genuine values and a new timestamp.
- The Xcode host and the second /tmp test copy were both quit after restoration. Final computer-use inventory lists CommutePeekSpike as not running and WidgetKit Simulator as not running. The widget is intentionally left on the user's desktop with the latest real snapshot; no route-producing test process remains running.
- Two code-only diagnostic additions were independently inspected with no findings, and signed builds succeeded. Existing deterministic fixture checks still pass.

**Bounded verdict:** Real desktop placement, normal-host automatic snapshot propagation, explicit expired-data rendering, genuine invalid-input error propagation, and recovery to real data are demonstrated. This is a feasibility result, not a long-term reliability or five-minute scheduling guarantee.

**Remaining technical limits:** Exact refresh latency was not instrumented. The failed/late short-lived CLI reload remains confounded by process lifetime, system scheduling and two registered app copies. For reproducible subsequent tests, use one actual host/build path. The current widget evaluates availability/staleness at its timeline entry date, while relative age can advance independently; a fresh-to-stale transition at exactly the expiry boundary without another timeline render is not proven. Actual network outage, sleep/wake, current-location behavior and everyday use remain untested. No Wi-Fi/VPN/power/security setting was changed.

## Automatic fresh-to-stale follow-up (12 December)

A [direct timed desktop test](expiry-transition-verification.md) now establishes the previously open transition: the host was stopped; status remained fresh at 12 minutes data age and was stale by 13 minutes 21 seconds. Recovery to genuine host/desktop data was observed at approximately five seconds data age. This supersedes “not proven” for eventual autonomous expiry, but shows a significant delay relative to the configured ten-minute threshold. No timeline behavior was fixed during that experiment. Exact scheduling and broader reliability remain open.
