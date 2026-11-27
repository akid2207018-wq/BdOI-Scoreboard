import Foundation
import Observation

@MainActor
@Observable
final class AppSession {
    enum Mode {
        case firebase
        case demo
    }

    private(set) var mode: Mode = .firebase
    private(set) var currentUser: Camper?
    private(set) var campers: [Camper] = []
    private(set) var contests: [Contest] = []
    private(set) var results: [ContestResult] = []
    private(set) var isAuthenticating = false
    private(set) var isRestoringSession = true
    var errorMessage: String?

    private let authService: AuthProviding
    private var repository: CampRepository
    private var observation: CampRepositoryObservation?

    var isAuthenticated: Bool {
        currentUser != nil
    }

    var isCoach: Bool {
        currentUser?.role == .coach
    }

    var leaderboard: [LeaderboardEntry] {
        LeaderboardEntry.build(campers: campers, results: results, contests: contests)
    }

    var sortedContests: [Contest] {
        contests.sorted {
            if $0.dayNumber != $1.dayNumber {
                return $0.dayNumber > $1.dayNumber
            }
            return $0.date > $1.date
        }
    }

    init(
        authService: AuthProviding? = nil,
        repository: CampRepository? = nil
    ) {
        self.authService = authService ?? FirebaseAuthService()
        self.repository = repository ?? FirebaseCampRepository()
    }

    func restoreSessionIfNeeded() async {
        defer { isRestoringSession = false }
        guard mode == .firebase, let uid = authService.currentUserID else { return }
        do {
            if let profile = try await repository.fetchUser(id: uid) {
                currentUser = profile
                startObservingCampData()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signIn(email: String, password: String) async {
        isAuthenticating = true
        errorMessage = nil
        defer { isAuthenticating = false }

        do {
            let uid = try await authService.signIn(email: email.trimmingCharacters(in: .whitespacesAndNewlines), password: password)
            if let profile = try await repository.fetchUser(id: uid) {
                currentUser = profile
            } else {
                let fallback = Camper(
                    id: uid,
                    name: email.components(separatedBy: "@").first ?? "Camper",
                    email: email,
                    role: .camper
                )
                try await repository.upsertUser(fallback)
                currentUser = fallback
            }
            startObservingCampData()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signUp(
        name: String,
        email: String,
        password: String,
        role: UserRole,
        handle: String,
        institution: String
    ) async {
        isAuthenticating = true
        errorMessage = nil
        defer { isAuthenticating = false }

        let palette = ["#0F766E", "#1D4ED8", "#7C3AED", "#B45309", "#BE185D", "#0369A1"]
        let colorHex = palette[abs(name.hashValue) % palette.count]

        do {
            let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
            let uid = try await authService.signUp(email: cleanEmail, password: password)
            let profile = Camper(
                id: uid,
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                handle: handle.trimmingCharacters(in: .whitespacesAndNewlines),
                institution: institution.trimmingCharacters(in: .whitespacesAndNewlines),
                email: cleanEmail,
                role: role,
                avatarColorHex: colorHex
            )
            try await repository.upsertUser(profile)
            currentUser = profile
            startObservingCampData()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func enterDemoMode(as role: UserRole) {
        observation?.cancel()
        mode = .demo
        repository = InMemoryCampRepository()
        currentUser = role == .coach ? SampleData.coach : SampleData.campers.first
        errorMessage = nil
        startObservingCampData()
    }

    func signOut() {
        observation?.cancel()
        observation = nil
        if mode == .firebase {
            try? authService.signOut()
        } else {
            mode = .firebase
            repository = FirebaseCampRepository()
        }
        currentUser = nil
        campers = []
        contests = []
        results = []
        errorMessage = nil
    }

    func createContest(title: String, dayNumber: Int, date: Date, notes: String) async throws {
        guard isCoach else { return }
        let contest = Contest(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            dayNumber: dayNumber,
            date: date,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            createdBy: currentUser?.id ?? ""
        )
        try await repository.createContest(contest)
    }

    func saveContestRanks(contest: Contest, rankByCamperID: [String: Int]) async throws {
        guard isCoach else { return }
        let existingForContest = results.filter { $0.contestId == contest.id }
        let existingIDs = Set(existingForContest.map(\.id))

        let newResults: [ContestResult] = rankByCamperID.map { camperID, rank in
            ContestResult(
                contestId: contest.id,
                camperId: camperID,
                rank: rank,
                computedMarks: ScoringSystem.marks(forRank: rank),
                recordedAt: .now
            )
        }
        let newIDs = Set(newResults.map(\.id))
        let deletedIDs = Array(existingIDs.subtracting(newIDs))

        try await repository.saveResults(newResults, deletedResultIDs: deletedIDs)
    }

    func seedSampleData() async throws {
        guard isCoach else { return }
        try await repository.seedSampleData()
    }

    func updateProfile(name: String, handle: String, institution: String) async throws {
        guard var user = currentUser else { return }
        user.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        user.handle = handle.trimmingCharacters(in: .whitespacesAndNewlines)
        user.institution = institution.trimmingCharacters(in: .whitespacesAndNewlines)
        try await repository.upsertUser(user)
        currentUser = user
    }

    func results(for camperID: String) -> [(contest: Contest, result: ContestResult)] {
        let contestMap = Dictionary(uniqueKeysWithValues: contests.map { ($0.id, $0) })
        return results
            .filter { $0.camperId == camperID }
            .compactMap { res in
                guard let contest = contestMap[res.contestId] else { return nil }
                return (contest, res)
            }
            .sorted { $0.contest.dayNumber < $1.contest.dayNumber }
    }

    func results(forContest contestID: String) -> [(camper: Camper, result: ContestResult)] {
        let camperMap = Dictionary(uniqueKeysWithValues: campers.map { ($0.id, $0) })
        return results
            .filter { $0.contestId == contestID }
            .compactMap { res in
                guard let camper = camperMap[res.camperId] else { return nil }
                return (camper, res)
            }
            .sorted { $0.result.rank < $1.result.rank }
    }

    private func startObservingCampData() {
        observation?.cancel()
        observation = repository.observeCampData(
            onUpdate: { [weak self] campers, contests, results in
                guard let self else { return }
                self.campers = campers
                self.contests = contests
                self.results = results
                if let currentID = self.currentUser?.id,
                   let updated = campers.first(where: { $0.id == currentID }) {
                    self.currentUser = updated
                }
            },
            onError: { [weak self] error in
                self?.errorMessage = error.localizedDescription
            }
        )
    }
}
