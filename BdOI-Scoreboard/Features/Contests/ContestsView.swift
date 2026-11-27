import SwiftUI

struct ContestsView: View {
    @Environment(AppSession.self) private var session
    @State private var showCreateContest = false

    var body: some View {
        NavigationStack {
            Group {
                if session.sortedContests.isEmpty {
                    ContentUnavailableView(
                        "No Contests Recorded",
                        systemImage: "flag.checkered",
                        description: Text(
                            session.isCoach
                            ? "Tap + to create a camp contest day and record camper ranks."
                            : "Daily contests and your converted marks will appear here once published by a coach."
                        )
                    )
                } else {
                    List {
                        ForEach(session.sortedContests) { contest in
                            NavigationLink {
                                ContestDetailView(contest: contest)
                            } label: {
                                contestRow(contest)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Contests")
            .toolbar {
                if session.isCoach {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showCreateContest = true
                        } label: {
                            Image(systemName: "plus")
                        }
                        .accessibilityLabel("Create Contest")
                    }
                }
            }
            .sheet(isPresented: $showCreateContest) {
                CreateContestSheet()
            }
        }
    }

    private func contestRow(_ contest: Contest) -> some View {
        let dayResults = session.results(forContest: contest.id)
        let myResult = dayResults.first(where: { $0.camper.id == session.currentUser?.id })?.result

        return HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.teal.opacity(0.14))
                Text("D\(contest.dayNumber)")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.teal)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 3) {
                Text(contest.title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                HStack(spacing: 8) {
                    Text(contest.date.formatted(date: .abbreviated, time: .omitted))
                    Text("•")
                    Text("\(dayResults.count) ranked")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer()

            if let myResult {
                VStack(alignment: .trailing, spacing: 2) {
                    RankBadge(rank: myResult.rank)
                    Text("+\(ScoringSystem.formattedMarks(myResult.computedMarks)) pts")
                        .font(.caption2.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(.teal)
                }
            }
        }
        .padding(.vertical, 2)
    }
}

struct ContestDetailView: View {
    @Environment(AppSession.self) private var session
    let contest: Contest
    @State private var showRecordRanks = false

    var body: some View {
        let standings = session.results(forContest: contest.id)

        List {
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Day \(contest.dayNumber) • \(contest.date.formatted(date: .long, time: .omitted))")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.teal)
                    Text(contest.title)
                        .font(.title3.weight(.bold))
                    if !contest.notes.isEmpty {
                        Text(contest.notes)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }

            if session.isCoach {
                Section {
                    Button {
                        showRecordRanks = true
                    } label: {
                        Label(
                            standings.isEmpty ? "Record Daily Ranks" : "Edit Daily Ranks",
                            systemImage: "pencil.and.list.clipboard"
                        )
                        .font(.subheadline.weight(.semibold))
                    }
                }
            }

            Section("Contest Standings") {
                if standings.isEmpty {
                    Text("No ranks recorded for this contest yet.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(standings, id: \.result.id) { item in
                        NavigationLink {
                            CamperDetailView(camper: item.camper)
                        } label: {
                            HStack(spacing: 12) {
                                RankBadge(rank: item.result.rank)
                                    .frame(width: 56, alignment: .leading)
                                AvatarView(
                                    initials: item.camper.initials,
                                    hexColor: item.camper.avatarColorHex,
                                    size: 36
                                )
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.camper.name)
                                        .font(.subheadline.weight(.semibold))
                                    Text(item.camper.displayHandle)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text("\(ScoringSystem.formattedMarks(item.result.computedMarks)) pts")
                                    .font(.subheadline.weight(.bold))
                                    .monospacedDigit()
                                    .foregroundStyle(.teal)
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Day \(contest.dayNumber)")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showRecordRanks) {
            RecordRanksView(contest: contest)
        }
    }
}

struct CreateContestSheet: View {
    @Environment(AppSession.self) private var session
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var dayNumber = 1
    @State private var date = Date.now
    @State private var notes = ""
    @State private var isSaving = false
    @State private var errorText: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Contest Details") {
                    TextField("Title (e.g. Day 5: Graph Theory)", text: $title)
                    Stepper("Camp Day: \(dayNumber)", value: $dayNumber, in: 1...60)
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    TextField("Notes (Optional)", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }

                if let errorText {
                    Section {
                        Text(errorText)
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }
                }
            }
            .navigationTitle("New Contest")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        Task { await save() }
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSaving)
                }
            }
            .onAppear {
                let maxDay = session.contests.map(\.dayNumber).max() ?? 0
                dayNumber = maxDay + 1
            }
        }
    }

    private func save() async {
        isSaving = true
        defer { isSaving = false }
        do {
            try await session.createContest(
                title: title,
                dayNumber: dayNumber,
                date: date,
                notes: notes
            )
            dismiss()
        } catch {
            errorText = error.localizedDescription
        }
    }
}

#Preview {
    let session = AppSession(repository: InMemoryCampRepository())
    session.enterDemoMode(as: .coach)
    return ContestsView()
        .environment(session)
}
