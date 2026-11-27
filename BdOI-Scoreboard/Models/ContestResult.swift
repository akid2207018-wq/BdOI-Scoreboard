import Foundation

struct ContestResult: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let contestId: String
    let camperId: String
    var rank: Int
    var computedMarks: Double
    var recordedAt: Date

    init(
        id: String? = nil,
        contestId: String,
        camperId: String,
        rank: Int,
        computedMarks: Double? = nil,
        recordedAt: Date = .now
    ) {
        self.id = id ?? ContestResult.makeID(contestId: contestId, camperId: camperId)
        self.contestId = contestId
        self.camperId = camperId
        self.rank = rank
        self.computedMarks = computedMarks ?? ScoringSystem.marks(forRank: rank)
        self.recordedAt = recordedAt
    }

    static func makeID(contestId: String, camperId: String) -> String {
        "\(contestId)_\(camperId)"
    }
}
