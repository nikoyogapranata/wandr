import Foundation

enum Config {
    // MARK: - Backend
    static let backendBaseURL = "http://localhost:8000"

    // MARK: - Groq
    static let groqAPIKey = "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"
    static let groqBaseURL = "https://api.groq.com/openai/v1"
    static let groqTextModel = "llama-3.3-70b-versatile"
    static let groqVisionModel = "llama-3.2-11b-vision-preview"

    // MARK: - Unsplash
    static let unsplashAccessKey = "GyXhOxHnEoobQ9rWVJTwP7sa2ZqyJw1-jKbqs-EHZn8"

    // MARK: - Open-Meteo (no key required)
    static let openMeteoBaseURL = "https://api.open-meteo.com/v1"

    // MARK: - Wikipedia (no key required)
    static let wikipediaBaseURL = "https://en.wikipedia.org/api/rest_v1"

    // MARK: - Open Food Facts (no key required)
    static let openFoodFactsBaseURL = "https://world.openfoodfacts.org/api/v2"
}
