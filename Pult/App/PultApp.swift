import SwiftUI

@main
struct PultApp: App {
    @StateObject private var model = AppModel.live()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase == .active {
                        model.sceneDidBecomeActive()
                    }
                }
        }
    }
}
