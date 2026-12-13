# CommutePeek

CommutePeek is an experiment in building a native macOS commute utility with AI and the BMAD framework. The idea is to show travel-time estimates for saved routes in the menu bar and desktop widgets, using Apple MapKit for driving and public transport and Apple Maps for journey details.

This project grew out of a personal test drive of BMAD to explore how an AI-generated app takes shape—from research and product discovery through design, planning, and working feasibility prototypes. **It is still undecided whether CommutePeek will become a supported application.** There is no commitment to public releases, ongoing maintenance, or user support.

## Current state

The repository contains a native route-management app, a tested shared result model, planning artifacts, design mockups, research, and experimental Swift code. The product app saves configuration and produces bounded real Apple estimates; a persisted menu bar choice, up-to-five-route popover, and configurable small/medium WidgetKit extension are implemented. The native feasibility spike explores a menu bar companion, WidgetKit integration, travel-time estimates, location handling, recent trends, and transit departure times. It is a disposable prototype, not a finished implementation of the planned app.

The product brief and tickets describe intended behavior; they do not mean every feature is implemented. Verification notes record what was tested and what remains uncertain. In particular, the planned handling of a failed refresh while retaining the last successful estimate is not yet implemented in the spike.

The product was originally called **Commuter**. Repository artifacts now use **CommutePeek**; existing screenshots and historical verification records may still show the working title. The prototype retains its original bundle, App Group, URL-scheme, and widget identity values for compatibility with the existing development installation.

## Repository contents

| Path | Contents |
| --- | --- |
| [`spikes/commutepeek-feasibility/`](spikes/commutepeek-feasibility/) | Experimental Swift code: a MapKit command-line probe (`main.swift`), a WidgetKit compile fixture (`WidgetCompileCheck.swift`), and the native prototype. |
| [`spikes/commutepeek-feasibility/native/`](spikes/commutepeek-feasibility/native/) | SwiftUI host, WidgetKit extension, shared models, location handling, synthetic self-checks, Xcode project, entitlements, and build/check scripts. Its [README](spikes/commutepeek-feasibility/native/README.md) explains setup and limitations. |
| [`_bmad-output/brief-commutepeek/`](_bmad-output/brief-commutepeek/) | Product brief covering the problem, proposed scope, requirements, and open decisions. |
| [`_bmad-output/design-direction-commutepeek/`](_bmad-output/design-direction-commutepeek/) | Design direction, UI mockups, Swift rendering scripts, and working iterations. [`current-mock.md`](_bmad-output/design-direction-commutepeek/current-mock.md) tracks the current design and its decisions. |
| [`_bmad-output/prototype-plan-commutepeek-feasibility/`](_bmad-output/prototype-plan-commutepeek-feasibility/) | Feasibility plans, findings, screenshots, and verification records for routing, widgets, location, freshness, failures, and related behavior. |
| [`_bmad-output/initiative-commutepeek-mvp/`](_bmad-output/initiative-commutepeek-mvp/) | MVP initiative, implementation plan, and tickets for turning the experiment into a personal-use app. |
| [`_bmad-output/research-german-public-transport-apis/`](_bmad-output/research-german-public-transport-apis/) | Public transport API research, provider notes, and supporting claims. |
| [`_bmad-output/brainstorm-product-names/`](_bmad-output/brainstorm-product-names/) | Product naming exploration. |
| [`_bmad-output/`](_bmad-output/) | Also contains focused implementation and verification plans at the top level. Some working notes are in German. |
| [`.agents/skills/`](.agents/skills/) | Project-installed BMAD skills, agent instructions, templates, and supporting resources. |
| [`_bmad/`](_bmad/) | BMAD project configuration, helper scripts, customization area, and local generated render cache. User settings and render-cache contents are ignored by Git. |
| [`skills-lock.json`](skills-lock.json) | Lock file recording installed skills and their sources. |
| [`AGENTS.md`](AGENTS.md) | Instructions for AI agents working in this repository, including terminology, mockup language, and specialist portraits. |
| [`.gitignore`](.gitignore) | Excludes local settings, environment files, caches, Xcode user state, and build output. |
| [`LICENSE`](LICENSE) | MIT license. |

