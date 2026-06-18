import Foundation

@MainActor
final class HistoryViewModel: ObservableObject {
    @Published var completedTrips: [Trip] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let firebase = FirebaseService.shared

    func loadHistory(for userId: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let trips = try await firebase.fetchTrips(userId: userId)
            completedTrips = trips.filter { $0.status == .completed }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
