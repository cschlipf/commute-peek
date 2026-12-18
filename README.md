# CommutePeek

CommutePeek is an experiment in building a native macOS commute utility with AI and the BMAD framework. The idea is to show travel-time estimates for saved routes in the menu bar and desktop widgets, using Apple MapKit for driving and public transport and Apple Maps for journey details.

This project grew out of a personal test drive of BMAD to explore how an AI-generated app takes shape—from research and product discovery through design, planning, and working feasibility prototypes. **It is still undecided whether CommutePeek will become a supported application.** There is no commitment to public releases, ongoing maintenance, or user support.

## Current state

The repository contains a native route-management app, a tested shared result model, planning artifacts, design mockups, research, and experimental Swift code. The product app saves configuration and produces bounded real Apple estimates; an order-based menu bar display, native menu, and order-based Small/Medium/Large WidgetKit extension are implemented. The native feasibility spike explores a menu bar companion, WidgetKit integration, travel-time estimates, location handling, recent trends, and transit departure times. It is a disposable prototype, not a finished implementation of the planned app.

The product brief and tickets describe intended behavior; they do not mean every feature is implemented. Verification notes record what was tested and what remains uncertain. In particular, the planned handling of a failed refresh while retaining the last successful estimate is not yet implemented in the spike.

The product was originally called **Commuter**. Repository artifacts now use **CommutePeek**; existing screenshots and historical verification records may still show the working title. The prototype retains its original bundle, App Group, URL-scheme, and widget identity values for compatibility with the existing development installation.

## Widget previews

Small shows the first saved route, Medium the first two, and Large up to five. These images use sample data rendered from the app's actual SwiftUI views; macOS controls the final WidgetKit background, tint and margins.

The Large widget's top-right **⋯** button opens a menu with **Edit Routes…** and **Refresh Routes**. Route rows open the matching journey in Apple Maps.

| Small | Medium | Large |
| --- | --- | --- |
| <img src="docs/screenshots/widget-small.png" alt="Small widget showing a 42-minute drive to Office" width="170"> | <img src="docs/screenshots/widget-medium.png" alt="Medium widget showing Office and a transit journey to Library" width="364"> | <img src="docs/screenshots/widget-large.png" alt="Large widget showing three sample routes and the route-actions menu button" width="358"> |

Regenerate the previews with `scripts/check-widget-renders.sh /tmp/commutepeek-widget-renders`; copy the three `readme-*.png` outputs into [`docs/screenshots/`](docs/screenshots/).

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

The separate product host implements saved route configuration: native Apple place search, explicit driving/transit selection, current or fixed origins, up to five routes, editing, confirmed removal, and persisted drag/keyboard ordering. An app-owned producer calculates sequential estimates, refreshing every five minutes while awake and after wake. The native menu offers up to five Maps actions in saved order. Edit Routes… explicitly opens one reusable editor. Saved order controls every surface: the menu bar and Small use the first route; Medium uses the first two; Large shows all saved routes, up to five. Startup, Dock reopen and widget links do not open the editor. A single CommutePeek gallery entry offers Small (one route) and Medium (the first two saved routes), and Large (all saved routes, up to five). Only explicit current-origin selection/save requests location permission; saving remains possible without it.

On macOS 14 or later with Xcode installed:

```sh
scripts/build-app.sh
scripts/install-app.sh
open ~/Applications/CommutePeek.app
```

The script builds the product Xcode project with embedded Small, Medium and Large widgets, signed using the configured free Personal Team (`HFK5RUX923`). Override with `scripts/build-app.sh DEVELOPMENT_TEAM=YOURTEAM`. `scripts/build-app.sh CODE_SIGNING_ALLOWED=NO` checks unsigned assembly only. `scripts/install-app.sh` verifies the development signature and installs to `~/Applications/CommutePeek.app`; it never replaces the signature with ad-hoc signing. It neither installs over nor modifies the disposable spike. Product bundle identity is `de.cschlipf.CommutePeek`.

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

The menu bar/menu and native small widget use the model’s shared projection and formatting. The static widget follows saved route order on every render, including existing placements that previously had per-widget selections. It performs no routing or location requests. Both surfaces re-read the authoritative session and current route revision, reject old-session entries, and suppress expired duration/trend/departure. Timelines request the stale, departure and expiry boundaries; macOS decides when widgets actually render.

Widget Maps links contain only route/revision/session/request identity. The host checks the exact retained result and resolves captured current-origin coordinates from host memory; an obsolete link asks for refresh. Fixed-origin journeys retain their saved endpoints. Maps may recalculate directions. No click-time location substitution is used.

Product identities are `de.cschlipf.CommutePeek`, `de.cschlipf.CommutePeek.widget`, URL scheme `commutepeek`, widget kind `CommutePeekSmall` (Small, Medium and Large families), and group `$(DEVELOPMENT_TEAM).de.cschlipf.CommutePeek`. They do not reuse the spike’s identities. The extension is sandboxed without network or location entitlements. Tests use temporary synthetic fixtures; successful compilation/signing does not prove widget registration or rendering. See the first-glance story plan for observed native evidence and remaining limits.

For read-only owning-process storage diagnostics, run `~/Applications/CommutePeek.app/Contents/MacOS/CommutePeek --diagnose-sharing`. It exits before starting a producer and reports only availability flags/counts, with no route endpoints or estimate payload. The read-only diagnostic does not establish UI acceptance. Native gallery and two-route Medium rendering were subsequently verified in the [widget discovery fix record](_bmad-output/initiative-commutepeek-mvp/plan-8-refresh-native-widget-discovery.md).

## Ordered route displays

Saved route order determines all displays: the menu bar and Small widget show the first route; Medium shows the first two; Large shows all saved routes, up to five. Reorder routes in Edit Routes… using drag or Move Up / Move Down. Reordering publishes current shared configuration and reloads the unified widget kind without requesting new estimates or resetting comparable results. Deleting a route naturally promotes the remaining ordered routes. With one route, Medium’s second row explains how to add another; with none, all widget sizes point to Edit Routes… in the CommutePeek menu.

The retained `CommutePeekSmall` kind offers Small, Medium and Large in one **CommutePeek** entry using static configuration. Existing placements ignore their former App Intent selections; there are no First/Second Route chooser fields. Cached timeline entries contain only date and session, so each render resolves positions from one current configuration read. Each valid Medium/Large row retains a guarded Maps link. The obsolete menu-selection file is ignored and left untouched. Long origins truncate separately from departure labels, with full route/origin/status accessible text.

Controlled tests cover zero/one/two/five routes, reorder/restart/deletion, revision/session fences, captured origins, and reordering without provider calls. Synthetic renders cover setup, second-row guidance, errors and next-day origins. These do not establish native layout, VoiceOver/focus, dark/tint rendering, widget registration or actual WidgetKit delivery timing. Daily-use acceptance and Apple display/cache permission remain deferred. Earlier independent-choice native checks in the linked discovery record describe the superseded App Intent configuration.

The installer stages and verifies a complete bundle before replacing the installed copy, so retired widget-configuration metadata is not carried forward by an overlay. It restores the prior bundle if replacement/registration fails. Saved routes and widget placements live outside the app bundle and are not deleted.