## Exploring the project

Start with the [product brief](_bmad-output/brief-commutepeek/brief-commutepeek.md), the [current mockup notes](_bmad-output/design-direction-commutepeek/current-mock.md), and the [MVP implementation plan](_bmad-output/initiative-commutepeek-mvp/mvp-implementation-plan.md). Consult the feasibility records for evidence behind technical decisions and their limits.

To explore the native prototype, follow its [setup and build instructions](spikes/commutepeek-feasibility/native/README.md). It requires macOS and Xcode; signing and App Group configuration currently reference the original development setup and need adjustment for another developer's team. This is not a ready-to-install release.

## Product route-management app

The separate product host implements saved route configuration: native Apple place search, explicit driving/transit selection, current or fixed origins, up to five routes, editing, confirmed removal, and persisted drag/keyboard ordering. An app-owned producer calculates sequential estimates, refreshing every five minutes while awake and after wake. The popover shows up to five saved routes in saved order. Separate stars persist the menu bar choice without refreshing estimates; other row clicks open that route in Maps. A single CommutePeek gallery entry offers Small (one route) and Medium (two distinct routes), independently of the menu bar. Only explicit current-origin selection/save requests location permission; saving remains possible without it.

On macOS 14 or later with Xcode installed:

```sh
scripts/build-app.sh
scripts/install-app.sh
open ~/Applications/CommutePeek.app
```

The script builds the product Xcode project with embedded small and medium widgets, signed using the configured free Personal Team (`HFK5RUX923`). Override with `scripts/build-app.sh DEVELOPMENT_TEAM=YOURTEAM`. `scripts/build-app.sh CODE_SIGNING_ALLOWED=NO` checks unsigned assembly only. `scripts/install-app.sh` verifies the development signature and installs to `~/Applications/CommutePeek.app`; it never replaces the signature with ad-hoc signing. It neither installs over nor modifies the disposable spike. Product bundle identity is `de.cschlipf.CommutePeek`.

Configuration is versioned JSON at `~/Library/Application Support/CommutePeek/routes.json`. Writes replace the file atomically. An unreadable or invalid configuration is preserved, mutations are blocked, and the window offers Try Again. A failed write leaves saved in-memory routes and committed-change notifications unchanged. Only route configuration, stable route/comparison identities and list order are stored; there are no estimates, current coordinates or history. Keep a copy of this file if you want to back up routes.

Use the reorder menu beside each route for keyboard-accessible Move Up / Move Down. Edit and remove have separate neutral icon buttons with route-specific accessible names. Run deterministic model, draft and controlled-search tests with:

```sh
env DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test
```

Native search depends on Apple's service availability. Synthetic tests do not establish native focus, VoiceOver, drag behavior, or live search acceptance; native observations are recorded separately in the story plan. Apple display/cache applicability remains an open project question.

## Bounded real estimates

The producer preserves comparable last success separately from failures, resets short-lived trend warmup when comparison breaks, and publishes one atomic backup-excluded session snapshot in the product App Group’s `Library/Caches/CommutePeek/results.json`. Results are current through600s and removed at1800s from successful request start. Relaunch resets all transient data. See the [single sharing contract](_bmad-output/initiative-commutepeek-mvp/tickets/epic-shared-estimates/result-sharing-contract.md) for APIs, exact boundaries, reader validation and observed versus synthetic evidence. Publication errors are exposed by the producer. The host mirrors committed saved configuration to the group’s separate `Library/Application Support/CommutePeek/configuration.json`, which remains eligible for backup. No captured current coordinates enter either shared file. Missing group access is an explicit error with no private-directory fallback. The host remains non-sandboxed and preserves the original route configuration path.

A bounded public Stuttgart Hauptbahnhof → Flughafen diagnostic succeeded for native driving and transit; no live ETA history was stored. Permission flows, real five-route/sleep-wake/outage regressions and daily-use acceptance remain unverified. Apple display/cache/derived-data applicability remains unresolved under the existing legal deferral; no supported-release clearance is claimed.

