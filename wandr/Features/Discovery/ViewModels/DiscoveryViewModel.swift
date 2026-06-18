import Foundation
import CoreLocation

@MainActor
final class DiscoveryViewModel: ObservableObject {
    @Published var places: [FoursquareService.Place] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchQuery = ""

    private let foursquare = FoursquareService.shared
    private let locationManager = CLLocationManager()

    func searchNearby(coordinate: CLLocationCoordinate2D) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            places = try await foursquare.searchNearby(
                coordinate: coordinate,
                query: searchQuery.isBlank ? nil : searchQuery
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
