import Foundation

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var travelStyle: User.TravelStyle = .cultural
    @Published var notificationsEnabled = true
    @Published var isSaving = false
    @Published var errorMessage: String?

    private var loadedUser: User?
    private let firebase = FirebaseService.shared

    func loadSettings(uid: String) async {
        do {
            let user = try await firebase.fetchUser(uid: uid)
            loadedUser = user
            travelStyle = user.travelStyle
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func saveSettings(uid: String) async {
        guard var user = loadedUser else { return }
        isSaving = true
        defer { isSaving = false }
        user.travelStyle = travelStyle
        do {
            try await firebase.saveUser(user)
            loadedUser = user
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
