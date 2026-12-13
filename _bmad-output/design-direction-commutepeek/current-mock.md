# CommutePeek – konsolidierter Mock 15

Stand: 12. Dezember 2026. Statischer Designentwurf mit Beispieldaten, keine implementierte Oberfläche.

[Gesamtmock](commutepeek-consolidated-15.png) · [Fehler und Randzustände](commutepeek-errors-15.png) · [Renderquelle](render-consolidated-15.swift)

Quelle: aktueller [Brief 1.5](../brief-commutepeek/brief-commutepeek.md), insbesondere SC-7 bis SC-9, und [MVP-Umsetzungsplan](../initiative-commutepeek-mvp/mvp-implementation-plan.md). Diese Referenz ersetzt frühere widersprüchliche Zwischenstände.

## Historical design direction — superseded where selection is described

The saved-order decision at the end of this document supersedes all earlier favorite, independent-slot and popover selection descriptions.

## Erhaltene Designrichtung

Systemschrift und SF Symbols; konsistente Schriftrollen. Gleichrangige Menüaktionen 14 pt regular, Trennlinie vor Beenden. Kleines Widget ein Ziel, mittleres zwei; diese Größenwahl bleibt ein Vorschlag. Ab 60 Minuten Stunden und Minuten, einschließlich „1 Std. 0 Min.“ für exakt 60 Minuten.

Zielsuche → Treffer mit Adresse auswählen → Anzeigename, Verkehrsmittel und Startpunkt prüfen → speichern. Gemeinsame Radiogruppe „Aktueller Ort“ / „Fester Startpunkt“, Standard aktueller Ort. Feste Ortssuche erscheint eingerückt im selben Formular. Fehlender Standort verhindert das Speichern nicht, nur die Berechnung.

Menüleistenziel direkt über einen separaten Sternbutton pro Zielzeile wählen; Auswahl speichern, Popover offen lassen. Kein neuer Routingabruf nur wegen der Auswahl. Übrige Zeile öffnet die zugehörige Strecke in Apple Karten. Genau ein Stern ist gefüllt. Auswahlform und Fallback bei Entfernen bleiben Gestaltungsvorschläge.

## Fehlerbehandlung – bestätigte Anforderung SC-9

| Zustand je gespeicherter Strecke | Dauer | Herkunft / Startzeit | Status und Zeitpunkt | Trend |
|---|---|---|---|---|
| Aktueller Erfolg | Aktuelle Schätzung | ÖPNV: „Ab Büro um 16:48“ | Eigener letzter erfolgreicher Stand | Nur bei ausreichendem Vergleich |
| Aktualisierung fehlgeschlagen, Vorwert vorhanden | „Zuletzt 28 Min.“; ausdrücklich nicht aktuell | Herkunft bleibt; alte ÖPNV-Uhrzeit entfällt | Konkreter verständlicher Fehler plus „Letzter Erfolg 16:20 · Nicht aktuell“ | Entfällt sofort, unabhängig vom Alter des Vorwerts |
| Fehlgeschlagen ohne Vorwert | „Nicht verfügbar“ | Konfigurierte Herkunft, keine Uhrzeit | Verständlicher Fehler, kein erfolgreicher Stand erfunden | Entfällt |
| Erste Berechnung läuft | „Wird ermittelt …“ | Konfigurierte Herkunft | Noch kein erfolgreicher Stand | Entfällt |
| Veraltet ohne neuen Fehler | Vorwert klar als nicht aktuell | Keine handlungsleitende alte Startzeit | Letzter erfolgreicher Stand + „Veraltet“ | Entfällt |
| Ziel, Modus oder wesentlicher Startort geändert | Keinen Vorwert der vorherigen Strecke übernehmen | Neue Konfiguration | Neu ermitteln | Vergleich zurückgesetzt |

Fehler werden je Ziel isoliert. Eine gültige andere Strecke bleibt aktuell einschließlich Trend und Startzeit. Globalen „Stand“-Zeitpunkt nur verwenden, wenn er tatsächlich für alle angezeigten erfolgreichen Daten gilt; sonst pro Ziel. Ein fehlgeschlagener Versuch ersetzt niemals den Zeitpunkt des letzten Erfolgs.

