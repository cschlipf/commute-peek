---
title: CommutePeek — Apple-only Stage A findings
status: conditional
date: 2026-12-11
---

# Apple-only Stage A findings

**Verdict: native car and transit ETA queries work for home → K15t without third-party keys.** Stage A is partially established; representative service coverage, visual comparison, sustained polling and UI behavior remain unverified. Stage B has not started.

## Execution and evidence

Verified macOS 27.2.1 (26B131), Swift 6.4.2, arm64, selected developer directory `/Library/Developer/CommandLineTools`. No full Xcode installation or signing change was required for this command-line test. Project has no Git repository.

Build:

```sh
xcrun swiftc spikes/commutepeek-feasibility/main.swift -o /tmp/commuter-mapkit-probe
```

Run with the user-supplied home and office addresses:

```sh
/tmp/commuter-mapkit-probe 'Pirolweg 4, 71126 Gäufelden, Germany' 'Ostendstraße 110, 70188 Stuttgart, Germany'
```

Both native address queries returned one result matching the supplied house number, street, postcode and municipality. Home coordinates and raw responses were not saved.

Two primary-route runs succeeded, around 22:38–22:39 Europe/Berlin. Each run made two geocoding calls and two ETA calls, sequentially. The second run verified output separating request-to-arrival duration from travel duration. Observed estimates were approximately 44 minutes by car and 83 minutes of transit travel, with around five minutes before transit departure: roughly 88–89 minutes from request to arrival. These are transient test observations, not current ETAs or accuracy measurements. Returned transport identifiers matched car and transit. Both ETA calls completed in under one second in each run.

One deliberate unresolvable-origin request returned `MKErrorDomain`, code 4, at `geocode-origin`, exit 2. It produced no ETA and made no destination/ETA calls. Invoking without address arguments returned usage, exit 64, without network calls.

Total observed calls: **five native geocoding requests, four ETA requests**. No retry loop, sustained polling, raw-response archive, learned baseline or history database was created.

## Checks and limitations

| Check | Result | Evidence / limitation |
|---|---|---|
| Native execution | Pass | Probe compiled and both real runs exited 0. |
| Address resolution | Pass at address level | Both native results matched the supplied addresses. Exact office entrance remains unverified. |
| Car ETA | Pass for selected journey | Actual response returned a usable estimate and car transport type. |
| Transit ETA | Pass for selected journey | Actual response returned a usable estimate and transit transport type. |
| Initial wait | Established for observed responses | Arrival minus request time exceeded travel duration by the interval until suggested departure. Use arrival minus request time for the test's “from now” total; verify behavior across more journeys before treating this as a universal contract. |
| Service types and transfer coverage | Inconclusive | Aggregate ETA has no leg list. Apple Maps UI access was denied by the computer-use tool. No bus/U-Bahn/S-Bahn/transfer coverage claim or speculative supplementary queries were made. |
| Visual Apple Maps comparison | Not performed | App access unavailable; no route equality or ETA accuracy claim. |
| Failure honesty | Partial pass | A real unresolved address produces an explicit error and no invented ETA. Offline, routing-error, stale-result and recovery behavior remain untested. |
| Timeout and throttling | Inspection only | 90-second process limit and MapKit-throttled stop are present; neither condition was forced. No requests deliberately exhausted the service. |
| Five-minute use | Unverified | Two short runs establish no quota or long-term reliability. |

## Documentation and conditions to resolve before UI

Apple's [transit type documentation](https://developer.apple.com/documentation/mapkit/mkdirectionstransporttype/transit.md) explicitly supports transit for ETA calculations only. Do not promise native transit route legs from `MKDirections.calculate`.

