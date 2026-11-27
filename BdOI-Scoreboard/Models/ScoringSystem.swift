import Foundation

/// Predefined BdOI Camp rank-to-marks conversion system.
/// Converts daily contest ranks into standardized selection camp marks.
enum ScoringSystem {
    static let name = "BdOI Standard Rank-to-Marks Scale"
    static let minimumParticipationMarks: Double = 5

    static let predefinedTable: [(rank: Int, marks: Double)] = [
        (1, 100),
        (2, 90),
        (3, 82),
        (4, 75),
        (5, 70),
        (6, 65),
        (7, 60),
        (8, 55),
        (9, 50),
        (10, 45),
        (11, 40),
        (12, 36),
        (13, 32),
        (14, 28),
        (15, 25)
    ]

    static func marks(forRank rank: Int) -> Double {
        guard rank >= 1 else { return 0 }
        if let entry = predefinedTable.first(where: { $0.rank == rank }) {
            return entry.marks
        }
        let overflow = Double(rank - 15) * 2.0
        return max(minimumParticipationMarks, 25.0 - overflow)
    }

    static func formattedMarks(_ marks: Double) -> String {
        if marks.rounded() == marks {
            return String(format: "%.0f", marks)
        }
        return String(format: "%.1f", marks)
    }
}