„Keine Verbindung“ nur bei tatsächlich festgestelltem Verbindungsfehler anzeigen. Ein MapKit-Fehlercode allein beweist das nicht. Sonst „Fahrzeit konnte nicht aktualisiert werden“; technische Details optional im Fehlerdetail. Standortproblem: „Standort nicht verfügbar“, mit Standortzugriff bzw. festem Startpunkt als Abhilfe. Throttling nicht als Offlinefehler darstellen.

Kompakte Menüleiste: Warnsymbol + „Zuletzt 28 Min.“; ohne Vorwert Warnsymbol + „Nicht verfügbar“. Tooltip und direkt geöffnetes Popover nennen konkreten Fehler sowie erfolgreichen Zeitpunkt. Die kompakte Anzeige trägt keine aktuelle Trendfarbe. „Erneut versuchen“ gehört ins Popover, nicht ins Widget; vorhandenes Refreshsymbol hat dieselbe Aktion. Während laufender Anfrage deaktivieren, parallele Anfragen verhindern. Automatische Erholung aktualisiert Dauer, Zustand und gegebenenfalls Startzeit gemeinsam; ein Trend wird nur bei gültigem Vergleich wieder gezeigt.

## ÖPNV: Zeitbedeutung und Datenstand

Startort und Losgehzeit bleiben eine Zeile: „Ab Büro um 16:48“. Abfahrt am Ursprung inklusive Zugang zur ersten Haltestelle, nicht Fahrzeugabfahrt. Fehlend: „Ab Büro · Startzeit nicht verfügbar“. Alt: Herkunft bleibt ohne nutzbare Uhrzeit; Fehler-/Altstatus erklärt den Zustand.

**Designentscheidung für diese Iteration:** Dauer ist die Reisezeit ab der angezeigten Startzeit bis zur Ankunft, einschließlich Fußwegen und fahrplanbedingter Umstiege; anfängliches Warten bis zur Startzeit ist nicht enthalten. Im Popover/Tooltip ausdrücklich „42 Min. ab Startzeit“. Das ist eine konkretisierte Darstellung zur Prüfung, noch keine zusätzliche Nutzerbestätigung. Die Widgets folgen derselben Bedeutung; keine Vermischung mit request-to-arrival. Fehlende Startzeit verhindert nicht automatisch die Anzeige einer unabhängig gültigen Reisedauer.

Winstons [Test](../prototype-plan-commutepeek-feasibility/transit-departure-verification.md) liefert positive Evidenz für eine Bus-/S-Bahn-/Umsteigeverbindung einschließlich Zugang. Nicht mehr pauschal „Machbarkeit offen“ behaupten. Breite Abdeckung und exakte Gehzeit sind nicht bewiesen; dieselbe ETA-Antwort muss beide Werte liefern. Kein zusätzlicher Vorbereitungspuffer. Vergangene Startzeiten nicht als noch nutzbare Verbindung anbieten. Bei Tageswechsel Datum ergänzen.

## Trend

Aktuelle ungerundete Dauer mit Mittel der fünf vorherigen gültigen vergleichbaren Dauern vergleichen, aktuellen Wert ausschließen. T = max(120 Sekunden, 5 % des Mittels). Δ > T: ↑; Δ < −T: ↓; sonst → einschließlich Grenzen. Nach Reset, bei weniger als fünf vorherigen Werten, Fehler oder veralteten Daten kein Pfeil. Alter-, Lücken- und Distanzgrenzen bleiben offen.

Auto: ↑ Orange, ↓ Grün, → Grau; ÖPNV neutral. Bewertet nur kurzfristige Änderung, keine absolute Verkehrslage oder Prognose. Farbe zusätzlich zur Pfeilform. Neu gespeichertes Ziel erhält keinen Trend mit dem ersten Wert. Beide Oberflächen verwenden denselben Vergleich und Datenstand.

## Ergänzte Verwaltungszustände – Vorschläge