The [ETA API](https://developer.apple.com/documentation/mapkit/mkdirections/calculateeta(completionhandler:).md) supports travel-time queries. Its response is not proof of punctuality, cancellation coverage or a historical baseline. The [throttling error documentation](https://developer.apple.com/documentation/mapkit/mkerror/loadingthrottled) confirms that excessive short-interval requests can be limited.

The current [Xcode/SDK agreement, section 2.11 A](https://images.apple.com/legal/sla/docs/xcode.pdf) restricts derived databases and storage to temporary, limited purposes. The current [Developer Program agreement, Attachment 6, sections 2.4–2.5](https://developer.apple.com/support/terms/apple-developer-program-license-agreement/) also contains a corresponding-map display requirement and storage restrictions. These are distinct agreements; the user's applicable accepted terms were not inspected. Before settling a text-only widget/menu design or shared cache, resolve applicability and permitted display/caching. This test is no permission finding, and an Apple Maps handoff is not assumed to satisfy that display clause. No long-term baseline collection is authorized or implemented.

## Recommendation

See the [targeted terms check below](#targeted-terms-check--2026-12-11) before treating display or cache permission as established.

Keep the Apple-only technical direction: the main API feasibility question now has positive live evidence. Before committing to UI implementation, resolve applicable map-display and caching conditions and complete the visual/service-coverage checks when Apple Maps access is available. Stage B remains separate; current location, widget freshness and the second usual destination have not been tested.

Probe: [main.swift](../../spikes/commutepeek-feasibility/main.swift). Build result: [execution record](../plan-apple-mapkit-stage-a.md). Prototype effort is not a production estimate.

## Targeted terms check — 2026-12-11

**Conclusion: no blanket clearance for the proposed text-only UI.** The documents differ; the applicable accepted agreement/version remains unknown. Private use alone does not establish an exception.

| Question | Finding |
|---|---|
| ETA without a map? | [Developer Program agreement, Attachment 6 §2.4](https://developer.apple.com/support/terms/apple-developer-program-license-agreement/) expressly requires a corresponding Apple map when surfacing Map Data. No ETA/widget exception was found in the bounded official-source search. Treating transit/traffic-derived ETAs as Map Data is the cautious interpretation, not an Apple ruling on this app. |
| Private prototype? | [Public Xcode/SDK agreement §2.11 A](https://images.apple.com/legal/sla/docs/xcode.pdf) says displayed maps must be Apple maps, but lacks the Program agreement's additional corresponding-map sentence. This textual difference does not prove which agreement governs this user. The selected Command Line Tools installation contained no identifiable agreement file in a filename search; membership and acceptance history were not inspected. |
| Shared latest result? | Both documents allow temporary, limited storage for specified necessary service/performance purposes, followed by deletion. Neither inspected clause specifies a TTL or expressly addresses app/widget sharing. App Groups' technical availability is not a data-use permission. |

**Proposed cache design, conditional on applicability:** one latest result per configured journey; replace rather than append; expire and delete; exclude backups/cloud sync/history; remove results when journeys are deleted. Five or ten minutes would be an engineering choice, not an Apple-approved duration. Do not select a persistent sharing mechanism until this condition is settled.

The [MKDirections documentation](https://developer.apple.com/documentation/mapkit/mkdirections) says to request data when intending to present route information and documents throttling. This supports demand-related requests; it does not waive contract restrictions or guarantee five-minute polling.

**Next action:** establish the user's applicable agreement and, if preserving text-only UI, obtain explicit Apple clarification. A corresponding visible map is an alternative design direction to investigate, not a proven cure for every widget/menu surface. Opening Apple Maps after a click is not established as sufficient.

### Prepared clarification request — not sent

> I am testing a private native macOS app using MKDirections.calculateETA for car and transit. It would show ETA and last-update time in a text-only menu bar and WidgetKit widget, opening Apple Maps when clicked. Does Attachment 6 §2.4 require a map alongside each ETA, and is there any ETA-only exception? Does the answer differ for development solely under the Xcode/SDK agreement? May the app and its widget temporarily share only the latest ETA per journey, deleting it on replacement/expiry, with no history or derived database? Please identify the applicable terms and any required display, retention or expiry conditions.

No provider or Apple message was sent; no agreement was accepted or account registered. UI implementation was not started.
