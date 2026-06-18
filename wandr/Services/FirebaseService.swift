import Foundation
import FirebaseFirestore
import FirebaseAuth

final class FirebaseService {
    static let shared = FirebaseService()
    private let db = Firestore.firestore()
    private init() {}

    // MARK: - User Profile

    func saveUserProfile(uid: String, email: String, displayName: String) async throws {
        let data: [String: Any] = [
            "id": uid,
            "email": email,
            "displayName": displayName,
            "createdAt": Timestamp(date: Date()),
            "tasteProfileComplete": false
        ]
        try await db.collection("users").document(uid).setData(data)
    }

    func saveTasteProfile(uid: String, travelStyle: String, interests: [String], pace: String) async throws {
        let data: [String: Any] = [
            "travelStyle": travelStyle,
            "interests": interests,
            "pace": pace,
            "tasteProfileComplete": true
        ]
        try await db.collection("users").document(uid).updateData(data)
    }

    func fetchUser(uid: String) async throws -> User {
        let doc = try await db.collection("users").document(uid).getDocument()
        return try doc.data(as: User.self)
    }

    func saveUser(_ user: User) async throws {
        let data = try Firestore.Encoder().encode(user)
        try await db.collection("users").document(user.id).setData(data, merge: true)
    }

    func checkTasteProfileComplete(uid: String) async throws -> Bool {
        let doc = try await db.collection("users").document(uid).getDocument()
        guard doc.exists, let complete = doc.data()?["tasteProfileComplete"] as? Bool else {
            return false
        }
        return complete
    }

    // MARK: - Trips

    func saveTrip(_ trip: Trip) async throws {
        try await db.collection("trips").document(trip.id).setData(trip.toDict())
    }

    func fetchTrips(userId: String) async throws -> [Trip] {
        let snapshot = try await db.collection("trips")
            .whereField("userId", isEqualTo: userId)
            .order(by: "startDate", descending: true)
            .getDocuments()
        return snapshot.documents.compactMap { Trip.fromDict($0.data()) }
    }

    func updateTripStatus(tripId: String, status: TripStatus) async throws {
        try await db.collection("trips").document(tripId).updateData(["status": status.rawValue])
    }

    func deleteTrip(tripId: String) async throws {
        try await db.collection("trips").document(tripId).delete()
    }

    func updateTripCustomization(
        tripId: String,
        customTitle: String?,
        customSubtitle: String?,
        customFlag: String?,
        coverPhotoURL: String?
    ) async throws {
        var data: [String: Any] = [:]
        data["customTitle"]    = customTitle    ?? FieldValue.delete()
        data["customSubtitle"] = customSubtitle ?? FieldValue.delete()
        data["customFlag"]     = customFlag     ?? FieldValue.delete()
        if let coverPhotoURL { data["coverPhotoURL"] = coverPhotoURL }
        try await db.collection("trips").document(tripId).updateData(data)
    }

    // MARK: - Journal

    func saveJournalEntry(_ entry: JournalEntry) async throws {
        let data = try Firestore.Encoder().encode(entry)
        try await db.collection("journals").document(entry.id).setData(data)
    }

    func fetchJournalEntries(for tripID: String) async throws -> [JournalEntry] {
        let snapshot = try await db.collection("journals")
            .whereField("tripID", isEqualTo: tripID)
            .order(by: "createdAt", descending: true)
            .getDocuments()
        return try snapshot.documents.map { try $0.data(as: JournalEntry.self) }
    }

    func saveJournalEntry(tripId: String, userId: String, content: String) async throws {
        let data: [String: Any] = [
            "tripId": tripId,
            "userId": userId,
            "content": content,
            "updatedAt": Timestamp(date: Date())
        ]
        try await db.collection("journals")
            .document(tripId)
            .setData(data, merge: true)
    }

    func loadJournalEntry(tripId: String) async throws -> String? {
        let doc = try await db.collection("journals")
            .document(tripId)
            .getDocument()
        return doc.data()?["content"] as? String
    }

    func loadAllJournals(userId: String) async throws -> [String: String] {
        let snapshot = try await db.collection("journals")
            .whereField("userId", isEqualTo: userId)
            .getDocuments()
        var result: [String: String] = [:]
        for doc in snapshot.documents {
            if let content = doc.data()["content"] as? String {
                result[doc.documentID] = content
            }
        }
        return result
    }
}
