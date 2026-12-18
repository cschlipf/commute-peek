import AppIntents
import Foundation

extension Notification.Name {
    static let showWidgetMenu = Notification.Name("CommutePeek.showWidgetMenu")
}

/// Shared by the host and widget; execution occurs in the host process.
struct ShowWidgetMenuIntent: AppIntent {
    static let title: LocalizedStringResource = "Show CommutePeek Menu"
    static let openAppWhenRun = true
    @MainActor func perform() async throws -> some IntentResult {
        NotificationCenter.default.post(name: .showWidgetMenu, object: nil)
        return .result()
    }
}
