import Foundation

@MainActor
final class ItineraryViewModel: ObservableObject {
    @Published var trip: Trip
    @Published var selectedDayIndex = 0
    @Published var errorMessage: String?

    private let firebase = FirebaseService.shared

    init(trip: Trip) {
        self.trip = trip
    }

    var selectedDay: TripDay? {
        guard trip.days.indices.contains(selectedDayIndex) else { return nil }
        return trip.days[selectedDayIndex]
    }
}
