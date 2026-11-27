import SwiftUI

struct LeaderboardView: View {
    @Environment(AppSession.self) private var session
    @State private var searchText = ""
    @State private var showScoringRules = false

    private var filteredEntries: [LeaderboardEntry] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return session.leaderboard }
        return session.leaderboard.filter { entry in
            entry.camper.name.localizedCaseInsensitiveContains(query) ||
            entry.camper.handle.localizedCaseInsensitiveContains(query) ||
            entry.camper.institution.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if session.leaderboard.isEmpty {
                    ContentUnavailableView(
                        "No Campers Yet",
                        systemImage: "person.3.sequence",
                        description: Text("Campers will appear here in real time once they register or a coach seeds camp data.")
                    )
                } else {
                    List {
                        summarySection

                        if searchText.isEmpty && session.leaderboard.count >= 3 {
                            podiumSection
                        }

                        standingsSection
                    }
                    .listStyle(.insetGrouped)
                    .searchable(text: $searchText, prompt: "Search campers, handles, schools")
                }
            }
            .navigationTitle("Leaderboard")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showScoringRules = true
                    } label: {
                        Image(systemName: "info.circle")
                    }
                    .accessibilityLabel("Scoring Rules")
                }
            }
            .sheet(isPresented: $showScoringRules) {
                ScoringRulesSheet()
            }
        }
    }

    private var summarySection: some View {
        Section {
            HStack(spacing: 12) {
                StatCard(
                    title: "Campers",
                    value: "\(session.leaderboard.count)",
                    systemImage: "person.2.fill",
                    tint: .teal
                )
                StatCard(
                    title: "Contests",
                    value: "\(session.contests.count)",
                    systemImage: "calendar.badge.checkmark",
                    tint: .blue
                )
                StatCard(
                    title: "Sync",
                    value: session.mode == .firebase ? "Live" : "Demo",
                    systemImage: session.mode == .firebase ? "dot.radiowaves.left.and.right" : "sparkles",
                    tint: session.mode == .firebase ? .green : .orange
                )
            }
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
        }
    }

    private var podiumSection: some View {
        Section("Top Performers") {
            let top3 = Array(session.leaderboard.prefix(3))
            HStack(alignment: .bottom, spacing: 10) {
                if top3.count > 1 {
                    podiumCard(entry: top3[1], height: 96)
                }
                podiumCard(entry: top3[0], height: 114)
                if top3.count > 2 {
                    podiumCard(entry: top3[2], height: 86)
                }
            }
            .padding(.vertical, 6)
            .listRowInsets(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
            .listRowBackground(Color.clear)
        }
    }

    private func podiumCard(entry: LeaderboardEntry, height: CGFloat) -> some View {
        NavigationLink {
            CamperDetailView(camper: entry.camper)
        } label: {
            VStack(spacing: 6) {
                AvatarView(initials: entry.camper.initials, hexColor: entry.camper.avatarColorHex, size: 40)
                Text(entry.camper.name.components(separatedBy: " ").first ?? entry.camper.name)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
                RankBadge(rank: entry.standing)
                Text("\(ScoringSystem.formattedMarks(entry.totalMarks)) pts")
                    .font(.caption.weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(.teal)
            }
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .padding(.horizontal, 6)
            .padding(.vertical, 8)
            .background(.background.secondary, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var standingsSection: some View {
        Section("Overall Standings") {
            ForEach(filteredEntries) { entry in
                let isMe = entry.camper.id == session.currentUser?.id
                NavigationLink {
                    CamperDetailView(camper: entry.camper)
                } label: {
                    HStack(spacing: 12) {
                        RankBadge(rank: entry.standing)
                            .frame(width: 58, alignment: .leading)

                        AvatarView(initials: entry.camper.initials, hexColor: entry.camper.avatarColorHex, size: 38)

                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(entry.camper.name)
                                    .font(.subheadline.weight(.semibold))
                                    .lineLimit(1)
                                if isMe {
                                    Text("YOU")
                                        .font(.caption2.weight(.bold))
                                        .foregroundStyle(.teal)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.teal.opacity(0.14), in: Capsule())
                                }
                            }
                            Text(entry.camper.institution.isEmpty ? entry.camper.displayHandle : entry.camper.institution)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 2) {
                            Text(ScoringSystem.formattedMarks(entry.totalMarks))
                                .font(.headline.weight(.bold))
                                .monospacedDigit()
                                .foregroundStyle(.primary)
                            Text("\(entry.contestsAttended) contests")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }
}

#Preview {
    let session = AppSession(repository: InMemoryCampRepository())
    session.enterDemoMode(as: .camper)
    return LeaderboardView()
        .environment(session)
}
