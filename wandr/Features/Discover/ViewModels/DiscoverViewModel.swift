import Foundation
import CoreLocation
import FirebaseAuth
import FirebaseFirestore

class DiscoverViewModel: NSObject, ObservableObject, CLLocationManagerDelegate {

    // Location
    @Published var userLocation: CLLocationCoordinate2D? = nil
    @Published var locationStatus: CLAuthorizationStatus = .notDetermined
    @Published var locationError: String? = nil

    // Places
    @Published var places: [NearbyPlace] = []
    @Published var filteredPlaces: [NearbyPlace] = []
    @Published var selectedCategory: PlaceCategory = .all
    @Published var isLoading: Bool = false
    @Published var hasLoaded: Bool = false
    @Published var errorMessage: String? = nil

    // User preferences
    private var userInterests: [String] = []
    private var travelStyle: String = "mid-range"

    // Active trips for "Add to Trip"
    @Published var activeTrips: [Trip] = []

    private let locationManager = CLLocationManager()

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        loadUserPreferences()
        loadActiveTrips()
    }

    // MARK: - Location

    func requestLocation() {
        switch locationStatus {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.requestLocation()
        case .denied, .restricted:
            locationError = "Location access denied. Enable in Settings."
        @unknown default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.first else { return }
        DispatchQueue.main.async {
            self.userLocation = loc.coordinate
            if !self.hasLoaded {
                Task { await self.loadNearbyPlaces() }
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        DispatchQueue.main.async {
            self.locationError = "Could not get location."
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        DispatchQueue.main.async {
            self.locationStatus = manager.authorizationStatus
            if manager.authorizationStatus == .authorizedWhenInUse ||
               manager.authorizationStatus == .authorizedAlways {
                manager.requestLocation()
            }
        }
    }

    // MARK: - Load Places

    func loadNearbyPlaces() async {
        guard let location = userLocation else { return }

        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }

        do {
            var nearby = try await FoursquareService.shared.searchNearby(
                latitude: location.latitude,
                longitude: location.longitude,
                category: selectedCategory,
                radius: 1500,
                limit: 20
            )

            let photos = await withTaskGroup(
                of: (String, String?).self,
                returning: [String: String].self
            ) { group in
                for place in nearby {
                    group.addTask {
                        let url = await UnsplashService.shared.fetchStopPhoto(
                            stopName: place.name,
                            destination: place.address
                        )
                        return (place.id, url)
                    }
                }
                var result: [String: String] = [:]
                for await (id, url) in group {
                    if let url = url { result[id] = url }
                }
                return result
            }
            for i in nearby.indices {
                nearby[i].photoURL = photos[nearby[i].id]
            }

            let oneLiners = try await GroqService.shared.generatePlaceOneLiners(
                places: nearby,
                interests: userInterests,
                travelStyle: travelStyle
            )

            for i in nearby.indices {
                nearby[i].aiOneLiner = oneLiners[nearby[i].id]
            }

            let finalPlaces = nearby
            await MainActor.run {
                self.places = finalPlaces
                self.applyFilter()
                self.isLoading = false
                self.hasLoaded = true
            }

        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }

    func applyFilter() {
        if selectedCategory == .all {
            filteredPlaces = places
        } else {
            filteredPlaces = places.filter { $0.category == selectedCategory }
        }
    }

    func selectCategory(_ category: PlaceCategory) {
        selectedCategory = category
        applyFilter()
        if hasLoaded {
            Task { await loadNearbyPlaces() }
        }
    }

    func refresh() {
        hasLoaded = false
        locationManager.requestLocation()
    }

    // MARK: - User Preferences

    private func loadUserPreferences() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()
        db.collection("users").document(uid).getDocument { [weak self] snap, _ in
            DispatchQueue.main.async {
                let data = snap?.data() ?? [:]
                self?.userInterests = data["interests"] as? [String] ?? []
                self?.travelStyle = data["travelStyle"] as? String ?? "mid-range"
            }
        }
    }

    // MARK: - Active Trips

    func loadActiveTrips() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        Task {
            let trips = try? await FirebaseService.shared.fetchTrips(userId: uid)
            await MainActor.run {
                self.activeTrips = trips?.filter {
                    $0.status == .planned || $0.status == .active
                } ?? []
            }
        }
    }
}
