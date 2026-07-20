import SwiftUI

@main
struct EmojiBoardApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear(perform: runSelfTestIfRequested)
        }
    }

    // Simulator-only harness: EMOJI_SELFTEST=1 replays a burst of appends
    // through the same path a grid tap uses, so strip updates can be
    // verified from the command line without touching the screen.
    private func runSelfTestIfRequested() {
        #if DEBUG
        guard ProcessInfo.processInfo.environment["EMOJI_SELFTEST"] == "1" else { return }
        let samples = Array(repeating: ["😀", "🐶", "🍕", "⚽", "❤️", "🚗", "🌟", "🦄"], count: 3).flatMap { $0 }
        for (i, emoji) in samples.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0 + Double(i) * 0.15) {
                PickedStore.shared.append(emoji)
            }
        }
        #endif
    }
}
