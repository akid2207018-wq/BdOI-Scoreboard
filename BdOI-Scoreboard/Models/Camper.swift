import Foundation

enum UserRole: String, Codable, CaseIterable, Sendable, Hashable {
    case camper
    case coach

    var displayName: String {
        switch self {
        case .camper: "Camper"
        case .coach: "Coach"
        }
    }

    var systemImage: String {
        switch self {
        case .camper: "graduationcap.fill"
        case .coach: "person.badge.shield.checkmark.fill"
        }
    }
}

struct Camper: Identifiable, Codable, Hashable, Sendable {
    let id: String
    var name: String
    var handle: String
    var institution: String
    var batch: String
    var email: String
    var role: UserRole
    var avatarColorHex: String
    var createdAt: Date

    init(
        id: String = UUID().uuidString,
        name: String,
        handle: String = "",
        institution: String = "",
        batch: String = "BdOI Camp 2026",
        email: String = "",
        role: UserRole = .camper,
        avatarColorHex: String = "#0F766E",
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.handle = handle
        self.institution = institution
        self.batch = batch
        self.email = email
        self.role = role
        self.avatarColorHex = avatarColorHex
        self.createdAt = createdAt
    }

    var initials: String {
        let parts = name
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
        let joined = String(parts).uppercased()
        return joined.isEmpty ? "?" : joined
    }

    var displayHandle: String {
        let trimmed = handle.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "@camper" : (trimmed.hasPrefix("@") ? trimmed : "@\(trimmed)")
    }
}
