import Foundation
import CoreLocation

struct NearbyPlace: Identifiable {
    let id: String
    let name: String
    let category: PlaceCategory
    let latitude: Double
    let longitude: Double
    let address: String
    let distance: Double
    var photoURL: String? = nil
    var aiOneLiner: String? = nil
    var rating: Double? = nil
    var foursquareId: String

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var distanceString: String {
        if distance < 1000 {
            return "\(Int(distance))m"
        } else {
            return String(format: "%.1fkm", distance / 1000)
        }
    }
}

enum PlaceCategory: String, CaseIterable {
    case all = "All"
    case food = "Food"
    case culture = "Culture"
    case nature = "Nature"
    case nightlife = "Nightlife"
    case shopping = "Shopping"
    case cafe = "Cafes"

    var icon: String {
        switch self {
        case .all:      return "square.grid.2x2.fill"
        case .food:     return "fork.knife"
        case .culture:  return "building.columns.fill"
        case .nature:   return "leaf.fill"
        case .nightlife: return "moon.stars.fill"
        case .shopping: return "bag.fill"
        case .cafe:     return "cup.and.saucer.fill"
        }
    }

    var color: String {
        switch self {
        case .all:      return "4F6EF7"
        case .food:     return "059669"
        case .culture:  return "4F6EF7"
        case .nature:   return "34D399"
        case .nightlife: return "7C3AED"
        case .shopping: return "EC4899"
        case .cafe:     return "D97706"
        }
    }

}
