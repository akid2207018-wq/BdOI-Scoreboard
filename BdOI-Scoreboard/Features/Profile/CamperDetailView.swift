import SwiftUI
import Charts

struct CamperDetailView: View {
    @Environment(AppSession.self) private var session
    let camper: Camper

    private var entry: LeaderboardEntry? {
        session.leaderboard.first(where: { $0.camper.id == camper.id })
    }

    private var history: [(contest: Contest, result: ContestResult)] {
        session.results(for: camper.id)
    }

    var body: some View {
        List {
            profileHeaderSection
            kpiSection
            if !history.isEmpty {
                chartSection
            }
            historySection
        }
        .listStyle(.insetGrouped)
        .navigationTitle(camper.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var profileHeaderSection: some View {
        Section {
            HStack(spacing: 14) {
                AvatarView(initials: camper.initials, hexColor: camper.avatarColorHex, size: 58)
                VStack(alignment: .leading, spacing: 4) {
                    Text(camper.name)
                        .font(.title3.weight(.bold))
                    Text(camper.displayHandle)
                        .font(.subheadline)
                        .foregroundStyle(.teal)
                    if !camper.institution.isEmpty {
                        Label(camper.institution, systemImage: "building.columns")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Text(camper.batch)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 4)
        }
    }

    private var kpiSection: some View {
        Section("Performance Summary") {
            let standingText = entry.map { "#\($0.standing)" } ?? "—"
            let totalMarksText = entry.map { ScoringSystem.formattedMarks($0.totalMarks) } ?? "0"
            let bestRankText = entry?.bestRank.map { "#\($0)" } ?? "—"
            let avgRankText = entry?.averageRank.map { String(format: "%.1f", $0) } ?? "—"

            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    StatCard(title: "Standing", value: standingText, systemImage: "trophy.fill", tint: .orange)
                    StatCard(title: "Total Marks", value: totalMarksText, systemImage: "sum", tint: .teal)
                }
                HStack(spacing: 10) {
                    StatCard(title: "Best Rank", value: bestRankText, systemImage: "arrow.up.circle.fill", tint: .green)
                    StatCard(title: "Avg Rank", value: avgRankText, systemImage: "chart.line.uptrend.xyaxis", tint: .blue)
                }
            }
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
        }
    }

    private var chartSection: some View {
        Section("Daily Marks Progression") {
            Chart {
                ForEach(history, id: \.result.id) { item in
                    AreaMark(
                        x: .value("Day", "D\(item.contest.dayNumber)"),
                        y: .value("Marks", item.result.computedMarks)
                    )
                    .foregroundStyle(Color.teal.opacity(0.18).gradient)

                    LineMark(
                        x: .value("Day", "D\(item.contest.dayNumber)"),
                        y: .value("Marks", item.result.computedMarks)
                    )
                    .foregroundStyle(Color.teal)
                    .lineStyle(StrokeStyle(lineWidth: 2.5))

                    PointMark(
                        x: .value("Day", "D\(item.contest.dayNumber)"),
                        y: .value("Marks", item.result.computedMarks)
                    )
                    .foregroundStyle(Color.teal)
                    .annotation(position: .top) {
                        Text(ScoringSystem.formattedMarks(item.result.computedMarks))
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .chartYScale(domain: 0...110)
            .frame(height: 190)
            .padding(.vertical, 8)
        }
    }

    private var historySection: some View {
        Section("Contest History") {
            if history.isEmpty {
                Text("No contest results recorded yet.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(history.reversed(), id: \.result.id) { item in
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color.teal.opacity(0.12))
                            Text("D\(item.contest.dayNumber)")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.teal)
                        }
                        .frame(width: 38, height: 38)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.contest.title)
                                .font(.subheadline.weight(.semibold))
                                .lineLimit(1)
                            Text(item.contest.date.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 3) {
                            RankBadge(rank: item.result.rank)
                            Text("\(ScoringSystem.formattedMarks(item.result.computedMarks)) pts")
                                .font(.caption.weight(.bold))
                                .monospacedDigit()
                                .foregroundStyle(.teal)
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
    return NavigationStack {
        CamperDetailView(camper: SampleData.campers[0])
    }
    .environment(session)
}
