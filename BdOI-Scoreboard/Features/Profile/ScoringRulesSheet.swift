import SwiftUI

struct ScoringRulesSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(ScoringSystem.name)
                            .font(.headline)
                        Text("Every daily contest rank is automatically converted to standardized camp marks. Accumulated marks determine the real-time overall leaderboard.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }

                Section("Rank-to-Marks Scale") {
                    ForEach(ScoringSystem.predefinedTable, id: \.rank) { item in
                        HStack {
                            RankBadge(rank: item.rank)
                            Spacer()
                            Text("\(ScoringSystem.formattedMarks(item.marks)) marks")
                                .font(.subheadline.weight(.semibold))
                                .monospacedDigit()
                        }
                    }

                    HStack {
                        Text("Rank 16+")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("−2 per rank (min \(ScoringSystem.formattedMarks(ScoringSystem.minimumParticipationMarks)) marks)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Scoring Rules")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    ScoringRulesSheet()
}
