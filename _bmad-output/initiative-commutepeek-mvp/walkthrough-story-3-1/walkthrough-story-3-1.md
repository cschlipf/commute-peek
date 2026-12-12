# Walkthrough: story 3.1

Target: local commit `5e0eb38139a3aa51e21dc7e0cb390348425b356b`. Review complete. All six blocks accepted by the user. User authorized committing walkthrough notes after completion.

## 1. Intent — [x] accepted; unchanged during review

Ein gemeinsames Ergebnis- und Fehlermodell liefert für jede Reise einen überprüfbaren Darstellungszustand. Ein Fehler löscht den letzten vergleichbaren Erfolg nicht und lässt ihn niemals als aktuelle Schätzung erscheinen.

Diese Story liefert den Modellvertrag mit automatisierter Zustandsprüfung; native Layouts, Routing-Anbindung und dauerhafte Speicherung folgen separat. Die Abnahme verwendet vorgegebene Ergebnisereignisse, keine echten Netzunterbrechungen.

Source: [approved story, Description](../tickets/epic-shared-estimates/tickets/story-last-success-and-error.md).

In English: preserve the last comparable success when a refresh fails, while making clear that it is no longer current. This delivery is a tested model library; app UI, routing integration and persistence follow separately.

## 2. Broad strokes — [x] accepted; unchanged during review

- [RouteSuccess](../../../Sources/CommutePeekModel/RouteResult.swift#L19): immutable duration, successful request timestamp and optional trend/departure.
- [RouteResult](../../../Sources/CommutePeekModel/RouteResult.swift#L85): per-route state and accepted updates.
- [presentation](../../../Sources/CommutePeekModel/RouteResult.swift#L133): shared current/previous/unavailable output.
- [behavior tests](../../../Tests/CommutePeekModelTests/RouteResultTests.swift): controlled events proving transitions.

## 3. Success, failure and recovery — [x] accepted; unchanged during review

A success at08:00 stores42min. A failure at08:05 retains42min and08:00, exposes its own error and attempt time, and marks the value previous. A later45min success replaces the successful value and clears the error.

See [completion](../../../Sources/CommutePeekModel/RouteResult.swift#L112) and [transition test](../../../Tests/CommutePeekModelTests/RouteResultTests.swift#L25).

## 4. Identity, ordering and invalidation — [x] accepted; unchanged during review

Tokens identify a route, comparison version, generation and start sequence. A younger accepted result wins over a late older response even with equal wall-clock timestamps. Invalidation clears results and revokes old tokens.

See [attempt issuance](../../../Sources/CommutePeekModel/RouteResult.swift#L102) and [invalidation](../../../Sources/CommutePeekModel/RouteResult.swift#L123).

## 5. Shared presentation and boundaries — [x] accepted; unchanged during review

The caller supplies freshness. Failure or staleness suppresses trend/actionable departure while preserving previous duration and successful time. Departure exactly at evaluation time is usable; a past departure is hidden. Loading preserves accepted data. TTL, provider validation, location rules and actual consumers come later; authoritative ownership and cancellation responsibilities are documented.

See [projection](../../../Sources/CommutePeekModel/RouteResult.swift#L133) and [ownership contract](../../../Sources/CommutePeekModel/RouteResult.swift#L80).

## 6. Periphery — [x] accepted; unchanged during review

- [package manifest](../../../Package.swift): standalone library/test target without external dependencies.
- [implementation plan](../tickets/epic-shared-estimates/tickets/story-last-success-and-error-plan.md): build/review record and verification commands.
