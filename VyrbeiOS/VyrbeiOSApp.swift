import SwiftUI

@main
struct TodayApp: App {
    @StateObject private var player = AudioEngine.shared
    @StateObject private var registry = SourceRegistry.shared
    @StateObject private var settings = AppSettings.shared
    @StateObject private var library = LibraryViewModel.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(player)
                .environmentObject(registry)
                .environmentObject(settings)
                .environmentObject(library)
                .preferredColorScheme(.dark)
        }
    }
}
