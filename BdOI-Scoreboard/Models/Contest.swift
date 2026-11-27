import Foundation

struct Contest: Identifiable, Codable, Hashable, Sendable {
    let id: String
    var title: String
    var dayNumber: Int
    var date: Date
    var notes: String
    var createdBy: String

    init(
        id: String = UUID().uuidString,
        title: String,
        dayNumber: Int,
        date: Date = .now,
        notes: String = "",
        createdBy: String = ""
    ) {
        self.id = id
        self.title = title
        self.dayNumber = dayNumber
        self.date = date
        self.notes = notes
        self.createdBy = createdBy
    }
}
