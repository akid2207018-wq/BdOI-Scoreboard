import SwiftUI

struct ContentView: View {
    @Environment(AppSession.self) private var session

    var body: some View {
        Group {
            if session.isRestoringSession {
                VStack(spacing: 12) {
                    ProgressView()
                    Text("Loading BdOI Camp...")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            } else if session.isAuthenticated {
                TabView {
                    LeaderboardView()
                        .tabItem {
                            Label("Leaderboard", systemImage: "trophy.fill")
                        }

                    ContestsView()
                        .tabItem {
                            Label("Contests", systemImage: "flag.checkered")
                        }

                    ProfileView()
                        .tabItem {
                            Label("Profile", systemImage: "person.crop.circle.fill")
                        }
                }
                .tint(.teal)
            } else {
                LoginView()
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(AppSession(repository: InMemoryCampRepository()))
}
