import Foundation
import FirebaseAuth
import FirebaseFirestore

class HomeViewModel: ObservableObject {

    @Published var displayName: String = ""
    @Published var userInitial: String = ""
    @Published var userEmail: String = ""
    @Published var travelStyle: String = ""
    @Published var userInterests: [String] = []
    @Published var userPace: String = ""
    @Published var tripCount: Int = 0
    @Published var isLoading: Bool = false

    // Used by DashboardView
    @Published var upcomingTrips: [Trip] = []
    @Published var activeTrip: Trip?

    // Personalized destination suggestions
    @Published var destinations: [DestinationSuggestion] = []
    @Published var isLoadingDestinations: Bool = false
    @Published var destinationsError: String? = nil
    @Published var hasLoadedDestinations: Bool = false

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:  return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<21: return "Good evening"
        default:      return "Good night"
        }
    }

    var personalizedSubtitle: String {
        if travelStyle.isEmpty { return "Where to next?" }
        let styleEmoji: String
        switch travelStyle.lowercased() {
        case "budget":  styleEmoji = "🎒"
        case "luxury":  styleEmoji = "💎"
        default:        styleEmoji = "✈️"
        }
        if let firstInterest = userInterests.first {
            return "\(styleEmoji) \(travelStyle) · \(firstInterest) lover"
        }
        return "\(styleEmoji) \(travelStyle) traveler"
    }

    init() {
        loadUserData()
    }

    func loadUserData() {
        isLoading = true

        guard let user = Auth.auth().currentUser else {
            isLoading = false
            return
        }

        let name = user.displayName ?? "Traveler"
        displayName = name
        userInitial = String(name.prefix(1)).uppercased()
        userEmail = user.email ?? ""

        let db = Firestore.firestore()

        db.collection("users").document(user.uid).getDocument { [weak self] snapshot, _ in
            DispatchQueue.main.async {
                self?.isLoading = false
                if let data = snapshot?.data() {
                    self?.travelStyle   = data["travelStyle"] as? String   ?? ""
                    self?.userInterests = data["interests"]   as? [String] ?? []
                    self?.userPace      = data["pace"]        as? String   ?? ""
                }
                Task { [weak self] in await self?.loadDestinations() }
            }
        }

        db.collection("trips")
            .whereField("userId", isEqualTo: user.uid)
            .getDocuments { [weak self] snapshot, _ in
                DispatchQueue.main.async {
                    self?.tripCount = snapshot?.documents.count ?? 0
                }
            }
    }

    @MainActor
    func loadDestinations() async {
        guard !hasLoadedDestinations else { return }
        isLoadingDestinations = true
        destinationsError = nil

        do {
            var suggestions = try await GroqService.shared.fetchDestinationSuggestions(
                interests: userInterests,
                travelStyle: travelStyle,
                pace: userPace
            )

            let photos = await UnsplashService.shared.fetchPhotos(for: suggestions)

            for i in suggestions.indices {
                suggestions[i].photoURL = photos[suggestions[i].city]
            }

            destinations = suggestions
            isLoadingDestinations = false
            hasLoadedDestinations = true
        } catch {
            destinationsError = error.localizedDescription
            isLoadingDestinations = false
            print("Destination load error: \(error)")
        }
    }
}
