import SwiftUI

struct RecordRanksView: View {
    @Environment(AppSession.self) private var session
    @Environment(\.dismiss) private var dismiss

    let contest: Contest

    @State private var ranksByCamperID: [String: Int] = [:]
    @State private var isSaving = false
    @State private var errorText: String?

    private var campersList: [Camper] {
        session.campers
            .filter { $0.role == .camper }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    private var duplicateRanks: Set<Int> {
        let values = ranksByCamperID.values
        var seen = Set<Int>()
        var dups = Set<Int>()
        for val in values {
            if !seen.insert(val).inserted {
                dups.insert(val)
            }
        }
        return dups
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(contest.title)
                                .font(.headline)
                            Text("Ranks automatically convert to marks via BdOI scale")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                }

                if !duplicateRanks.isEmpty {
                    Section {
                        Label(
                            "Duplicate ranks detected: \(duplicateRanks.sorted().map { "#\($0)" }.joined(separator: ", ")). Adjust if unintentional.",
                            systemImage: "exclamationmark.triangle.fill"
                        )
                        .font(.footnote)
                        .foregroundStyle(.orange)
                    }
                }

                Section("Camper Ranks") {
                    if campersList.isEmpty {
                        Text("No campers registered yet.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(campersList) { camper in
                            camperRankRow(camper)
                        }
                    }
                }

                if let errorText {
                    Section {
                        Text(errorText)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Record Ranks")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await save() }
                    }
                    .disabled(isSaving)
                }
            }
            .onAppear {
                loadExistingRanks()
            }
        }
    }

    private func camperRankRow(_ camper: Camper) -> some View {
        let assignedRank = ranksByCamperID[camper.id]
        let isDuplicate = assignedRank.map { duplicateRanks.contains($0) } ?? false

        return HStack(spacing: 12) {
            AvatarView(initials: camper.initials, hexColor: camper.avatarColorHex, size: 36)

            VStack(alignment: .leading, spacing: 2) {
                Text(camper.name)
                    .font(.subheadline.weight(.semibold))
                if let rank = assignedRank {
                    Text("Marks: \(ScoringSystem.formattedMarks(ScoringSystem.marks(forRank: rank))) pts")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(isDuplicate ? .orange : .teal)
                } else {
                    Text("Not ranked")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Picker("Rank", selection: Binding(
                get: { ranksByCamperID[camper.id] ?? 0 },
                set: { newValue in
                    if newValue == 0 {
                        ranksByCamperID.removeValue(forKey: camper.id)
                    } else {
                        ranksByCamperID[camper.id] = newValue
                    }
                }
            )) {
                Text("Absent").tag(0)
                ForEach(1...max(20, campersList.count), id: \.self) { rank in
                    Text("#\(rank)").tag(rank)
                }
            }
            .pickerStyle(.menu)
            .tint(isDuplicate ? .orange : .teal)
        }
    }

    private func loadExistingRanks() {
        let existing = session.results.filter { $0.contestId == contest.id }
        var map: [String: Int] = [:]
        for item in existing {
            map[item.camperId] = item.rank
        }
        ranksByCamperID = map
    }

    private func save() async {
        isSaving = true
        errorText = nil
        defer { isSaving = false }

        do {
            try await session.saveContestRanks(contest: contest, rankByCamperID: ranksByCamperID)
            dismiss()
        } catch {
            errorText = error.localizedDescription
        }
    }
}

#Preview {
    let session = AppSession(repository: InMemoryCampRepository())
    session.enterDemoMode(as: .coach)
    return RecordRanksView(contest: SampleData.contests[0])
        .environment(session)
}
