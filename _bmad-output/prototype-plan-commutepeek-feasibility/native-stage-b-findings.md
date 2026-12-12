---
title: CommutePeek native Stage B findings
date: 2026-12-11
status: partial
---

# Native Stage B findings

> **12 December expiry test:** Eventual automatic desktop expiry and recovery are now observed directly. The stale label appeared only between data age 12:00 and 13:21 despite a ten-minute threshold. See [timed test](expiry-transition-verification.md). This requires a timeline correction before relying on prompt stale-state display.

> **Desktop follow-up:** The user has now added the actual desktop widget. Normal-host automatic real-data, invalid-input error and recovery propagation were confirmed on the desktop; stale-fixture rendering is documented by user screenshots. Both test copies were quit afterward. See [desktop verification](desktop-verification.md) for precise evidence and remaining timing/network/sleep limits.

> **Prior result:** The user configured a free Personal Team and explicitly approved automatic signing and its build-setting reset for both targets. Signed host execution and host-to-widget shared data are now demonstrated using a real team-prefixed macOS App Group. A paid membership is excluded by user instruction. Earlier failures below are preserved as history.

## Personal Team runtime verification

- Both targets use the same actual Personal Team with automatic Apple Development signing. User confirmed the keychain prompts; the signed command-line build then completed successfully. Initial sandbox-only certificate lookup had been misleading; the authorized build outside that sandbox found the certificate and profiles.
- The first signed run using the old `group.` identifier resolved a container URL but failed to save `latest.json`. Inspection established that the signatures declared the group while the managed profiles contained no App Group entitlement. A returned URL alone therefore did not establish writable sharing.
- Apple's [macOS App Group documentation](https://developer.apple.com/documentation/xcode/accessing-app-group-containers.md) supports a real signing-team prefix without separate App Group provisioning. Updated both entitlement files and the store identifier to `HFK5RUX923.commuter.spike`, matching the verified signing Team ID. Sandbox protection remained enabled.
- Rebuilt successfully with signing. The actual host UI then displayed genuine car and transit estimates and `Shared latest snapshot replaced`. The WidgetKit Simulator, launched with the widget scheme from Xcode, displayed the same values and request timestamp from that shared file. This demonstrates cross-process host write/extension read in the testhost; no fallback directory was used.
- Host refresh occurred once approximately five minutes later without a manual refresh. The simulator still showed the earlier result initially; its Reload control then displayed the new host timestamp and changed transit estimate. This proves rereading the latest snapshot on reload, not guaranteed automatic five-minute desktop refresh.
- Both host Maps links were activated. Apple Maps displayed the supplied fixed origin/destination with Drive selected for the car link and Transit selected for the transit link. Car estimate was comparable near the same time. Transit route options were shown, but no assertion of identical route/ETA or complete bus/U-Bahn/S-Bahn coverage follows.
- The host and Xcode widget debug run were stopped and the simulator quit after the bounded test. No paid enrollment, purchase, global Xcode selection change, or protection weakening occurred.
- Current limitation: no permanently placed desktop widget, timed desktop refresh/lag measurement, long-run reliability, sleep/wake or current-location implementation/permission tests. Two rows still represent one destination in two modes. A second personal destination remains unspecified.


The isolated [native spike](../../spikes/commutepeek-feasibility/native/README.md) contains a plain Xcode project, shared latest-snapshot store/model, SwiftUI window/menu bar host, WidgetKit extension, and reproducible build/self-check scripts. Stage A files were preserved and are excluded from these targets.

## Earlier unsigned/ad-hoc evidence

- Installed Xcode: 27.2 (27B52), selected only through `DEVELOPER_DIR`; global selection unchanged.
- Regular entitled Xcode build failed with exact errors: `"CommutePeekSpike" requires a provisioning profile` and `"CommutePeekWidget" requires a provisioning profile`. Log: `/tmp/commuter-stage-b-build.log`. This was followed by an unsigned build to check actual source compilation, rather than treating uncompiled code as a signing success.
- Unsigned build succeeded for both targets; app contains `Contents/PlugIns/CommutePeekWidget.appex/Contents/MacOS/CommutePeekWidget`. Artifact: `/tmp/commuter-stage-b/Build/Products/Debug/CommuterSpike.app`. Build log: `/tmp/commuter-stage-b-unsigned.log`.
- Standalone deterministic self-check passed: five synthetic identities/modes, expiry, explicit unavailable, replacement of prior snapshot, missing-container error and Maps origin/destination/transport parameters. This uses a temporary fixture directory, removed after execution; app and widget have no fallback directory.
- Separate actual App Group lookup in the standalone process returned `App Group container unavailable; no sharing fallback used`. This proves that process did not obtain the group; it does not prove signed host/extension sharing.
- Both bundles were also signed ad hoc locally with their intended sandbox/App Group entitlements. A bounded direct host diagnostic invocation (`--diagnose-group`) ended with subprocess return code `-6` (SIGABRT), without stdout/stderr. No matching `~/Library/Logs/DiagnosticReports/CommutePeekSpike*` report was available when checked. The exact OS rejection reason therefore remains unknown; entitlement/profile failure is plausible, not established by that exit code.
- No running server or watcher was started. All build/check/diagnostic subprocesses completed. No route service calls were made in Stage B, because the host's sharing guard precedes requests and no configured UI run occurred.

## Implementation and earlier limits

One host producer owns sequential MapKit requests, prevents overlap, requests refresh every five minutes while awake, and stops further requests on throttling. Two labels represent home → K15t in car and transit, not two personal destinations. Addresses are entered at runtime and are not saved. Both strings are captured before geocoding begins and retained only in host memory alongside the displayed result; editing inputs cannot change that result’s Maps handoff. Loaded snapshots have no Maps link until an in-process refresh supplies known endpoints. MapKit throttling during either geocoding or ETA stops further refresh requests until relaunch. Request-to-arrival duration includes initial transit waiting; returned travel duration remains separate. Snapshots contain latest values only, no route geometry or history. Error states and a ten-minute spike expiry are explicit. Atomic file replacement is used.

The widget reads only that snapshot, shows request timestamp/age and availability, and requests five-minute system refresh. It offers companion handoff, where mode-specific fixed-origin Maps links are available. Model tests verify both modes' URL parameters; actual Maps launch/endpoints were not observed. Widget state re-evaluation follows system timeline scheduling, so expiry presentation can itself lag. Ten minutes is a probe assumption, not approved cache policy.

Current location is explicitly unimplemented; fixed addresses are the visible fallback. No location permission was requested. At that earlier stage, signing, shared-container access, widget rendering and Maps handoff remained unverified. The Personal Team section above supersedes those signing/runtime blockers. Actual menu bar interaction, desktop timing/lag, sleep/wake, current-location permission states, offline UI and everyday evaluation remain open. No production settings, account enrollment, identity creation, software installation, protection changes or auto-start installation occurred. Legal/display/cache uncertainty remains deferred by user direction, not resolved.

Apple's [App Group container documentation](https://developer.apple.com/documentation/xcode/accessing-app-group-containers) requires provisioning for the `group.` identifier form. A macOS team-prefixed form still needs a real matching signing team; this spike does not invent one. Ad-hoc signing and successful compilation are not App Group authorization evidence.
