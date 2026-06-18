import Foundation

struct JournalEntry: Identifiable, Codable {
    let id: String
    var tripID: String
    var dayID: String?
    var title: String
    var body: String
    var mood: Mood?
    var photoURLs: [String]
    var location: String?
    var createdAt: Date
    var updatedAt: Date

    enum Mood: String, Codable, CaseIterable {
        case amazing, good, neutral, tired, frustrated

        var emoji: String {
            switch self {
            case .amazing: return "🤩"
            case .good: return "😊"
            case .neutral: return "😐"
            case .tired: return "😴"
            case .frustrated: return "😤"
            }
        }
    }
}
