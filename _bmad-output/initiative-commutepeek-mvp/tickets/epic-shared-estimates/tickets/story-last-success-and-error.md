---
id: 1
type: story
title: Letzten erfolgreichen Wert bei Fehlern nachvollziehbar erhalten
parent: epic-shared-estimates
covers: [CAP-2]
okrs: []
invariants: [INV-1, INV-2, INV-3, INV-4, INV-5]
context:
  - _bmad-output/initiative-commutepeek-mvp/tickets/epic-shared-estimates/epic-shared-estimates.md
  - _bmad-output/brief-commutepeek/brief-commutepeek.md
  - _bmad-output/initiative-commutepeek-mvp/initiative-commutepeek-mvp.md
  - _bmad-output/initiative-commutepeek-mvp/mvp-implementation-plan.md
after: []
refined: true
hitl: false
risk: medium
---
# Letzten erfolgreichen Wert bei Fehlern nachvollziehbar erhalten

## Description
Ein gemeinsames Ergebnis- und Fehlermodell liefert für jede Reise einen überprüfbaren Darstellungszustand. Ein Fehler löscht den letzten vergleichbaren Erfolg nicht und lässt ihn niemals als aktuelle Schätzung erscheinen.

Diese Story liefert den Modellvertrag mit automatisierter Zustandsprüfung; native Layouts, Routing-Anbindung und dauerhafte Speicherung folgen separat. Die Abnahme verwendet vorgegebene Ergebnisereignisse, keine echten Netzunterbrechungen.

## Begriffe
- Reise: gespeicherte Identität mit einer Vergleichsversion. Der Aufrufer erklärt Ergebnisse durch unveränderte Version als vergleichbar.
- Letzter Erfolg: letzte akzeptierte erfolgreiche Schätzung mit Dauer und eigenem Ergebniszeitstempel.
- Letzter Versuch: jüngste akzeptierte Aktualisierung mit Versuchzeitpunkt und Erfolg oder Fehler.
- Nicht aktuell: bisheriger Erfolg darf angezeigt werden, aber nicht als gegenwärtig nutzbare Schätzung.
- Reihenfolge: Versuche werden pro Reise beim Start eindeutig geordnet. Älter bedeutet früher gestartet, unabhängig von Antwortzeit oder identischen Uhrzeitstempeln. Ein bereits akzeptiertes jüngeres Ergebnis hat Vorrang.
- Vergangen: Abfahrt liegt strikt vor der Auswertezeit. Gleichheit ist nicht vergangen; andere Aktualitätsprüfungen gelten weiterhin. Das bewahrt die bisherige Spike-Grenze.
- Invalidierung: explizites Ereignis des Aufrufers, das die Vergleichsversion ändert. Diese Story entscheidet keine Bewegungsschwelle oder Aufbewahrungsfrist.

## Requirements

Die folgenden Kriterien konkretisieren CAP-2 und SC-3/7/8/9 des Briefs; sie erweitern deren Produktscope nicht.

