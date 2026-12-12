---
title: CommutePeek – erster Widgetentwurf
template: design-direction
status: draft
created: 2026-12-12
sources:
  - ../brief-commutepeek/brief-commutepeek.md
  - ../prototype-plan-commutepeek-feasibility/native-stage-b-findings.md
  - https://developer.apple.com/design/human-interface-guidelines/widgets
companions:
  - DESIGN.md
---
Aktuelle konsolidierte Referenz: [Mock 15](current-mock.md) mit [Gesamtansicht](commutepeek-consolidated-15.png). Frühere Abschnitte dokumentieren Zwischenstände; die aktuelle Referenz hat bei Widersprüchen Vorrang.

# CommutePeek – erster Widgetentwurf

## Context and audience
macOS-Pendlerutility; meist zwei Ziele, maximal fünf. Persönlicher, explorativer Entwurf mit fiktiven Zielen und Fahrzeiten. Keine Änderungen am technischen Spike.

## Comp and inspiration dissection
Apples [Widget-HIG](https://developer.apple.com/design/human-interface-guidelines/widgets) zeigt Wetter, Kalender und Aktien als Beispiele: große Hauptinformation, kompakte Ereignisse und klare Zeilen. Übernommen werden Zahlenhierarchie, Informationsreduktion und zurückhaltende Systemgestaltung. Standard-Innenabstand als Ausgangspunkt: 16 pt. Keine unbelegte Verkehrsbewertung, keine Karte als Dekoration. Inspiration ist eine gestalterische Interpretation, keine Kopie eines bestehenden Apple-Widgets.

## Taste dials and anti-patterns
<!-- open -->
Vorgeschlagene Richtung: mittlere Dichte, stabile Zeilen, keine Animation, neutrale Flächen, Blau für Verkehrsmittel und Aktionen. Keine verschachtelten Karten, farbigen Statusampeln oder Markenlogos im Widget. Nutzerreaktion ausstehend.

## Visual explorations
<!-- open -->
[Entwurf 01](.working/commutepeek-mock-01.png): kleines Widget mit einem Ziel, mittleres mit zwei Zielen in Hell/Dunkel, veraltete Schätzung, Standortproblem und Menüleistenpopover. AppKit-Systemschrift und SF Symbols; [Renderquelle](.working/render-mock.swift).

[ASSUMPTION: Kleines Widget ein gewähltes Ziel; mittleres zwei gewählte Ziele; Menüpopover bis zu fünf; Favoritenzeit in der Menüleiste.] Die Menüleistenwerte sind Minuten; im nächsten Entwurf Einheit ergänzen. Das Standortfehler-Panel erläutert einen Zustand und ist keine vorgeschlagene Widgetgröße. Fehler gelten je Ziel; feste Startpunkte funktionieren weiter. Widget-Zielzeilen sollen zu Apple Karten führen; direkte Übergabe ist für die Umsetzung noch zu bestätigen. Keine Schaltfläche für garantierten Sofortrefresh im Widget. Menürefresh ist ein Vorschlag.

## Token foundation
Siehe [DESIGN.md](DESIGN.md). Werte dienen dieser Zeichnung; native WidgetKit-Geometrie und semantische Systemfarben haben bei Umsetzung Vorrang.

## Open questions
Größenwahl und visuelle Richtung vom Nutzer noch nicht bestätigt. Systemtönung, reduzierte Prominenz auf dem Desktop, lange Zielnamen, sehr lange Fahrzeiten, fehlende Daten, erster Ladevorgang, gemischte Aktualität und Fünf-Ziele-Popover müssen vor Umsetzung ausgearbeitet und nativ geprüft werden. Keine vollständige HIG-Konformitätsprüfung behauptet. Ablaufgrenze für alte Schätzungen bleibt offen; zehn Minuten aus dem Spike sind keine freigegebene Produktregel.

## Korrektur – 12. Dezember 2026
Nutzervorgabe: Ab 60 Minuten werden Stunden und Minuten angezeigt: 59 → „59 Min.“, 60 → „1 Std. 0 Min.“, 72 → „1 Std. 12 Min.“, 125 → „2 Std. 5 Min.“. Die Hierarchie muss beide Einheiten lesbar halten, auch im kleinen Widget.
Ein fester Startpunkt ist optional. Ohne festen Startpunkt wird der aktuelle Ort verwendet; normale Herkunftszeile: „Ab aktuellem Ort“. Die frühere Meldung „Startpunkt fehlt“ ist verworfen. Nur wenn der erforderliche aktuelle Standort tatsächlich nicht ermittelt werden kann, ist ein zielbezogener Hinweis „Standort nicht verfügbar“ angemessen, mit Standortzugriff oder optionalem festen Startpunkt als Abhilfe.
Aktuelle Studie: [Entwurf 02](.working/commutepeek-mock-02.png), [Renderquelle](.working/render-mock-02.swift). Enthält feste und aktuelle Startorte sowie Minuten- und Stundenbeispiele. Visuelle Studie mit Beispieldaten, keine Änderung am Spike.

## Semantisch konsistente Menütypografie
Nutzerbestätigt: Gleichrangige Menüaktionen verwenden dieselbe Systemschrift, Schriftgröße und Schriftstärke. „Ziele bearbeiten …“, „Einstellungen …“ und „CommutePeek beenden“ sind in der Studie jeweils 14 pt regular. „CommutePeek beenden“ erhält eine Trennlinie davor statt kleinerer oder abgeschwächter Schrift. Titel und Metadaten behalten eigene semantische Schriftrollen.
Aktueller [Entwurf 03](.working/commutepeek-mock-03.png), [Renderquelle](.working/render-mock-03.swift).

## Ziele einrichten und Kartenübergabe
Der allgemeine Anleitungstext „Ziel auswählen → Route in Apple Karten“ wurde aus dem Popover entfernt. Gespeicherte Zielzeilen sind die vorgesehenen Kartenlinks. „Ziele bearbeiten …“ öffnet die Verwaltung.
Vorgeschlagener Einrichtungsablauf: Ziele verwalten → Ziel hinzufügen → Ort suchen → konkreten Treffer mit Adresse auswählen → Anzeigename, Verkehrsmittel und Startpunkt prüfen → speichern. Standard ist aktueller Ort; ein fester Startpunkt bleibt optional und hat eine eigene Ortssuche. Abbrechen verwirft den jeweiligen Entwurf. Die gespeicherte Strecke erscheint danach im Popover.
Suchzustände: Eingabe ohne Suche, Suche läuft, Treffer, keine Treffer, Suchfehler mit Wiederholen. Speichern benötigt ein ausgewähltes Ziel und Verkehrsmittel, aber keinen festen Startpunkt. Ein nicht verfügbarer Standort verhindert das Speichern nicht; nur die Berechnung ist betroffen. Maximal fünf Ziele; bei fünf bleibt die Bearbeitung möglich, weitere Ziele können erst nach Entfernen eines Ziels hinzugefügt werden. Bearbeiten verwendet dasselbe Formular; Entfernen muss als eigene Aktion ausgearbeitet werden. Widget-Zielauswahl bleibt separat offen.
[Widget-/Popoverentwurf 04](.working/commutepeek-mock-04.png), [Einrichtungsablauf 01](.working/commutepeek-setup-01.png). Statische Ablaufstudie mit Beispieldaten, keine implementierte Suche oder Kartenübergabe. Der Ablauf ist ein Vorschlag und noch nicht vom Nutzer bestätigt.

## Startpunkt: gemeinsame Radiogruppe
Nutzerkorrektur: „Aktueller Ort“ und „Fester Startpunkt“ sind gleichrangige, gegenseitig ausschließende Radios in einer gemeinsamen Gruppe „Startpunkt“. Standard: Aktueller Ort. Keine Kombination aus Radio und Aktionsbutton. Bei Auswahl von „Fester Startpunkt“ erscheint darunter eingerückt die Ortssuche im selben Formular; kein separater Auswahlworkflow. Bei Rückwechsel zu „Aktueller Ort“ wird der feste Startpunkt für die Berechnung nicht verwendet. Solange „Fester Startpunkt“ ausgewählt ist, erfordert Speichern einen ausgewählten gültigen Ort. Beide Radio-Beschriftungen verwenden dieselbe Schriftgröße, Schriftstärke und Textfarbe.
Aktueller [Einrichtungsentwurf 02](.working/commutepeek-setup-02.png), [Renderquelle](.working/render-setup-02.swift). Die optionale Ansicht zeigt einen Ausschnitt desselben Formulars bei ausgewähltem festem Startpunkt.

Menüleistenziel: schnelle Einzelauswahl direkt im Popover über eigenen Sternbutton je Zielzeile. Gefüllter Stern kennzeichnet die Auswahl; der übrige Zeilenbereich öffnet Apple Karten. Details und Vorher/Nachher in der [aktuellen Referenz](current-mock.md#menüleistenziel-schnell-wechseln).

Kurzer Fahrzeittrend gemäß aktualisiertem Brief ergänzt: neutrale ↑/↓/→ bei der Dauer; kein Pfeil bei alten oder unzureichenden Vergleichsdaten. Keine Normalverkehrsbewertung oder Prognose. Berechnungsregeln und offene Grenzen siehe [aktuelle Referenz](current-mock.md#kurzer-fahrzeittrend-aus-dem-aktualisierten-brief).

Aktuelle Farbregel ersetzt die frühere generell neutrale Trendgestaltung: Auto ↑ Orange, ↓ Grün, → Grau; ÖPNV alle Richtungen neutral. Nur kurzfristige Änderung bewertet, keine absolute Verkehrslage. [Referenz](current-mock.md#farbwertung-für-autofahrten).

ÖPNV ergänzt „Losgehen um …“ am Startort inklusive Fußweg zur Haltestelle; gleiche Verbindung wie die Dauer. Keine Fahrzeugabfahrt als Ersatz. MapKit-Machbarkeit offen. [Aktuelle Referenz](current-mock.md#öpnv-losgehzeit).

## ÖPNV: Startort und Zeit in einer Zeile
Nutzerkorrektur: Keine eigene „Losgehen um …“-Zeile. Stattdessen die Herkunftszeile ergänzen: „Ab Büro um 12:34“ bzw. „Ab aktuellem Ort um 12:34“. Gilt für mittlere/kleine Widgets und Popover. Bedeutung unverändert: Startzeit am Ursprung inklusive Fußweg für dieselbe Verbindung. Auto behält Herkunft ohne Abfahrtszeit. Bei veralteter Zeit „Ab Büro · Zeit veraltet“, ohne scheinbar nutzbare Uhrzeit. Bei fehlender gültiger Zeit „Ab Büro · Zeit nicht verfügbar“. Lange Herkunftsbezeichnungen bei der Umsetzung kürzen, die Uhrzeit vollständig erhalten. Frühere separate Losgehzeilen sind überholt.
[Aktuelle Detailstudie](commutepeek-transit-departure-02.png) · [Gesamtmock](commutepeek-consolidated-15.png).

Aktualisierung nach Brief 1.5 und Winstons Abschluss: Fehler mit letztem Erfolg und dessen eigenem Zeitstempel gemäß SC-9, gemischte Zustände, Fehler ohne Vorwert und neuer Wert ohne Trend ergänzt. Aktuelle konsolidierte Regeln und überholte Zwischenstände werden durch [Mock-11-Referenz](current-mock.md) aufgelöst. ÖPNV-Dauer in dieser Iteration ab Startzeit, als Designentscheidung ausdrücklich ausgewiesen. [Fehlerstudie](commutepeek-errors-15.png).

Zielverwaltung: Bearbeiten/Entfernen als gleichrangige neutrale Stift-/Papierkorb-Icons, mit Tooltips und zugänglichen Namen; Löschbestätigung bleibt beschriftet. Details in der [aktuellen Referenz](current-mock.md#zielverwaltung-iconaktionen).

## Begriffe: Strecke und Zielort
Nutzerkorrektur: Die gespeicherte Kombination aus Startort, Zielort und Verkehrsmittel heißt „Strecke“. Oberfläche: „Strecken“, „Strecke hinzufügen“, „Strecken bearbeiten …“, „Strecke entfernen“, „Angezeigte Strecken“, „Erste Strecke“ / „Zweite Strecke“, „5 von 5 Strecken“. Tooltip/zugänglicher Name der Iconaktionen: „Strecke bearbeiten: <Name>“ / „Strecke entfernen: <Name>“. Auswahl für die Menüleiste entsprechend „In Menüleiste anzeigen: <Streckenname>“. „Ziel“ bleibt korrekt für den tatsächlichen Zielort im Formular: „Ziel suchen“, „Ziel“, „Anderes Ziel suchen“. Frühere Zielverwaltungs-/Menüleistenziel-Formulierungen in diesen Arbeitsnotizen sind in diesem Sinn überholt; technische Bezeichner und der Product Brief wurden nicht geändert.

## Verbindliche Zielsprache: US English
Nutzerpräferenz dauerhaft in AGENTS.md festgehalten: Mock-Oberflächen und Präsentationsbeschriftungen in US English (en-US). Gespräch und Arbeitsnotizen können deutsch bleiben. Gespeicherte „Strecke“ heißt „route“, tatsächlicher Zielort „destination“. Aktuelle Mockfassung 14 übersetzt die Oberfläche einschließlich Fehlertexte, Aktionen, Verwaltung und Zeitdarstellung. Echte Ortsnamen und Adressen bleiben erhalten. Frühere deutsche Copy-Beispiele in dieser Dokumentation beschreiben Semantik und sind keine aktuelle UI-Copy. US-Zeitformat im Mock h:mm AM/PM; in der Umsetzung die tatsächliche Locale-/Systempräferenz berücksichtigen.

Confirmed recommendations: transit duration from departure; small1/medium2; menu bar fallback to next saved route; removed widget slot asks for replacement; drag reordering with keyboard equivalents. [Current decisions](current-mock.md#confirmed-decisions--december-12-2026) and [coverage sheet](commutepeek-coverage-15.png).
