import Foundation

struct User: Identifiable, Codable {
    let id: String
    var email: String
    var displayName: String
    var avatarURL: String?
    var homeCity: String?
    var travelStyle: TravelStyle
    var createdAt: Date

    enum TravelStyle: String, Codable, CaseIterable {
        case adventurer, cultural, foodie, relaxed, luxury, budget
    }
}
