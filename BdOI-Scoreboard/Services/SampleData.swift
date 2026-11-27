import Foundation

enum SampleData {
    static let coach = Camper(
        id: "demo-coach-1",
        name: "Coach Tanvir Rahman",
        handle: "tanvir_bdoi",
        institution: "BdOI Coaching Panel",
        batch: "BdOI Camp 2026",
        email: "coach@bdoi.org",
        role: .coach,
        avatarColorHex: "#1D4ED8",
        createdAt: .now.addingTimeInterval(-86400 * 10)
    )

    static let campers: [Camper] = [
        Camper(
            id: "camper-1",
            name: "Arafat Hossain",
            handle: "arafat_ioi",
            institution: "Notre Dame College, Dhaka",
            batch: "BdOI Camp 2026",
            email: "arafat@bdoi.org",
            role: .camper,
            avatarColorHex: "#0F766E",
            createdAt: .now.addingTimeInterval(-86400 * 9)
        ),
        Camper(
            id: "camper-2",
            name: "Nusrat Jahan",
            handle: "nusrat_cp",
            institution: "Viqarunnisa Noon School & College",
            batch: "BdOI Camp 2026",
            email: "nusrat@bdoi.org",
            role: .camper,
            avatarColorHex: "#7C3AED",
            createdAt: .now.addingTimeInterval(-86400 * 9)
        ),
        Camper(
            id: "camper-3",
            name: "Mahmudul Hasan",
            handle: "mahmud_dp",
            institution: "Dhaka Residential Model College",
            batch: "BdOI Camp 2026",
            email: "mahmudul@bdoi.org",
            role: .camper,
            avatarColorHex: "#B45309",
            createdAt: .now.addingTimeInterval(-86400 * 9)
        ),
        Camper(
            id: "camper-4",
            name: "Tasnim Tabassum",
            handle: "tasnim_algo",
            institution: "Holy Cross College, Dhaka",
            batch: "BdOI Camp 2026",
            email: "tasnim@bdoi.org",
            role: .camper,
            avatarColorHex: "#BE185D",
            createdAt: .now.addingTimeInterval(-86400 * 8)
        ),
        Camper(
            id: "camper-5",
            name: "Rafiqul Islam",
            handle: "rafiq_graph",
            institution: "Chattogram Collegiate School",
            batch: "BdOI Camp 2026",
            email: "rafiq@bdoi.org",
            role: .camper,
            avatarColorHex: "#0369A1",
            createdAt: .now.addingTimeInterval(-86400 * 8)
        ),
        Camper(
            id: "camper-6",
            name: "Farhan Sadik",
            handle: "farhan_seg",
            institution: "Rajuk Uttara Model College",
            batch: "BdOI Camp 2026",
            email: "farhan@bdoi.org",
            role: .camper,
            avatarColorHex: "#4338CA",
            createdAt: .now.addingTimeInterval(-86400 * 7)
        )
    ]

    static let contests: [Contest] = [
        Contest(
            id: "contest-day-1",
            title: "Day 1: Warmup & Greedy",
            dayNumber: 1,
            date: .now.addingTimeInterval(-86400 * 4),
            notes: "3 IOI-style tasks, 4 hours",
            createdBy: coach.id
        ),
        Contest(
            id: "contest-day-2",
            title: "Day 2: Dynamic Programming",
            dayNumber: 2,
            date: .now.addingTimeInterval(-86400 * 3),
            notes: "Bitmask & Tree DP focus",
            createdBy: coach.id
        ),
        Contest(
            id: "contest-day-3",
            title: "Day 3: Graphs & Trees",
            dayNumber: 3,
            date: .now.addingTimeInterval(-86400 * 2),
            notes: "Shortest paths, flows, centroid",
            createdBy: coach.id
        ),
        Contest(
            id: "contest-day-4",
            title: "Day 4: Selection Mock TST",
            dayNumber: 4,
            date: .now.addingTimeInterval(-86400 * 1),
            notes: "Full 5-hour selection simulation",
            createdBy: coach.id
        )
    ]

    static let results: [ContestResult] = [
        // Day 1
        ContestResult(contestId: "contest-day-1", camperId: "camper-1", rank: 1, recordedAt: contests[0].date),
        ContestResult(contestId: "contest-day-1", camperId: "camper-2", rank: 2, recordedAt: contests[0].date),
        ContestResult(contestId: "contest-day-1", camperId: "camper-3", rank: 3, recordedAt: contests[0].date),
        ContestResult(contestId: "contest-day-1", camperId: "camper-4", rank: 4, recordedAt: contests[0].date),
        ContestResult(contestId: "contest-day-1", camperId: "camper-5", rank: 5, recordedAt: contests[0].date),
        ContestResult(contestId: "contest-day-1", camperId: "camper-6", rank: 6, recordedAt: contests[0].date),
        // Day 2
        ContestResult(contestId: "contest-day-2", camperId: "camper-2", rank: 1, recordedAt: contests[1].date),
        ContestResult(contestId: "contest-day-2", camperId: "camper-1", rank: 2, recordedAt: contests[1].date),
        ContestResult(contestId: "contest-day-2", camperId: "camper-4", rank: 3, recordedAt: contests[1].date),
        ContestResult(contestId: "contest-day-2", camperId: "camper-3", rank: 4, recordedAt: contests[1].date),
        ContestResult(contestId: "contest-day-2", camperId: "camper-6", rank: 5, recordedAt: contests[1].date),
        ContestResult(contestId: "contest-day-2", camperId: "camper-5", rank: 6, recordedAt: contests[1].date),
        // Day 3
        ContestResult(contestId: "contest-day-3", camperId: "camper-1", rank: 1, recordedAt: contests[2].date),
        ContestResult(contestId: "contest-day-3", camperId: "camper-3", rank: 2, recordedAt: contests[2].date),
        ContestResult(contestId: "contest-day-3", camperId: "camper-2", rank: 3, recordedAt: contests[2].date),
        ContestResult(contestId: "contest-day-3", camperId: "camper-5", rank: 4, recordedAt: contests[2].date),
        ContestResult(contestId: "contest-day-3", camperId: "camper-4", rank: 5, recordedAt: contests[2].date),
        ContestResult(contestId: "contest-day-3", camperId: "camper-6", rank: 6, recordedAt: contests[2].date),
        // Day 4
        ContestResult(contestId: "contest-day-4", camperId: "camper-2", rank: 1, recordedAt: contests[3].date),
        ContestResult(contestId: "contest-day-4", camperId: "camper-1", rank: 2, recordedAt: contests[3].date),
        ContestResult(contestId: "contest-day-4", camperId: "camper-3", rank: 3, recordedAt: contests[3].date),
        ContestResult(contestId: "contest-day-4", camperId: "camper-4", rank: 4, recordedAt: contests[3].date),
        ContestResult(contestId: "contest-day-4", camperId: "camper-5", rank: 5, recordedAt: contests[3].date),
        ContestResult(contestId: "contest-day-4", camperId: "camper-6", rank: 6, recordedAt: contests[3].date)
    ]
}
