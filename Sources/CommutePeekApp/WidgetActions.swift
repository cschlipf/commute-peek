import AppIntents
import Foundation

extension Notification.Name {
    static let editWidgetRoutes = Notification.Name("CommutePeek.widget.editRoutes")
    static let refreshWidgetRoutes = Notification.Name("CommutePeek.widget.refreshRoutes")
}

/// Compiled into host and widget. Foreground execution delivers to the existing
/// host controller; the extension never constructs a provider or writes results.
struct EditWidgetRoutesIntent: AppIntent {
    static let title: LocalizedStringResource = "Edit Routes"
    static let openAppWhenRun = true
    @MainActor func perform() async throws -> some IntentResult {
        NotificationCenter.default.post(name: .editWidgetRoutes, object: nil)
        return .result()
    }
}
struct RefreshWidgetRoutesIntent: AppIntent {
    static let title: LocalizedStringResource = "Refresh Routes"
    static let openAppWhenRun = true
    @MainActor func perform() async throws -> some IntentResult {
        NotificationCenter.default.post(name: .refreshWidgetRoutes, object: nil)
        return .result()
    }
}
