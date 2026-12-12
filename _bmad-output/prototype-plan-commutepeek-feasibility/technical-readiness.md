---
title: CommutePeek — native widget technical readiness
status: partial
date: 2026-12-11
---

# Native widget technical readiness

> **Latest state:** A free Personal Team is now configured and user-authorized automatic signing succeeds. The signed host writes real estimates to a team-prefixed macOS App Group; the extension reads and renders them in WidgetKit Simulator. No paid membership is permitted or needed for these observed checks. A later real desktop test confirms placement and automatic normal-host data/error/recovery propagation; exact timing and network/sleep tests remain open. See [desktop verification](desktop-verification.md). See [Stage B findings](native-stage-b-findings.md). Earlier tooling/signing observations below are historical.

The user requested that the recorded legal/display/cache uncertainty be deferred while technical feasibility proceeds. No legal exception is asserted. The [terms findings](apple-only-stage-a-findings.md#targeted-terms-check--2026-12-11) remain available for later work.

| Check | Observed result |
|---|---|
| MapKit ETA | Already verified for car and transit on the selected commute; no new API calls in this check. |
| WidgetKit and SwiftUI | A minimal timeline/provider/view fixture compiled and linked successfully against the installed macOS SDK. |
| Artifact | `/tmp/commuter-widget-check.dylib`: Mach-O 64-bit arm64 dynamic library. This is not an installable widget extension. |
| Xcode build tooling | `xcrun --find xcodebuild` failed. Selected developer directory contains Command Line Tools; `/Applications` contains no Xcode app. No complete Xcode installation was identified in these locations. |
| Signing readiness | `security find-identity -v -p codesigning` reported zero valid identities. This does not establish that a paid developer membership is required for this private test. |
| Hosted widget | Not built, registered, installed or rendered. Actual refresh scheduling, App Group sharing, sleep/wake and visual layout remain unverified. |
| Menu bar and Maps handoff | No runtime UI test in this check. Previous Maps computer-use access was unavailable. |

Reproduce the compilation:

```sh
xcrun swiftc -parse-as-library -emit-library spikes/commutepeek-feasibility/WidgetCompileCheck.swift -o /tmp/commuter-widget-check.dylib
file /tmp/commuter-widget-check.dylib
```

The [source fixture](../../spikes/commutepeek-feasibility/WidgetCompileCheck.swift) is explicitly labelled as a test and contains no ETA data. Its five-minute timeline policy is only a request to the system, not observed refresh behavior. No persistent user state, credentials, permissions or system settings were changed; no tool installation was performed.

**Next practical step:** make a full Xcode installation available and verify its selected SDK/build tooling and local signing setup. Then create a minimal host app with a WidgetKit extension and menu bar surface, share only the latest result, and perform the real desktop refresh/handoff tests. The standard Xcode host/extension build path is unavailable in the currently selected tooling; the compile result does not prove that no alternative manual build path exists.

Technical verdict: **ETA service access and widget source compatibility are demonstrated; full desktop integration remains open.**

## Xcode setup attempt

The user requested continuation. Read-only checks found approximately 136 GiB available on the system volume, Homebrew installed, no `mas` command, and Command Line Tools still selected. Apple's [Xcode resources](https://developer.apple.com/xcode/resources) identify the Mac App Store as an official download route and state that Program membership is not required for the download.

Attempting to access App Store through computer use returned `Computer Use was not approved to use App Store`. No download or installation was started and no license was accepted. Do not treat this as an Xcode installation failure or bypass the app-access restriction using another automation route. The next external step is manual installation of [Xcode from the App Store](https://apps.apple.com/app/xcode/id497799835), followed by first launch and the user's acceptance of any displayed terms or system prompts. After that, recheck native build tools and proceed with the host/widget runtime test.
