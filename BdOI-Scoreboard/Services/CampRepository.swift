import Foundation

protocol CampRepositoryObservation: AnyObject {
    func cancel()
}

@MainActor
protocol CampRepository {
    func observeCampData(
        onUpdate: @escaping @MainActor ([Camper], [Contest], [ContestResult]) -> Void,
        onError: @escaping @MainActor (Error) -> Void
    ) -> CampRepositoryObservation

    func fetchUser(id: String) async throws -> Camper?
    func upsertUser(_ camper: Camper) async throws
    func createContest(_ contest: Contest) async throws
    func saveResults(_ results: [ContestResult], deletedResultIDs: [String]) async throws
    func seedSampleData() async throws
}

@MainActor
final class InMemoryCampRepository: CampRepository {
    private final class Token: CampRepositoryObservation {
        private var onCancel: (() -> Void)?
        init(onCancel: @escaping () -> Void) {
            self.onCancel = onCancel
        }
        func cancel() {
            onCancel?()
            onCancel = nil
        }
    }

    private(set) var campers: [Camper]
    private(set) var contests: [Contest]
    private(set) var results: [ContestResult]
    private var observers: [UUID: @MainActor ([Camper], [Contest], [ContestResult]) -> Void] = [:]

    init(
        campers: [Camper] = [SampleData.coach] + SampleData.campers,
        contests: [Contest] = SampleData.contests,
        results: [ContestResult] = SampleData.results
    ) {
        self.campers = campers
        self.contests = contests
        self.results = results
    }

    func observeCampData(
        onUpdate: @escaping @MainActor ([Camper], [Contest], [ContestResult]) -> Void,
        onError: @escaping @MainActor (Error) -> Void
    ) -> CampRepositoryObservation {
        let id = UUID()
        observers[id] = onUpdate
        onUpdate(campers, contests, results)
        return Token { [weak self] in
            Task { @MainActor in
                self?.observers.removeValue(forKey: id)
            }
        }
    }

    func fetchUser(id: String) async throws -> Camper? {
        campers.first(where: { $0.id == id })
    }

    func upsertUser(_ camper: Camper) async throws {
        if let idx = campers.firstIndex(where: { $0.id == camper.id }) {
            campers[idx] = camper
        } else {
            campers.append(camper)
        }
        notifyObservers()
    }

    func createContest(_ contest: Contest) async throws {
        if let idx = contests.firstIndex(where: { $0.id == contest.id }) {
            contests[idx] = contest
        } else {
            contests.append(contest)
        }
        notifyObservers()
    }

    func saveResults(_ newResults: [ContestResult], deletedResultIDs: [String]) async throws {
        let deleteSet = Set(deletedResultIDs)
        results.removeAll { deleteSet.contains($0.id) }
        for result in newResults {
            if let idx = results.firstIndex(where: { $0.id == result.id }) {
                results[idx] = result
            } else {
                results.append(result)
            }
        }
        notifyObservers()
    }

    func seedSampleData() async throws {
        let existingIDs = Set(campers.map(\.id))
        for camper in SampleData.campers where !existingIDs.contains(camper.id) {
            campers.append(camper)
        }
        let existingContestIDs = Set(contests.map(\.id))
        for contest in SampleData.contests where !existingContestIDs.contains(contest.id) {
            contests.append(contest)
        }
        let existingResultIDs = Set(results.map(\.id))
        for result in SampleData.results where !existingResultIDs.contains(result.id) {
            results.append(result)
        }
        notifyObservers()
    }

    private func notifyObservers() {
        for callback in observers.values {
            callback(campers, contests, results)
        }
    }
}
