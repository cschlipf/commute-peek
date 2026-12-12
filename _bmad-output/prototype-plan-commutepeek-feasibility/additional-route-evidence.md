---
title: Additional evidence requested by John
date: 2026-12-12
status: partial-route-evidence
---

# Additional route evidence

John's latest product decision distinguishes remaining evidence from settled product policies. Two gaps remain: actual usual-route usefulness and applicable Apple display/storage permission. Legal review remains explicitly deferred; no legal clearance claimed or external contact made.

## Second usual destination

User supplied Pirolweg 4 → OpenText in Böblingen. Modes were not specified; both car and transit were tested as a transparent initial comparison, not declared user preference.

Native lookup by company name returned MKErrorDomain(4), so no ETA was requested from that unresolved target. OpenText's official office directory lists Herrenberger Straße140,71034 Böblingen:
https://www.opentext.com/about/office-locations

One subsequent native street-address lookup returned exactly that address and a unique home match. Address chosen from official directory, not yet separately confirmed as user's intended entrance. Existing CLI executed unmodified; no product code, saved route configuration or widget snapshot changed.

## Live ETA — 12 December, Europe/Berlin

| Mode | Request | Origin departure | Arrival | Duration under CURRENT brief |
|---|---|---|---|---|
| Car |16:32:51|16:32:51|16:53:26|1235s =20min35s, displayed21min if rounded upward |
| Transit |16:32:52|16:44:08|17:40:57|3409s =56min49s, displayed57min if rounded upward |

Transit request→arrival was about4085s (68min5s); initial waiting about676s. Under the accepted brief, waiting before origin departure is excluded: use arrival minus origin departure, not request-to-arrival. Both dates came from one ETA response, and difference agrees with returned expectedTravelTime for this sample. Actual returned modes matched. Two ETA calls sequentially, no retries/throttling, both successful. Company-name failure plus two unique geocodes is recorded rather than hidden.

## Existing first-route evidence under revised semantics

Recorded earlier K15t sample: departure11:43:57, arrival13:15:18 gives5481s (91min21s); near-time Maps showed1hr32min with walking access. That supports the revised departure→arrival duration interpretation for one sampled connection. It does not validate present-day accuracy, all routes or an entire five-route scheduler. The old spike UI still uses request→arrival, so its successful screenshots are historical feasibility evidence, not compliance with the newly accepted duration contract.

## Still not demonstrated

- Maps detail comparison of the OpenText connection, walking access/transfers and exact entrance suitability.
- Repeated normal commute-time observations and user daily-use acceptance for the two real destinations.
- Real five-route scheduling: prior capacity test was synthetic, not a real scheduler.
- Product implementation/regression of revised duration, exact10/30/35min policies, session expiry and movement retention. These are implementation tasks, not reasons to rerun already-proven basic spike mechanics.
- Apple agreement applicability and permission for text-only display/temporary storage. Deferred by user; short TTL is not legal evidence.

Result: live native ETA availability for the second destination demonstrated in one sample. Route usefulness and legal permission remain open; no production implementation started. Existing unrelated dirty documentation files were left untouched. No message sent to John.
