import SwiftUI
import CommutePeekModel

@main struct CommutePeekApp: App {
    @State private var store = RouteStore()
    var body: some Scene {
        Window("Routes — CommutePeek", id: "routes") {
            RoutesView(store: store)
        }.defaultSize(width: 640, height: 520)
    }
}
