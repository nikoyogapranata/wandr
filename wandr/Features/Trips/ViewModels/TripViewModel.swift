import Foundation
import FirebaseAuth

@MainActor
final class TripViewModel: ObservableObject {

    // MARK: - Trips list
    @Published var trips: [Trip] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // MARK: - Planner form state
    @Published var plannerDestination: String = ""
    @Published var plannerStartDate: Date = Date()
    @Published var plannerDurationDays: Int = 3
    @Published var plannerInterests: [String] = []
    @Published var plannerDateMode: String = "flexible"

    // MARK: - Planner detail preferences (Section 5)
    @Published var selectedGroupSize: String = "Solo 🧍"
    @Published var selectedAccommodation: String = "Hotel"
    @Published var selectedTransport: String = "Public Transit"
    @Published var selectedDietary: [String] = []
    @Published var selectedActivityLevel: String = "Moderate 🚵"

    // MARK: - Generation state
    @Published var isGenerating: Bool = false
    @Published var generatedTrip: Trip?

    // MARK: - Delete confirmation state
    @Published var tripToDelete: Trip? = nil
    @Published var showDeleteConfirm: Bool = false

    // MARK: - Edit trip state
    @Published var tripToEdit: Trip? = nil
    @Published var showEditTrip: Bool = false

    // MARK: - Trip loading

    func loadTrips() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            trips = try await FirebaseService.shared.fetchTrips(userId: userId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Generation + Save

    func generateTrip() async {
        guard !isGenerating else { return }
        let dest = plannerDestination.trimmingCharacters(in: .whitespaces)
        guard !dest.isEmpty else { return }
        guard let userId = Auth.auth().currentUser?.uid else {
            errorMessage = "Not logged in"
            return
        }

        isGenerating = true
        errorMessage = nil

        let startDate = plannerDateMode == "specific" ? plannerStartDate : Date()

        do {
            let response = try await GroqService.shared.generateItinerary(
                destination: dest,
                durationDays: plannerDurationDays,
                interests: plannerInterests,
                travelStyle: "mid-range",
                startDate: startDate,
                groupSize: selectedGroupSize,
                accommodation: selectedAccommodation,
                transport: selectedTransport,
                dietary: selectedDietary,
                activityLevel: selectedActivityLevel
            )

            // Build stops without photos first
            var days: [TripDay] = response.days.enumerated().map { (i, gDay) in
                let date = Calendar.current.date(byAdding: .day, value: i, to: startDate) ?? startDate
                let stops: [TripStop] = gDay.stops.map { gs in
                    TripStop(
                        id: UUID().uuidString,
                        name: gs.name,
                        category: StopCategory(rawValue: gs.category) ?? .other,
                        address: gs.address,
                        latitude: gs.latitude,
                        longitude: gs.longitude,
                        startTime: gs.startTime,
                        arrivalTime: gs.arrivalTime,
                        duration: gs.duration,
                        notes: gs.notes
                    )
                }
                return TripDay(id: UUID().uuidString, dayNumber: gDay.dayNumber, date: date, stops: stops)
            }

            // Fetch stop photos concurrently
            let photoMap = await fetchStopPhotos(days: days, destination: dest)
            for dayIdx in days.indices {
                for stopIdx in days[dayIdx].stops.indices {
                    days[dayIdx].stops[stopIdx].imageURL = photoMap[days[dayIdx].stops[stopIdx].id]
                }
            }

            // Use the first available stop photo as cover
            let coverURL = days.flatMap { $0.stops }.compactMap { $0.imageURL }.first

            let trip = Trip(
                id: UUID().uuidString,
                userId: userId,
                tripTitle: "Trip to \(dest)",
                destination: dest,
                startDate: startDate,
                durationDays: plannerDurationDays,
                days: days,
                status: .planned,
                coverPhotoURL: coverURL,
                createdAt: Date()
            )

            // Save BEFORE setting generatedTrip — do not navigate on save failure
            do {
                try await FirebaseService.shared.saveTrip(trip)
            } catch {
                errorMessage = "Failed to save trip. Please try again."
                isGenerating = false
                return
            }

            trips.insert(trip, at: 0)
            generatedTrip = trip
            isGenerating = false

        } catch {
            errorMessage = error.localizedDescription
            isGenerating = false
        }
    }

    private func fetchStopPhotos(days: [TripDay], destination: String) async -> [String: String] {
        await withTaskGroup(of: (String, String?).self) { group in
            for day in days {
                for stop in day.stops {
                    group.addTask {
                        let url = await UnsplashService.shared.fetchStopPhoto(
                            stopName: stop.name,
                            destination: destination
                        )
                        return (stop.id, url)
                    }
                }
            }
            var result: [String: String] = [:]
            for await (id, url) in group {
                if let url { result[id] = url }
            }
            return result
        }
    }

    // MARK: - Trip management

    func deleteTrip(_ trip: Trip) {
        Task { @MainActor in
            do {
                try await FirebaseService.shared.deleteTrip(tripId: trip.id)
                trips.removeAll { $0.id == trip.id }
            } catch {
                print("Delete error: \(error)")
            }
        }
    }

    func markTripComplete(_ trip: Trip) {
        Task { @MainActor in
            do {
                try await FirebaseService.shared.updateTripStatus(tripId: trip.id, status: .completed)
                if let idx = trips.firstIndex(where: { $0.id == trip.id }) {
                    trips[idx].status = .completed
                }
            } catch {
                print("Status update error: \(error)")
            }
        }
    }

    func updateTripCustomization(
        trip: Trip,
        customTitle: String?,
        customSubtitle: String?,
        customFlag: String?,
        coverPhotoURL: String?
    ) {
        Task { @MainActor in
            do {
                try await FirebaseService.shared.updateTripCustomization(
                    tripId: trip.id,
                    customTitle: customTitle,
                    customSubtitle: customSubtitle,
                    customFlag: customFlag,
                    coverPhotoURL: coverPhotoURL
                )
                if let idx = trips.firstIndex(where: { $0.id == trip.id }) {
                    trips[idx].customTitle    = customTitle
                    trips[idx].customSubtitle = customSubtitle
                    trips[idx].customFlag     = customFlag
                    if let url = coverPhotoURL { trips[idx].coverPhotoURL = url }
                }
            } catch {
                print("Customization update error: \(error)")
            }
        }
    }

    func markTripActive(_ trip: Trip) {
        Task { @MainActor in
            do {
                try await FirebaseService.shared.updateTripStatus(tripId: trip.id, status: .active)
                if let idx = trips.firstIndex(where: { $0.id == trip.id }) {
                    trips[idx].status = .active
                }
            } catch {
                print("Status update error: \(error)")
            }
        }
    }

    // MARK: - Computed

    var upcomingTrips: [Trip] {
        trips.filter { $0.status == .planned || $0.status == .active }
             .sorted { $0.startDate < $1.startDate }
    }

    var pastTrips: [Trip] {
        trips.filter { $0.status == .completed }
             .sorted { $0.startDate > $1.startDate }
    }

    var canGenerate: Bool {
        !plannerDestination.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var plannerSummaryText: String {
        let dest = plannerDestination.trimmingCharacters(in: .whitespaces)
        let interests = plannerInterests.prefix(2).joined(separator: ", ")
        if interests.isEmpty {
            return "\(plannerDurationDays) days in \(dest)"
        }
        return "\(plannerDurationDays) days in \(dest) · \(interests)"
    }
}
