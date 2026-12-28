import SwiftUI
import BopomofoCore

/// Shared reactive wrapper around `MasteryStore` so all views update immediately.
@MainActor
final class AppState: ObservableObject {
    let masteryStore = MasteryStore()
    @Published var revision: Int = 0

    func refresh() {
        revision += 1
    }
}

@main
struct BopomofoKidsApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var speechService = SpeechService()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(appState)
                .environmentObject(speechService)
        }
    }
}