Fünf gespeicherte Ziele dargestellt; bei voller Kapazität Hinweis „Maximal 5 Ziele · Zum Hinzufügen ein Ziel entfernen“. Bearbeiten und Entfernen je Ziel. Entfernen mit Bestätigung; bei entferntem Menüleistenziel nächstes vorhandenes Ziel auswählen, bei keinem Ziel nur Appsymbol und Einrichtung anbieten. Widget mit entferntem Ziel fordert eine neue Auswahl; kein stiller Ersatz einer bewusst gewählten Strecke.

Widget-Auswahl im systemeigenen Konfigurationskontext: ein Ziel für klein, erstes und zweites für mittel; unabhängig vom Menüleistenziel. Im mittleren Widget unterschiedliche Ziele wählen. Die Konfigurationszeichnung ist schematisch; native WidgetKit-Bedienung prüfen. Manuelles Sortieren ist noch nicht gestaltet; gespeichert wird zunächst die Reihenfolge der Ziele.

## Grenzen und nächste Prüfung

Statische Renderprüfung, keine funktionale Prüfung. Native Geometrie, Systemtönung, lange Namen, Fokus/VoiceOver, Fünf-Ziele-Popover und Varianten für Dark Mode müssen vor Umsetzung geprüft werden. Keine iOS-Oberfläche: iOS steht nur im späteren Backlog. Aufbewahrungsdauer letzter Erfolge, Neustartverhalten, beweglicher Startort und temporäre Apple-Datenhaltung bleiben offene Entscheidungen; die Darstellung legt diese Regeln nicht stillschweigend fest.

## Zielverwaltung: Iconaktionen
Nutzerwunsch: Textbuttons zum Bearbeiten und Entfernen durch Icons ersetzen. Einheitliche SF Symbols „square.and.pencil“ und „trash“, beide neutral, rechts je Zielzeile. Gleiche getrennte Klickflächen (mindestens 32 × 32 pt als Desktop-Entwurf), keine überlappenden Zeilenaktionen. Tooltip/zugänglicher Name „Ziel bearbeiten: <Name>“ bzw. „Ziel entfernen: <Name>“. Vollständig per Tastatur fokussierbar, Fokus sichtbar; Erklärung nicht nur über Hover. Entfernen weiterhin mit bestehender Bestätigung, rote Destruktivaktion erst dort. Diese Symbole auch im Einrichtungsüberblick verwendet. Bestätigungsdialog behält beschriftete Aktionen.

## Begriffe: Strecke und Zielort
Nutzerkorrektur: Die gespeicherte Kombination aus Startort, Zielort und Verkehrsmittel heißt „Strecke“. Oberfläche: „Strecken“, „Strecke hinzufügen“, „Strecken bearbeiten …“, „Strecke entfernen“, „Angezeigte Strecken“, „Erste Strecke“ / „Zweite Strecke“, „5 von 5 Strecken“. Tooltip/zugänglicher Name der Iconaktionen: „Strecke bearbeiten: <Name>“ / „Strecke entfernen: <Name>“. Auswahl für die Menüleiste entsprechend „In Menüleiste anzeigen: <Streckenname>“. „Ziel“ bleibt korrekt für den tatsächlichen Zielort im Formular: „Ziel suchen“, „Ziel“, „Anderes Ziel suchen“. Frühere Zielverwaltungs-/Menüleistenziel-Formulierungen in diesen Arbeitsnotizen sind in diesem Sinn überholt; technische Bezeichner und der Product Brief wurden nicht geändert.

## Verbindliche Zielsprache: US English
Nutzerpräferenz dauerhaft in AGENTS.md festgehalten: Mock-Oberflächen und Präsentationsbeschriftungen in US English (en-US). Gespräch und Arbeitsnotizen können deutsch bleiben. Gespeicherte „Strecke“ heißt „route“, tatsächlicher Zielort „destination“. Aktuelle Mockfassung 14 übersetzt die Oberfläche einschließlich Fehlertexte, Aktionen, Verwaltung und Zeitdarstellung. Echte Ortsnamen und Adressen bleiben erhalten. Frühere deutsche Copy-Beispiele in dieser Dokumentation beschreiben Semantik und sind keine aktuelle UI-Copy. US-Zeitformat im Mock h:mm AM/PM; in der Umsetzung die tatsächliche Locale-/Systempräferenz berücksichtigen.

