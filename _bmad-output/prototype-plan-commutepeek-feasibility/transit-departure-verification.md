---
title: Transit origin departure feasibility — SC-8
date: 2026-12-12
status: demonstrated-for-one-journey
---

# Transit origin departure feasibility

The updated brief requests a time to leave the configured origin, including walking access, paired with the same connection as its estimate. User authorized the smallest live test. Existing CLI source was reused unchanged; no app implementation, shared snapshot change, new history, membership or provider.

## Live observation

Built existing main.swift with Xcode swiftc into /tmp/commuter-mapkit-departure-probe. One run used the already authorized home → K15t route. Two native geocodes returned unique matching addresses. Two ETA calls (car then transit), no retries, completed successfully. No raw geometry retained.

All following times are Europe/Berlin, 12 December 2026:

| Field | Car | Transit |
|---|---|---|
| Request | 10:58:38 | 10:58:38 |
| Returned expectedDepartureDate | 10:58:38 | 11:43:57 |
| Returned expectedArrivalDate | 11:47:38 | 13:15:18 |
| expectedTravelTime | 2940 seconds | 5481 seconds |
| Request → arrival | about 2940 seconds | about 8199 seconds |
| Request → departure | effectively zero | about 2718 seconds |
| Returned mode | automobile (1) | transit (4) |

The transit departure and arrival come from the same ETA response. Arrival minus departure equals 5481 seconds. Thus a nontrivial departure candidate exists; this is not proof that the value is the required origin departure including the walk to the first stop. Aggregate ETA does not expose the selected vehicle/stop sequence needed to confirm that interpretation.

## Documentation discrepancy

Apple's expectedDepartureDate documentation says a supplied departure date is copied to the response; absent a departure but with an arrival, it is calculated from arrival minus expected travel time. In this transit response the request explicitly supplied now, yet returned departure was about 45 minutes later. Car behaved as described. The same kind of later transit departure was observed in the earlier Stage A test. Do not ignore this discrepancy or generalize an undocumented transit interpretation from arithmetic alone.

- https://developer.apple.com/documentation/mapkit/mkdirections/etaresponse/expecteddeparturedate.md
- https://developer.apple.com/documentation/mapkit/mkdirections/etaresponse/expectedtraveltime.md

## Maps comparison and conclusion

Two attempts to acquire Apple Maps through computer use failed with cgWindowNotFound (-10005). The documented optional launch_app helper was unavailable. No Maps route detail was read, no station departure was substituted, and no new provider was introduced. Visual comparison is blocked pending a reachable Maps window. The regular widget snapshot was untouched and no route-producing host was launched for this test.

SC-8 remains inconclusive: API field availability and same-response pairing demonstrated for one journey; walking-access semantics and representative service coverage remain unverified. Next: open the same transit route in Apple Maps, inspect the walk from the origin and vehicle boarding time, and compare the latest response near the same time. A stale response must not be matched to a later different connection. Until confirmed, show the proposed origin departure as unavailable rather than promise SC-8 support. Legal assessment remains deferred by user direction.

## Fresh Maps comparison — 12 December, around 11:21 Europe/Berlin

Maps was reachable after the user opened it. Set explicit Pirolweg 4, Gäufelden origin and Ostendstraße 110, Stuttgart destination (not My Location), selected transit, and read the first connection's details. Address completion surfaced 70190 for one alternative, but the selected route detail and native geocode both identified destination 70188; street/number were checked.

A fresh unchanged CLI run at 11:20:54 returned transit departure **11:43:57**, arrival **13:15:18**, duration **5481 seconds (91 min 21 sec)**. Two geocodes and two sequential ETA requests, no retries. The response was the same connection-time candidate as the earlier run, now compared close to the Maps observation.

Maps first connection: **1 hr 32 min**, bus scheduled **11:52**, ETA **13:15**. Details explicitly show:
- Start: Pirolweg 4, 71126 Gäufelden.
- Walk to Öschelbronn (BB) Post: **500 meters, about 9 min**.
- Board VVS **790 at 11:52**, arrive Herrenberg ZOB **12:09**.
- Board **S1 at 12:16**, reach Hauptbahnhof **12:55**.
- Walk about 2 min; take bus **40**, then final access to Ostendstraße 110.

The API candidate precedes the first bus by **8 min 3 sec**, consistent in scale with Maps' approximate nine-minute access walk. Maps' displayed duration (92 rounded minutes) and arrival (13:15) match the API response (91:21 and 13:15:18). The departure is therefore not simply the first vehicle's 11:52 departure; the response includes time before boarding. This is positive practical evidence that the origin-departure candidate covers walking access for this journey.

**Limit:** Maps does not expose a second-precise origin-departure timestamp in the read details, and its approximate walk duration differs by about 57 seconds from the API-to-bus interval. The ETA API has no connection identifier, so matching duration/arrival and access timing supports rather than formally proves identical itineraries. Do not claim exact walk timing, a safety buffer, universal service coverage or guaranteed catchability. The documentation discrepancy remains recorded.

SC-8 technical feasibility is demonstrated for one sampled bus/S-Bahn/transfer journey, with these limits. Use expectedDepartureDate and arrival from the same response for any later spike; never combine independently fetched times or substitute vehicle departure. No product implementation was changed here. The native CLI exited; widget snapshot and host remain untouched. Maps was left showing the inspected connection. Representative additional cases and missing/stale departure display remain for subsequent validation.
