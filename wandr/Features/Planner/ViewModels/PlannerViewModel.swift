import Foundation
import FirebaseAuth

@MainActor
final class PlannerViewModel: ObservableObject {
    @Published var destination = ""
    @Published var startDate = Date()
    @Published var durationDays: Int = 3
    @Published var travelStyle: String = "mid-range"
    @Published var generatedTrip: Trip?
    @Published var isGenerating = false
    @Published var errorMessage: String?

    private let groq     = GroqService.shared
    private let firebase = FirebaseService.shared

    func generateItinerary() async {
        guard !destination.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        isGenerating = true
        errorMessage = nil

        defer { isGenerating = false }

        guard let userId = Auth.auth().currentUser?.uid else {
            errorMessage = "Not logged in"
            return
        }

        do {
            let response = try await groq.generateItinerary(
                destination: destination,
                durationDays: durationDays,
                interests: [],
                travelStyle: travelStyle,
                startDate: startDate
            )

            let days: [TripDay] = response.days.enumerated().map { (i, gDay) in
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
                        duration: gs.duration,
                        notes: gs.notes
                    )
                }
                return TripDay(id: UUID().uuidString, dayNumber: gDay.dayNumber, date: date, stops: stops)
            }

            generatedTrip = Trip(
                id: UUID().uuidString,
                userId: userId,
                tripTitle: "Trip to \(destination)",
                destination: destination,
                startDate: startDate,
                durationDays: durationDays,
                days: days,
                status: .planned,
                createdAt: Date()
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func saveTrip(_ trip: Trip) async {
        do {
            try await firebase.saveTrip(trip)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
