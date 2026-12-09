import SwiftUI

@main
struct VyrbeiOSApp: App {
    @StateObject private var player = AudioEngine.shared
    @StateObject private var registry = SourceRegistry.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(player)
                .environmentObject(registry)
                .preferredColorScheme(.dark)
        }
    }
}
