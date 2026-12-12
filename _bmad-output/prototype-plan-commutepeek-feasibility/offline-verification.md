---
title: Real network outage verification
date: 2026-12-12
status: outage-and-automatic-recovery-demonstrated
---

# Real offline test

Prepared fixed home origins for car and transit, destination K15t. Live host and actual desktop baseline at11:59 Europe/Berlin: car52min, transit116min incl waiting, Leave at12:45; desktop ages8/6sec. Host remains running/configured. No network settings changed by agent. User can follow on a second device.

User procedure: disconnect test Mac from all active Internet paths (not merely one path if Ethernet/VPN/tethering remains); click Refresh once. Observe host and CommutePeek widget for up to2minutes, record exact error or whether values stay unchanged. Do not equate no Internet claim with a confirmed MapKit failure: cached success or hanging request are valid findings. Reconnect after observations; do not click Refresh after reconnection so timer-only recovery can be measured. Report network return time, offline output and any request timestamp change. No unrelated screenshots needed.

No real outage result yet. If control connection to Mac is lost, second-device user observations are evidence distinct from direct agent inspection. Recovery must restore genuine data and quit host.


## Observed outage and recovery

User performed network disconnect/reconnect and reported MKErrorDomain(4) during the outage. After return, agent directly observed both actual desktop entries unavailable with MKErrorDomain(4), age2:29. Host confirmed same real error and request time12:00 Europe/Berlin; transit departure and arrows absent. No synthetic fixtures used. Network isolation itself was user-controlled/reported, not independently instrumented; error4 alone is not unique proof of network loss.

Agent made no manual Refresh after reconnect. Subsequent desktop sample at error age3:40 remained unavailable. User then reported automatic refresh. Direct desktop read confirmed genuine car52min, transit111min incl waiting, Leave at12:45 at ages27/26seconds. Host matched both values with new12:04 timestamps. Thus next automatic refresh restored real values on both surfaces without restart or manual action. Exact reconnect time/recovery latency was not measured, and the successful sample does not establish a general availability guarantee. Failure-to-new-request interval approximately four minutes by displayed minute timestamps.

Host then quit; app inventory confirmed CommutePeekSpike and WidgetKit Simulator not running. Genuine latest snapshot left intact. No network/security/permission changes by agent. Host's single-producer retry timer recovered in this trial; no new code was needed. Error message remains technical spike text, not final product UX.
