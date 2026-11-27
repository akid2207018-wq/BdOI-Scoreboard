import Foundation
import FirebaseFirestore

@MainActor
final class FirebaseCampRepository: CampRepository {
    private final class CompositeObservation: CampRepositoryObservation {
        private var registrations: [ListenerRegistration]

        init(registrations: [ListenerRegistration]) {
            self.registrations = registrations
        }

        func cancel() {
            registrations.forEach { $0.remove() }
            registrations.removeAll()
        }
    }

    private enum Collection {
        static let users = "users"
        static let contests = "contests"
        static let results = "results"
    }

    private let db = Firestore.firestore()

    func observeCampData(
        onUpdate: @escaping @MainActor ([Camper], [Contest], [ContestResult]) -> Void,
        onError: @escaping @MainActor (Error) -> Void
    ) -> CampRepositoryObservation {
        var latestCampers: [Camper] = []
        var latestContests: [Contest] = []
        var latestResults: [ContestResult] = []

        let usersListener = db.collection(Collection.users)
            .addSnapshotListener { snapshot, error in
                if let error {
                    Task { @MainActor in onError(error) }
                    return
                }
                guard let documents = snapshot?.documents else { return }
                let parsed = documents.compactMap(Self.decodeCamper(from:))
                Task { @MainActor in
                    latestCampers = parsed
                    onUpdate(latestCampers, latestContests, latestResults)
                }
            }

        let contestsListener = db.collection(Collection.contests)
            .order(by: "dayNumber", descending: false)
            .addSnapshotListener { snapshot, error in
                if let error {
                    Task { @MainActor in onError(error) }
                    return
                }
                guard let documents = snapshot?.documents else { return }
                let parsed = documents.compactMap(Self.decodeContest(from:))
                Task { @MainActor in
                    latestContests = parsed
                    onUpdate(latestCampers, latestContests, latestResults)
                }
            }

        let resultsListener = db.collection(Collection.results)
            .addSnapshotListener { snapshot, error in
                if let error {
                    Task { @MainActor in onError(error) }
                    return
                }
                guard let documents = snapshot?.documents else { return }
                let parsed = documents.compactMap(Self.decodeResult(from:))
                Task { @MainActor in
                    latestResults = parsed
                    onUpdate(latestCampers, latestContests, latestResults)
                }
            }

        return CompositeObservation(registrations: [usersListener, contestsListener, resultsListener])
    }

    func fetchUser(id: String) async throws -> Camper? {
        let doc = try await db.collection(Collection.users).document(id).getDocument()
        guard doc.exists else { return nil }
        return Self.decodeCamper(from: doc)
    }

    func upsertUser(_ camper: Camper) async throws {
        try await db.collection(Collection.users)
            .document(camper.id)
            .setData(Self.encode(camper), merge: true)
    }

    func createContest(_ contest: Contest) async throws {
        try await db.collection(Collection.contests)
            .document(contest.id)
            .setData(Self.encode(contest), merge: true)
    }

    func saveResults(_ results: [ContestResult], deletedResultIDs: [String]) async throws {
        let batch = db.batch()
        for id in deletedResultIDs {
            let ref = db.collection(Collection.results).document(id)
            batch.deleteDocument(ref)
        }
        for result in results {
            let ref = db.collection(Collection.results).document(result.id)
            batch.setData(Self.encode(result), forDocument: ref, merge: true)
        }
        try await batch.commit()
    }

    func seedSampleData() async throws {
        let batch = db.batch()
        for camper in SampleData.campers {
            let ref = db.collection(Collection.users).document(camper.id)
            batch.setData(Self.encode(camper), forDocument: ref, merge: true)
        }
        for contest in SampleData.contests {
            let ref = db.collection(Collection.contests).document(contest.id)
            batch.setData(Self.encode(contest), forDocument: ref, merge: true)
        }
        for result in SampleData.results {
            let ref = db.collection(Collection.results).document(result.id)
            batch.setData(Self.encode(result), forDocument: ref, merge: true)
        }
        try await batch.commit()
    }

    // MARK: - Firestore Mapping

    private nonisolated static func encode(_ camper: Camper) -> [String: Any] {
        [
            "name": camper.name,
            "handle": camper.handle,
            "institution": camper.institution,
            "batch": camper.batch,
            "email": camper.email,
            "role": camper.role.rawValue,
            "avatarColorHex": camper.avatarColorHex,
            "createdAt": Timestamp(date: camper.createdAt)
        ]
    }

    private nonisolated static func decodeCamper(from doc: DocumentSnapshot) -> Camper? {
        guard let data = doc.data() else { return nil }
        let name = data["name"] as? String ?? "Unnamed"
        let roleRaw = data["role"] as? String ?? UserRole.camper.rawValue
        let role = UserRole(rawValue: roleRaw) ?? .camper
        let createdAt = (data["createdAt"] as? Timestamp)?.dateValue() ?? .now
        return Camper(
            id: doc.documentID,
            name: name,
            handle: data["handle"] as? String ?? "",
            institution: data["institution"] as? String ?? "",
            batch: data["batch"] as? String ?? "BdOI Camp 2026",
            email: data["email"] as? String ?? "",
            role: role,
            avatarColorHex: data["avatarColorHex"] as? String ?? "#0F766E",
            createdAt: createdAt
        )
    }

    private nonisolated static func encode(_ contest: Contest) -> [String: Any] {
        [
            "title": contest.title,
            "dayNumber": contest.dayNumber,
            "date": Timestamp(date: contest.date),
            "notes": contest.notes,
            "createdBy": contest.createdBy
        ]
    }

    private nonisolated static func decodeContest(from doc: DocumentSnapshot) -> Contest? {
        guard let data = doc.data(),
              let title = data["title"] as? String,
              let dayNumber = data["dayNumber"] as? Int else {
            return nil
        }
        let date = (data["date"] as? Timestamp)?.dateValue() ?? .now
        return Contest(
            id: doc.documentID,
            title: title,
            dayNumber: dayNumber,
            date: date,
            notes: data["notes"] as? String ?? "",
            createdBy: data["createdBy"] as? String ?? ""
        )
    }

    private nonisolated static func encode(_ result: ContestResult) -> [String: Any] {
        [
            "contestId": result.contestId,
            "camperId": result.camperId,
            "rank": result.rank,
            "computedMarks": result.computedMarks,
            "recordedAt": Timestamp(date: result.recordedAt)
        ]
    }

    private nonisolated static func decodeResult(from doc: DocumentSnapshot) -> ContestResult? {
        guard let data = doc.data(),
              let contestId = data["contestId"] as? String,
              let camperId = data["camperId"] as? String,
              let rank = data["rank"] as? Int else {
            return nil
        }
        let computedMarks = data["computedMarks"] as? Double ?? ScoringSystem.marks(forRank: rank)
        let recordedAt = (data["recordedAt"] as? Timestamp)?.dateValue() ?? .now
        return ContestResult(
            id: doc.documentID,
            contestId: contestId,
            camperId: camperId,
            rank: rank,
            computedMarks: computedMarks,
            recordedAt: recordedAt
        )
    }
}
