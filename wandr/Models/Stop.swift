import Foundation
import CoreLocation

struct Stop: Identifiable, Codable {
    let id: String
    var name: String
    var category: StopCategory
    var address: String
    var latitude: Double
    var longitude: Double
    var startTime: Date?
    var endTime: Date?
    var notes: String?
    var foursquareID: String?
    var imageURL: String?
    var rating: Double?
    var isVisited: Bool

    enum StopCategory: String, Codable, CaseIterable {
        case attraction, restaurant, cafe, hotel, transport, shopping, nature, other
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
