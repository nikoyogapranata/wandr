import Foundation
import CoreLocation
import AVFoundation

@MainActor
final class ARViewModel: ObservableObject {
    @Published var discoveries: [ARDiscovery] = []
    @Published var activeDiscovery: ARDiscovery?
    @Published var isNarrating = false
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let groq = GroqService.shared
    private let wikipedia = WikipediaService.shared
    private let synthesizer = AVSpeechSynthesizer()

    func identify(base64Image: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            let description = try await groq.analyzeImage(base64Image: base64Image, prompt: "Identify the landmark or place of interest in this image. Return its name, a brief historical summary, and interesting facts. Be concise.")
            let discovery = ARDiscovery(
                id: UUID().uuidString,
                placeID: UUID().uuidString,
                placeName: "Identified Place",
                latitude: 0,
                longitude: 0,
                summary: description,
                discoveredAt: Date()
            )
            activeDiscovery = discovery
            discoveries.append(discovery)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func narrateDiscovery(_ discovery: ARDiscovery) {
        let utterance = AVSpeechUtterance(string: discovery.summary)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = 0.5
        isNarrating = true
        synthesizer.speak(utterance)
    }

    func stopNarration() {
        synthesizer.stopSpeaking(at: .immediate)
        isNarrating = false
    }
}
