import Foundation
import CoreLocation

struct ARDiscovery: Identifiable, Codable {
    let id: String
    var placeID: String
    var placeName: String
    var latitude: Double
    var longitude: Double
    var summary: String
    var wikiURL: String?
    var imageURL: String?
    var audioNarrationText: String?
    var discoveredAt: Date

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
