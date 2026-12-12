# Public transport API selection

Decision: choose the simplest credible transit source for a macOS commute widget, starting in greater Stuttgart and allowing later expansion across Germany.

Agreed requirements: car and public transport selectable per destination; optional fixed origin, otherwise current location; five-minute data refresh target; desktop WidgetKit widget and menu bar interface; Apple Maps handoff; possible later distribution. Prefer free access and no historical tracking database.

Hard gates: journey planning from coordinates, available real-time predictions and planned times, documented access for an independent app. Missing real-time data must remain distinguishable from on-time service.

Preferences: simplicity 35%, Stuttgart suitability 30%, Germany expansion 20%, cost 15%. These are analyst weights, not user-approved numeric priorities. Do not select solely on a weighted total when a hard gate is unconfirmed.

Method: focused technical selection using official web documentation. Quick, straightforward, sequential acquisition; no research fan-out. Existing user instruction authorizes the agreed comparison. Screen regional open services, national/commercial services and community alternatives. No signup, contact, paid calls or implementation. Save report and evidence locally. Native API behavior and representative route accuracy remain untested.
