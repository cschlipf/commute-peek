---
title: Current-location feasibility verification
date: 2026-12-12
status: allowed-denied-recovery-demonstrated
---

# Current-location feasibility

User authorized continuing with current-location support. This extends the disposable spike; arbitrary saved destinations remain out of scope. Two existing car/transit entries get independent optional origins toward the same destination. A blank origin uses current location; fixed origin must not depend on location availability.

## Documented API basis

Apple documents requestLocation as a one-time request which stops location services after the result/error and supports explicit cancellation via stopUpdatingLocation. macOS requires NSLocationUsageDescription; requestWhenInUseAuthorization also documents its when-in-use purpose key, so host metadata includes both purpose descriptions. The sandbox location entitlement belongs only to the host. A usage description and signed entitlement do not prove actual permission, fix acquisition or routing.

- https://developer.apple.com/documentation/corelocation/cllocationmanager/requestlocation().md
- https://developer.apple.com/documentation/bundleresources/information-property-list/nslocationusagedescription.md
- https://developer.apple.com/documentation/corelocation/cllocationmanager/requestwheninuseauthorization().md
- https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.security.personal-information.location.md

## Provisional spike policies

One fix per refresh when any origin blank; no startup/automatic unknown-authorization prompt, no continuous tracking, no Always authorization. Fix max age120seconds, future tolerance5seconds, max horizontal error1000meters; bounded20second wait. Trend resets after movement>250meters from an in-memory anchor. These are engineering test assumptions, not product-approved service levels.

No private coordinates or addresses should be logged/persisted. Captured Maps origin stays in host memory only and must refer to the fix used for that estimate. Shared latest snapshot remains endpoint-free. Legal/display/cache assessment remains deferred, paid membership excluded.

## Verification

Pending implementation, deterministic tests, independent review and signed build. Parent will first verify fixed-origin regression without any location request. Real allowed/denied/system-disabled trials require user-controlled OS interaction; synthetic policy tests must not be reported as OS permission evidence.


## Implementation / verification result

One-shot host adapter and per-mode fixed/blank origin support implemented. Host-only usage/entitlement metadata; widget has no added access. Deterministic checks passed independently: invalid/stale/future/inaccurate fixes, fixed bypass with zero locate calls, mixed failure selection, exactly one fix for two blank origins, unknown/no-auto-prompt policy, captured handoff, completion guard, movement/origin reset; previous trend/store/departure checks also pass. These are policy/injection checks, not proof of actual OS permission or fix availability.

Quick independent review found two medium issues: fix aging between selection and ETA, and arrow reset not propagating to widget. Both corrected and follow-up inspection returned No findings. Final check.sh and signed existing-path build passed. Existing Swift5 delegate actor-conformance warning remains; Swift6 mode is not supported/validated by this spike. No system or permission settings changed.

Fixed-origin live regression around11:52 Europe/Berlin: both origins explicitly home, destination K15t. Host and actual desktop showed car52min, transit123min including waiting, Leave at12:45; desktop ages7/6sec. Fixed-origin Maps link parameters matched both modes. No location prompt appeared. Host quit afterward.

After final patched build, launched a fresh host and prepared mixed inputs: car fixed home, transit blank=current location, destination K15t. No Refresh clicked. New process timer remains unconfigured, so no route requests/permission requests are active. Existing shared real snapshot left unchanged. This host is intentionally open awaiting user action, not an unattended polling test.

Next user step: click Refresh in CommutePeek diagnostics and decide native location access prompt; report allowed/denied/no prompt. User must act promptly because the one-shot wait is bounded20sec; if delayed, click Refresh again after decision. Actual allowed/current route, denied isolation, location-disabled and movement remain unverified until separately observed. User need not share private coordinates or screenshots.


## Allowed live path — 12 December, 11:54 Europe/Berlin

User reported granting native location permission. Direct host observation showed car fixed origin populated, transit origin blank, and new real results at11:54. Car52min retained the explicit fixed origin in its Maps handoff. Transit121min incl waiting with Leave at12:44 had a coordinate-based captured origin in its Maps handoff. Coordinates were inspected transiently through the app UI and are deliberately not copied into this report. This demonstrates that the live blank-origin path received a usable fix and used it for an actual MapKit transit response; user permission alone would not have established that.

Actual desktop widget automatically matched both results and transit departure at ages24/23seconds. No additional manual Refresh was triggered by the agent. Host then quit; inventory confirmed CommutePeekSpike and WidgetKit Simulator not running. Genuine latest snapshot left intact. Permission was granted by user, not by automation. Runtime host had no ongoing service after process termination.

Allowed current-location routing and fixed-origin coexistence are demonstrated in one run. Real permission-denied/restricted, Location Services disabled, timeout and physical movement remain untested; pure/injected checks cover their selection/validation logic only. A real network outage remains separate. Current-coordinate Maps handoff URL was verified in the host, but opening that new coordinate-based Maps route was not separately exercised in this run.


## Denied-path preparation

User requested continuation. Fresh host launched, car fixed home/transit blank/destination K15t prepared; no Refresh clicked and automatic timer remains unconfigured. User is asked to disable location access only for CommutePeekSpike in macOS Privacy & Security → Location Services, then report back. No permission setting changed by agent. Next agent action after confirmation: Refresh, directly verify fixed car works and blank-origin transit becomes actionable unavailable on host/desktop, then ask user to re-enable CommutePeekSpike and verify recovery. Denied result remains pending.


## Denied live path — 12 December, 11:57 Europe/Berlin

User reported disabling location access only for CommutePeekSpike. Agent triggered one normal Refresh in the prepared host (car fixed home, transit origin blank). Host returned genuine car52min and actionable transit unavailable: Set an origin or enable location access. Transit Maps link, departure and trend were absent; fixed car Maps origin remained correct. Actual desktop automatically matched at ages5/4sec. This demonstrates fixed-origin independence and denial handling in this run; no synthetic location fault used. User's setting action was not independently inspected in System Settings, but its observed app behavior matches denied access.

Host remains open for re-enable/recovery verification; normal timer is configured. User asked to re-enable CommutePeekSpike only. No settings changed by agent. Recovery still pending.


## Re-enabled live recovery — 12 December, 11:58 Europe/Berlin

User reported re-enabling CommutePeekSpike location access. Host still showed preceding unavailable transit state before the agent clicked Refresh. One normal Refresh, without relaunch, obtained real car52min and location-based transit117min incl waiting / Leave at12:44 with new11:58 timestamps. Captured transit handoff again contained the resolved coordinate origin; coordinates deliberately not copied to this report. Actual desktop matched at ages7/6sec. No arrow was fabricated during comparison warmup after failure reset.

This demonstrates recovery on the next explicit refresh without restarting the app. It does NOT prove immediate permission-change-triggered or timer-only recovery; the existing five-minute timer was not awaited. Host was then quit and inventory confirmed host and WidgetKit Simulator not running. User restored permission; no OS settings changed by agent. Genuine latest snapshot left intact. Actual global-location-services-disabled, timeout, movement and network outage remain untested.
