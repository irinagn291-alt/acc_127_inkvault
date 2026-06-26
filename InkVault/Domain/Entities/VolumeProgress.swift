import Foundation

enum VolumeProgress: String, Codable, CaseIterable, Identifiable, Sendable {
    case queued
    case inProgress
    case completed
    case shelved

    var id: String { rawValue }

    var label: String {
        switch self {
        case .queued: "Awaiting"
        case .inProgress: "In Study"
        case .completed: "Catalogued"
        case .shelved: "Withdrawn"
        }
    }
}
