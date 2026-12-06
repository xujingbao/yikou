import SwiftUI

@main
struct YikouMobileApp: App {
    @StateObject private var model = MobileBreathModel.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            HomeView(model: model)
                .onOpenURL { url in
                    if url.scheme == "yikou", url.host == "start" {
                        model.begin()
                    }
                }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background, model.running {
                model.stop()
            }
        }
    }
}
