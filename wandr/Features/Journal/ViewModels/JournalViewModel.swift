import Foundation
import FirebaseAuth
import FirebaseFirestore

class JournalViewModel: ObservableObject {

    @Published var completedTrips: [Trip] = []
    @Published var isLoadingTrips: Bool = false
    @Published var journals: [String: String] = [:]
    @Published var journalBlocks: [String: [JournalBlock]] = [:]
    @Published var generatingTripId: String? = nil
    @Published var generationError: String? = nil

    init() {
        loadData()
    }

    func loadData() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        isLoadingTrips = true

        Task {
            do {
                let allTrips = try await FirebaseService.shared.fetchTrips(userId: uid)
                let completed = allTrips.filter { $0.status == .completed }
                let existingJournals = try await FirebaseService.shared.loadAllJournals(userId: uid)

                await MainActor.run {
                    self.completedTrips = completed
                    self.journals = existingJournals
                    self.isLoadingTrips = false
                }

                // Load blocks for each trip asynchronously
                Task {
                    for tripId in existingJournals.keys {
                        if let blocks = await loadJournalBlocks(tripId: tripId) {
                            await MainActor.run {
                                self.journalBlocks[tripId] = blocks
                            }
                        }
                    }
                }
            } catch {
                await MainActor.run {
                    self.isLoadingTrips = false
                }
            }
        }
    }

    func generateJournal(for trip: Trip) async {
        guard generatingTripId == nil else { return }

        await MainActor.run {
            generatingTripId = trip.id
            generationError = nil
        }

        do {
            let blocks = try await GroqService.shared.generateTravelJournal(trip: trip)

            guard let uid = Auth.auth().currentUser?.uid else {
                await MainActor.run { generatingTripId = nil }
                return
            }

            let plainText = JournalBlock.toPlainText(blocks)
            try await FirebaseService.shared.saveJournalEntry(tripId: trip.id, userId: uid, content: plainText)
            try await saveJournalBlocks(tripId: trip.id, userId: uid, blocks: blocks)

            await MainActor.run {
                self.journals[trip.id] = plainText
                self.journalBlocks[trip.id] = blocks
                self.generatingTripId = nil
            }
        } catch {
            await MainActor.run {
                self.generationError = error.localizedDescription
                self.generatingTripId = nil
            }
        }
    }

    func saveEdits(tripId: String, content: String) {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        journals[tripId] = content
        Task {
            try? await FirebaseService.shared.saveJournalEntry(
                tripId: tripId,
                userId: uid,
                content: content
            )
        }
    }

    func saveBlocks(tripId: String, blocks: [JournalBlock]) {
        guard let uid = Auth.auth().currentUser?.uid else { return }

        journalBlocks[tripId] = blocks
        journals[tripId] = JournalBlock.toPlainText(blocks)

        Task {
            try? await saveJournalBlocks(tripId: tripId, userId: uid, blocks: blocks)
        }
    }

    func hasJournal(for tripId: String) -> Bool {
        journals[tripId] != nil && !(journals[tripId]?.isEmpty ?? true)
    }

    func wordCount(for tripId: String) -> Int {
        guard let blocks = journalBlocks[tripId] else {
            return journals[tripId]?
                .components(separatedBy: .whitespaces)
                .filter { !$0.isEmpty }
                .count ?? 0
        }
        return blocks
            .filter { $0.type != .divider && $0.type != .photo }
            .map { $0.text }
            .joined(separator: " ")
            .components(separatedBy: .whitespaces)
            .filter { !$0.isEmpty }
            .count
    }

    // MARK: - Block Persistence

    func saveJournalBlocks(tripId: String, userId: String, blocks: [JournalBlock]) async throws {
        guard let data = try? JSONEncoder().encode(blocks),
              let jsonStr = String(data: data, encoding: .utf8)
        else { return }

        let db = Firestore.firestore()
        try await db.collection("journals")
            .document(tripId)
            .setData([
                "blocksJSON": jsonStr,
                "userId": userId,
                "updatedAt": Timestamp(date: Date())
            ], merge: true)
    }

    func loadJournalBlocks(tripId: String) async -> [JournalBlock]? {
        let db = Firestore.firestore()
        guard let doc = try? await db.collection("journals").document(tripId).getDocument(),
              let jsonStr = doc.data()?["blocksJSON"] as? String,
              let data = jsonStr.data(using: .utf8),
              let blocks = try? JSONDecoder().decode([JournalBlock].self, from: data)
        else { return nil }
        return blocks
    }
}
