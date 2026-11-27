import SwiftUI
import FirebaseCore

@main
struct BdOI_ScoreboardApp: App {
    @State private var session: AppSession

    init() {
        FirebaseApp.configure()
        _session = State(initialValue: AppSession())
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(session)
                .task {
                    await session.restoreSessionIfNeeded()
                }
        }
    }
}