## Confirmed decisions — December 12, 2026
The user accepted Sally’s recommendations. These rules supersede earlier proposal/open labels in this document:
- Transit duration starts at the displayed origin departure time, including walking access and transfers, excluding initial waiting before departure. Use the same connection for time and duration.
- Small widget: one route. Medium widget: two independently selected routes. Popover: up to five saved routes. Menu bar: one selected route.
- Removing the menu bar route selects the next remaining route in saved order, wrapping to the first if needed. No remaining route: app icon and Add Route entry point.
- Removing a selected widget route prompts for replacement for that slot; no silent replacement. Other valid slots continue working.
- Saved routes support drag reordering, persisted locally, with accessible Move Up / Move Down alternatives. Reordering does not change the explicitly selected menu bar or widget routes.

[Coverage sheet 15](commutepeek-coverage-15.png) adds first launch, all-five-route popover, permission recovery, drag handles, dark error presentation, monochrome tint study, and long-name handling. Static states only; the tint is illustrative, not an actual system-rendering capture. Names may truncate but departure time and duration remain intact. Full names remain available to assistive technology and tooltips.

Location recovery distinguishes denied permission (Open Location Settings / Edit Route) from temporary unavailability (Try Again / Edit Route); initial permission requests use the native system flow when the user chooses current location. Never imply that the app can grant its own permission. A fixed starting point remains optional; fixed-origin routes remain independent. Prior valid data may be retained only if journey identity remains comparable under the eventual moving-origin policy.

Freshness thresholds, retention lifetime, moving-origin invalidation, restart behavior, and Apple temporary-data policy remain unresolved; acceptance of design recommendations does not settle them. Native layout/keyboard/VoiceOver, real tint behavior, dynamic long strings, and transit coverage still require implementation validation.

## Unified widget gallery entry — December 13, 2026
User requested one widget entry with Small and Medium size options, replacing the separate singular/plural entries. Display name: **CommutePeek**. Small shows one route; Medium shows two distinct independently chosen routes. The optional Second Route control appears only for Medium. This changes gallery organization, not the approved widget layouts or slot behavior. The retained kind/intent/property identities preserve the existing small-widget configuration path; the former standalone medium kind is retired and requires re-adding Medium from the unified entry if used. Cross-kind automatic migration is not promised. See [implementation and native verification](../initiative-commutepeek-mvp/plan-8-refresh-native-widget-discovery.md).

## Confirmed correction — December 13, 2026
The normal native menu replaces the separate window-style popover selector. Edit Routes… explicitly opens/reuses the Routes editor; each editor row has a separate 32 pt favorite star. Exactly one star is filled. Switching it only persists the menu bar selection, leaves the editor open, and displays persistence failures there. Earlier popover-star instructions are superseded. Route/widget clicks open Maps only, with captured-origin and identity fences preserved; startup, URL launch and Dock reopen never automatically open route management. Unavailable widget content has no management fallback link. Native Edit Widget still configures independent Small/Medium slots.

## Large widget — December 13, 2026
[Design 16](large-widget-design-16.md) / [visual board](commutepeek-large-16.png) provides the five-row hierarchy implemented as another size of the static CommutePeek entry. Large follows all saved routes, up to five, in persisted order; Small uses the first route and Medium the first two. Rows retain independent status/timestamps and guarded Maps-only links. Initial calculation uses Loading... consistently with current UI. Native gallery availability, tint and VoiceOver require separate verification; static design and synthetic renders do not prove these.

## Current saved-order decision — December 13, 2026
No favorite, star, route-selector popover or widget route chooser. The first saved route appears in the menu bar and Small widget; Medium shows the first two in saved order; Large shows every saved route, up to five, with no blank slots. Reordering in Edit Routes… controls every surface. Deletion promotes the remaining routes naturally. With one saved route, Medium’s second row says to add another using Edit Routes… in the CommutePeek menu. With none, setup guidance points to the same explicit menu action. Existing widget placements use current order and ignore former per-instance choices. Native static widget configuration retains the unified gallery kind and Small/Medium layouts and adds Large. This supersedes both the earlier independent-selection decisions and the interim editor-favorite correction above. Maps-only clicks and explicit reusable editor management remain required.