- **CAP-2 / Erfolg:** WHEN eine vergleichbare Aktualisierung erfolgreich endet, das Modell shall diesen Erfolg als letzten Erfolg ausgeben.
- **CAP-2 / Fehler:** WHEN eine Aktualisierung fehlschlägt, das Modell shall den aktuellen Fehler ausgeben.
- **CAP-2 / Vorheriger Wert:** WHEN nach einem Erfolg ein vergleichbarer Versuch fehlschlägt, das Modell shall die vorherige erfolgreiche Dauer erhalten.
- **CAP-2 / Erfolgszeit:** WHEN ein Versuch fehlschlägt, das Modell shall den Zeitstempel des letzten Erfolgs unverändert erhalten.
- **CAP-2 / Versuchzeit:** WHEN ein Versuch fehlschlägt, das Modell shall dessen Versuchzeitpunkt getrennt vom Erfolgszeitstempel ausgeben.
- **CAP-2 / Kennzeichnung:** WHEN ein Fehler vorliegt, das Modell shall den erhaltenen Erfolg als nicht aktuell kennzeichnen.
- **CAP-2 / Erster Fehler:** WHEN vor einem Fehler kein vergleichbarer Erfolg vorliegt, das Modell shall keine erfolgreiche Dauer ausgeben.
- **CAP-2 / Wiederholung:** WHEN weitere vergleichbare Versuche fehlschlagen, das Modell shall den letzten Erfolg unverändert erhalten.
- **CAP-2 / Erholung:** WHEN nach einem Fehler ein vergleichbarer Versuch erfolgreich endet, das Modell shall den aktiven Fehler entfernen.
- **CAP-2 / Neuer Erfolg:** WHEN die Erholung erfolgreich endet, das Modell shall Dauer und Erfolgszeitstempel durch den neuen Erfolg ersetzen.
- **CAP-2 / Trend:** WHEN der Zustand fehlerhaft oder veraltet ist, das Modell shall keinen darstellbaren Trendpfeil ausgeben.
- **CAP-2 / Abfahrt:** WHEN der Zustand fehlerhaft oder veraltet ist, das Modell shall keine aktuell nutzbare Losgehzeit ausgeben.
- **CAP-2 / Leerer Zustand:** WHEN kein Erfolg vorhanden ist, das Modell shall keinen darstellbaren Trend oder nutzbare Losgehzeit ausgeben.
- **CAP-2 / Fehlende Zusatzdaten:** WHEN ein Erfolg keinen Trend oder keine Abfahrt enthält, das Modell shall für das fehlende Feld keinen Ersatzwert erzeugen.
- **CAP-2 / Vergangene Abfahrt:** WHEN die Losgehzeit vergangen ist, das Modell shall sie nicht als aktuell nutzbar ausgeben.
- **CAP-2 / Invalidierung:** WHEN die Vergleichsversion invalidiert wird, das Modell shall den bisherigen Erfolg aus dem darstellbaren Zustand entfernen.
- **CAP-2 / Fremdes Ergebnis:** WHEN ein Ergebnis eine andere Reise oder überholte Vergleichsversion betrifft, das Modell shall den aktuellen Zustand unverändert erhalten.
- **CAP-2 / Überholter Versuch:** WHEN ein älterer Versuch nach einem neueren Ergebnis endet, das Modell shall das ältere Ergebnis ignorieren.
- **CAP-2 / Unabhängigkeit:** WHEN eine Reise fehlschlägt, das Modell shall den Zustand anderer Reisen unverändert erhalten.
- **CAP-2 / Gemeinsamer Stand:** WHEN derselbe Zustand gleichzeitig ausgewertet wird, das Modell shall identische Darstellungsdaten für beide Oberflächen liefern.

## Invariants & Boundaries

- INV-1 — Native Dienste und kostenloses Personal Team.
- INV-2 — Letzter Erfolg eindeutig von aktuellen Ergebnissen getrennt.
- INV-3 — Keine aktuellen Pfeile oder handlungsleitenden Losgehzeiten bei alten oder fehlenden Daten.
- INV-4 — Keine langfristige Vergleichshistorie.
- INV-5 — Modellseitige Isolation standortbedingter Fehler; vollständiger Nachweis fester Ausgangspunkte erfolgt zusätzlich bei Producer-/Standortintegration.
- Kein neuer Provider, kein Netzwerkzugriff für diese Modellstory, keine Standortfreigabe und kein Produktlayout.
- Pro Reise nur letzter Erfolg und letzter Versuch; diese Story fügt keine Ergebnishistorie hinzu.
- Alterung und Vergleichsinvalidierung kommen als Eingaben. Konkrete TTL, Bewegungsschwellen und Neustart-Speicherung werden hier nicht festgelegt.
- Nicht mehr vergleichbare Ergebnisse werden nicht wieder angezeigt. Wann ein beweglicher Ursprung invalidiert wird, bleibt Entscheidung des späteren Aufrufers.
- Ein Ladezustand ist kein Fehler und kein neuer Erfolg; Start eines Versuchs darf Erfolgsdauer oder Erfolgszeitstempel nicht überschreiben.

## Verification

Alle Prüfungen laufen mit kontrollierter Uhr und vorgegebenen Ereignissen in einem wiederholbaren automatisierten Testlauf.

