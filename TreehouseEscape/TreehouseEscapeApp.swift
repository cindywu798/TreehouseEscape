import SwiftUI

@main
struct TreehouseEscapeApp: App {
    @StateObject private var store = TreehouseStore()
    @StateObject private var doors = HundredDoorsStore()

    var body: some Scene {
        WindowGroup {
            KidsContentView()
                .environmentObject(store)
                .environmentObject(doors)
                .preferredColorScheme(.light)
                .onAppear {
                    #if DEBUG
                    configureDemoIfRequested()
                    #endif
                }
        }
    }

    #if DEBUG
    private func configureDemoIfRequested() {
        let args = ProcessInfo.processInfo.arguments
        guard let idx = args.firstIndex(of: "-screenshotScreen"), idx + 1 < args.count else { return }
        store.configureDemoScreenshotScene(args[idx + 1])
    }
    #endif
}
