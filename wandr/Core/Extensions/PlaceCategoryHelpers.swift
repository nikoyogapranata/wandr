import SwiftUI
import CoreLocation

func gradientForPlaceCategory(_ category: PlaceCategory) -> [Color] {
    switch category {
    case .all:      return [Color.wandrBlue, Color.wandrPurple]
    case .food:     return [Color(hex: "059669"), Color(hex: "34D399")]
    case .culture:  return [Color(hex: "4F6EF7"), Color(hex: "7C3AED")]
    case .nature:   return [Color(hex: "34D399"), Color(hex: "059669")]
    case .nightlife: return [Color(hex: "7C3AED"), Color(hex: "EC4899")]
    case .shopping: return [Color(hex: "EC4899"), Color(hex: "F43F5E")]
    case .cafe:     return [Color(hex: "D97706"), Color(hex: "F59E0B")]
    }
}

extension CLLocationCoordinate2D: Equatable {
    public static func == (lhs: CLLocationCoordinate2D, rhs: CLLocationCoordinate2D) -> Bool {
        lhs.latitude == rhs.latitude && lhs.longitude == rhs.longitude
    }
}