| Fall | Eingabe | Beobachtbares Ergebnis |
|---|---|---|
| Erfolg → Fehler | Erfolg 42min um08:00, Fehler um08:05 | Fehler plus42min, Erfolgsstand08:00, Versuch08:05, nicht aktuell; kein Pfeil/keine nutzbare Abfahrt |
| Noch kein Erfolg | Leerer Zustand, danach erster Fehler | Kein Erfolgswert/-zeitstempel, kein Pfeil, keine nutzbare Abfahrt; nach Fehler dessen Meldung |
| Mehrere Fehler | Voriger Fall mit Erfolg, weiterer Fehler08:10 | Fehler/Versuch aktualisiert;42min und08:00 bleiben |
| Wiederherstellung | Danach Erfolg45min um08:15 |45min/08:15; aktiver Fehler entfernt |
| Alterung ohne Fehler | Erfolg, danach vom Aufrufer als veraltet bewertet | Dauer/Erfolgsstand erhalten, klar nicht aktuell; keine aktuellen Pfeile/Abfahrt |
| Fehlende Zusatzdaten | Erfolg ohne Trend/Abfahrt | Kein stabiler Pfeil und keine erfundene Abfahrtszeit |
| Abfahrtsgrenze | Sonst frischer Erfolg, Abfahrt gleich Auswertezeit, danach Auswertezeit später | Bei Gleichheit noch nutzbar; danach nicht nutzbar |
| Abfahrt vorbei | Frische Schätzung, Abfahrt vor Auswertezeit | Keine aktuell nutzbare Abfahrtszeit |
| Laden | Versuch beginnt nach Erfolg | Erfolgsdauer und Erfolgszeitstempel unverändert; Zustand behauptet keinen neuen Erfolg |
| Invalidierung | Vergleichsversion wird geändert | Alter Erfolg und Fehler nicht als Ergebnis der neuen Version gezeigt |
| Verspätete Antwort | Ergebnis der alten Version nach Invalidierung | Neuer Zustand bleibt unverändert |
| Reihenfolge | Neuer Versuch erfolgreich, danach endet älterer Versuch | Neuerer Erfolg bleibt unverändert |
| Zwei Reisen / INV-5 | A mit festem Ursprung erfolgreich; B ohne festen Ursprung erhält Standort-verweigert-Fehler | A bleibt unverändert aktuell; B zeigt eigenen Fehler/ggf.eigenen vergleichbaren Vorwert, keinen aktuellen Pfeil/Abfahrt |
| Neue Fehlermeldung vor altem Erfolg | Versuch2 schlägt fehl, danach endet früher gestarteter Versuch1 erfolgreich | Fehler von2 bleibt; Erfolg1 überschreibt ihn nicht und erzeugt keinen neuen letzten Erfolg |
| Zwei Verbraucher | Derselbe Modellzustand und dieselbe Auswertezeit | Gleiche Dauer, Erfolgszeit, Fehler, Aktualitätsklasse und Abfahrts-/Trendfreigabe |

Verify: Ein Testlauf spielt diese Tabelle ab und endet nur erfolgreich, wenn sämtliche Ausgaben stimmen; zusätzlich prüft er, dass ein Fehler keinen Erfolgszeitstempel erzeugt.

## References

- parent — _bmad-output/initiative-commutepeek-mvp/tickets/epic-shared-estimates/epic-shared-estimates.md
- brief — _bmad-output/brief-commutepeek/brief-commutepeek.md, SC-3/7/8/9 und Fehlerregel
- planning — _bmad-output/initiative-commutepeek-mvp/mvp-implementation-plan.md, erster Lieferungsschritt und Speichergrenzen

## Notes

- Decision: Nutzer beauftragt nur Story-Ausarbeitung, keinen Produktcode.
- Decision: Die rechtliche Prüfung bleibt zurückgestellt, keine neue rechtliche Aussage.
- Risiko: mittel; falsche Zuordnung oder Aktualitätskennzeichnung könnte eine alte Schätzung als neu erscheinen lassen.
- Decision: 2026-12-12 Die Produktgrenzen sind im Brief entschieden. Diese Modellstory implementiert weiterhin weder visuelles Layout noch konkrete Aufbewahrungsfristen; Alterung und Invalidierung bleiben Eingaben.
- Nach Freigabe der Kriterien kann die Modellstory umgesetzt werden. Die spätere Oberflächen-/Produktintegration ist damit nicht automatisch freigegeben.

- Decision: 2026-12-12 Nutzer hat Anforderungen und Verifikation mit „Sieht gut aus“ freigegeben. Keine Freigabe zum Start der Implementierung.

- Decision: 2026-12-12 Nutzer genehmigte die Backlog-Struktur. Modellstory unter Shared estimates verschoben; Kriterien, Verifikation, Freigabe und leere Abhängigkeiten bleiben erhalten. Kein Implementierungsstart.
