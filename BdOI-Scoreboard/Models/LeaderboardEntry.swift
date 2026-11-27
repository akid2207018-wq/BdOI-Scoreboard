import Foundation

struct LeaderboardEntry: Identifiable, Hashable, Sendable {
    var id: String { camper.id }
    let standing: Int
    let camper: Camper
    let totalMarks: Double
    let contestsAttended: Int
    let averageRank: Double?
    let bestRank: Int?
    let latestResult: ContestResult?

    static func build(
        campers: [Camper],
        results: [ContestResult],
        contests: [Contest]
    ) -> [LeaderboardEntry] {
        let contestDateByID = Dictionary(uniqueKeysWithValues: contests.map { ($0.id, $0.date) })
        let resultsByCamper = Dictionary(grouping: results, by: \.camperId)

        let onlyCampers = campers.filter { $0.role == .camper }

        struct RawRow {
            let camper: Camper
            let totalMarks: Double
            let contestsAttended: Int
            let averageRank: Double?
            let bestRank: Int?
            let latestResult: ContestResult?
        }

        let rawRows: [RawRow] = onlyCampers.map { camper in
            let camperResults = resultsByCamper[camper.id] ?? []
            let totalMarks = camperResults.reduce(0) { $0 + $1.computedMarks }
            let count = camperResults.count
            let avgRank: Double? = count > 0
                ? Double(camperResults.reduce(0) { $0 + $1.rank }) / Double(count)
                : nil
            let bestRank = camperResults.map(\.rank).min()
            let latest = camperResults.max { lhs, rhs in
                let lDate = contestDateByID[lhs.contestId] ?? lhs.recordedAt
                let rDate = contestDateByID[rhs.contestId] ?? rhs.recordedAt
                return lDate < rDate
            }
            return RawRow(
                camper: camper,
                totalMarks: totalMarks,
                contestsAttended: count,
                averageRank: avgRank,
                bestRank: bestRank,
                latestResult: latest
            )
        }
        .sorted { lhs, rhs in
            if lhs.totalMarks != rhs.totalMarks {
                return lhs.totalMarks > rhs.totalMarks
            }
            let lAvg = lhs.averageRank ?? Double.greatestFiniteMagnitude
            let rAvg = rhs.averageRank ?? Double.greatestFiniteMagnitude
            if lAvg != rAvg {
                return lAvg < rAvg
            }
            let lBest = lhs.bestRank ?? Int.max
            let rBest = rhs.bestRank ?? Int.max
            if lBest != rBest {
                return lBest < rBest
            }
            return lhs.camper.name.localizedCaseInsensitiveCompare(rhs.camper.name) == .orderedAscending
        }

        var entries: [LeaderboardEntry] = []
        var currentStanding = 1
        for (index, row) in rawRows.enumerated() {
            if index > 0 && row.totalMarks < rawRows[index - 1].totalMarks {
                currentStanding = index + 1
            }
            entries.append(
                LeaderboardEntry(
                    standing: currentStanding,
                    camper: row.camper,
                    totalMarks: row.totalMarks,
                    contestsAttended: row.contestsAttended,
                    averageRank: row.averageRank,
                    bestRank: row.bestRank,
                    latestResult: row.latestResult
                )
            )
        }
        return entries
    }
}
