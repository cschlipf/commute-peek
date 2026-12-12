import SwiftUI
import CommutePeekModel

@main struct CommutePeekApp: App {
    @NSApplicationDelegateAdaptor(ProducerController.self) private var controller
    var body: some Scene {
        Window("Routes — CommutePeek", id: "routes") {
            RoutesView(store: controller.store)
        }.defaultSize(width: 640, height: 520)
    }
}