## First glance surfaces

The menu bar/popover and native small widget use the model’s shared projection and formatting. The widget is configured through Edit Widget; a deleted selection asks for replacement and never silently switches routes. It performs no routing or location requests. Both surfaces re-read the authoritative session and current route revision, reject old-session entries, and suppress expired duration/trend/departure. Timelines request the stale, departure and expiry boundaries; macOS decides when widgets actually render.

Widget Maps links contain only route/revision/session/request identity. The host checks the exact retained result and resolves captured current-origin coordinates from host memory; an obsolete link asks for refresh. Fixed-origin journeys retain their saved endpoints. Maps may recalculate directions. No click-time location substitution is used.

Product identities are `de.cschlipf.CommutePeek`, `de.cschlipf.CommutePeek.widget`, URL scheme `commutepeek`, widget kind `CommutePeekSmall` (Small and Medium families), and group `$(DEVELOPMENT_TEAM).de.cschlipf.CommutePeek`. They do not reuse the spike’s identities. The extension is sandboxed without network or location entitlements. Tests use temporary synthetic fixtures; successful compilation/signing does not prove widget registration or rendering. See the first-glance story plan for observed native evidence and remaining limits.

For read-only owning-process storage diagnostics, run `~/Applications/CommutePeek.app/Contents/MacOS/CommutePeek --diagnose-sharing`. It exits before starting a producer and reports only availability flags/counts, with no route endpoints or estimate payload. The read-only diagnostic does not establish UI acceptance. Native gallery and two-route Medium rendering were subsequently verified in the [widget discovery fix record](_bmad-output/initiative-commutepeek-mvp/plan-8-refresh-native-widget-discovery.md).

## Independent route selections

The menu bar stores its explicit route identity in a separate atomic `~/Library/Application Support/CommutePeek/menu-selection.json` file. No selection is stored in the temporary result snapshot or widget configuration. New setup defaults to the first saved route; reorder/rename preserves the explicit identity. Deleting the selected route chooses the next surviving route in the old saved order, wrapping to the first. With no routes only the app symbol and Add Route entry remain. Load/write failures are visible; a failed write does not claim a changed choice. A corrupt file is preserved until the user explicitly selects a star.

Each widget uses macOS Edit Widget. The retained `CommutePeekSmall` kind now offers both Small and Medium sizes in one **CommutePeek** entry. `RouteIntent.route` retains its existing identity; the optional Second Route parameter is shown only for Medium. Resizing keeps the first selection, while Medium asks for a second route rather than silently selecting one. Medium retains a separate Maps link per valid row. The former standalone `CommutePeekMedium` kind is no longer offered: if you added that legacy entry, add Medium from the unified CommutePeek entry and select its two routes again. There is no automatic cross-kind migration. Missing selections request replacement only in their slot. A repeated second route asks for a different selection; valid slots never move or silently substitute another route. Producer/configuration publication requests reloads for the shared widget kind; menu star changes do neither routing nor widget reloads. Long origins truncate separately from departure labels, with full route/origin/status accessible text.

Controlled tests cover selection restart/reorder/deletion/wrap, atomic storage and failures, independent/duplicate/missing widget slots, five mixed route states, and a controller assertion that star switching causes no provider calls, snapshot publication or result changes. These fixtures do not establish five real configured routes, native layout, VoiceOver/focus, dark/tint rendering, widget registration or actual WidgetKit delivery timing. Native checks now confirm the unified gallery sizes, an existing Small selection, Medium configuration and populated two-route rendering. Full drag/VoiceOver and broader lifecycle checks remain open; personal routes are not changed by these tests. Daily-use acceptance and Apple display/cache permission remain deferred.

Development updates that change widget families or intent metadata must increment the shared `CURRENT_PROJECT_VERSION` in the Xcode project. Both host and extension expand that same build number. The installer preserves the development signature and force-updates Launch Services registration for the installed app only; it does not clear global caches or remove widgets. Launch the installed host after updating, then check the native gallery. Declaration/build success alone does not establish gallery visibility.
