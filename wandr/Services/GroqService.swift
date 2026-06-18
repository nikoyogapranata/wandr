import Foundation

// MARK: - Destination suggestion model (used by HomeViewModel + HomeView)

struct DestinationSuggestion: Identifiable, Codable {
    let id: UUID
    let city: String
    let country: String
    let flag: String
    let shortDescription: String
    let tags: [String]
    var photoURL: String?

    enum CodingKeys: String, CodingKey {
        case city, country, flag, shortDescription, tags
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id              = UUID()
        city            = try container.decode(String.self,   forKey: .city)
        country         = try container.decode(String.self,   forKey: .country)
        flag            = try container.decode(String.self,   forKey: .flag)
        shortDescription = try container.decode(String.self,  forKey: .shortDescription)
        tags            = try container.decode([String].self, forKey: .tags)
        photoURL        = nil
    }
}

// MARK: - Groq itinerary response types

struct GroqItineraryResponse: Decodable {
    let days: [GroqDay]
}

struct GroqDay: Decodable {
    let dayNumber: Int
    let stops: [GroqStop]
    enum CodingKeys: String, CodingKey { case dayNumber = "day_number", stops }
}

struct GroqStop: Decodable {
    let name: String
    let category: String
    let address: String
    let latitude: Double
    let longitude: Double
    let startTime: String?
    let arrivalTime: String?
    let duration: Int?
    let notes: String?
    enum CodingKeys: String, CodingKey {
        case name, category, address, latitude, longitude, notes, duration
        case startTime   = "start_time"
        case arrivalTime = "arrival_time"
    }
}

// MARK: - Groq-specific errors

enum GroqError: LocalizedError {
    case invalidURL, badResponse, emptyResponse, parseError

    var errorDescription: String? {
        switch self {
        case .invalidURL:    return "Invalid API URL"
        case .badResponse:   return "Bad server response"
        case .emptyResponse: return "Empty AI response"
        case .parseError:    return "Failed to parse AI response"
        }
    }
}

final class GroqService {
    static let shared = GroqService()
    private let network = NetworkManager.shared
    private let baseURL = "https://api.groq.com/openai/v1"
    private init() {}

    struct ChatMessage: Codable {
        let role: String
        let content: String
    }

    struct ChatRequest: Codable {
        let model: String
        let messages: [ChatMessage]
        let temperature: Double
        let maxTokens: Int

        enum CodingKeys: String, CodingKey {
            case model, messages, temperature
            case maxTokens = "max_tokens"
        }
    }

    struct ChatResponse: Codable {
        struct Choice: Codable {
            struct Message: Codable { let content: String }
            let message: Message
        }
        let choices: [Choice]
    }

    private var headers: [String: String] {
        ["Authorization": "Bearer \(Config.groqAPIKey)"]
    }

    func complete(prompt: String, systemPrompt: String? = nil, model: String = Config.groqTextModel) async throws -> String {
        var messages: [ChatMessage] = []
        if let system = systemPrompt {
            messages.append(ChatMessage(role: "system", content: system))
        }
        messages.append(ChatMessage(role: "user", content: prompt))

        let body = ChatRequest(model: model, messages: messages, temperature: 0.7, maxTokens: 2048)
        let url = URL(string: "\(baseURL)/chat/completions")!
        let response: ChatResponse = try await network.post(url: url, body: body, headers: headers)
        return response.choices.first?.message.content ?? ""
    }

    // MARK: - Personalized destination suggestions

    func fetchDestinationSuggestions(
        interests: [String],
        travelStyle: String,
        pace: String
    ) async throws -> [DestinationSuggestion] {

        let interestsList = interests.isEmpty ? "general travel" : interests.joined(separator: ", ")
        let style         = travelStyle.isEmpty ? "mid-range" : travelStyle
        let paceDesc      = pace.isEmpty ? "relaxed" : pace

        let systemPrompt = "You are a travel expert. Always respond with valid JSON only. Never include markdown formatting or code blocks."

        let prompt = """
        Suggest exactly 8 unique travel destinations personalized for someone with these preferences:
        - Interests: \(interestsList)
        - Travel style: \(style)
        - Pace preference: \(paceDesc)

        Return ONLY a valid JSON array with exactly 8 objects. No explanation, no markdown, no code blocks.

        Each object must have exactly these fields:
        {
          "city": "city name",
          "country": "country name",
          "flag": "flag emoji",
          "shortDescription": "one compelling sentence about why this fits them",
          "tags": ["tag1", "tag2", "tag3"]
        }

        Make destinations diverse across continents. Match travel style:
        - budget: hostels, street food, free attractions
        - mid-range: comfortable hotels, local restaurants, mix of paid/free
        - luxury: 5-star hotels, fine dining, exclusive experiences
        """

        let content = try await complete(
            prompt: prompt,
            systemPrompt: systemPrompt,
            model: Config.groqTextModel
        )

        let cleaned = content
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let jsonData = cleaned.data(using: .utf8) else {
            throw GroqError.parseError
        }

        return try JSONDecoder().decode([DestinationSuggestion].self, from: jsonData)
    }

    func generateItinerary(
        destination: String,
        durationDays: Int,
        interests: [String],
        travelStyle: String,
        startDate: Date,
        groupSize: String = "Solo",
        accommodation: String = "Hotel",
        transport: String = "Public Transit",
        dietary: [String] = [],
        activityLevel: String = "Moderate"
    ) async throws -> GroqItineraryResponse {

        let interestsList = interests.isEmpty ? "general sightseeing" : interests.joined(separator: ", ")
        let style         = travelStyle.isEmpty ? "mid-range" : travelStyle
        let dietaryNote   = dietary.isEmpty ? "No restrictions" : dietary.joined(separator: ", ")

        let oneDayNote = durationDays == 1
            ? "For a 1-day trip, create 5-6 stops covering morning, afternoon, and evening. Make each stop brief (30-60 min) and geographically efficient.\n"
            : ""

        let systemPrompt = "You are an expert travel planner. Always respond with valid JSON only. Never include markdown or code blocks."

        let prompt = """
        \(oneDayNote)Create a detailed \(durationDays)-day travel itinerary for \(destination).
        Travel style: \(style). Interests: \(interestsList).

        Additional preferences:
        - Group: \(groupSize)
        - Accommodation: \(accommodation)
        - Transport: \(transport)
        - Dietary: \(dietaryNote)
        - Activity level: \(activityLevel)

        Rules based on preferences:
        - For Solo group: include solo-friendly cafes, solo travel tips in notes
        - For Family group: include family-friendly stops, avoid late night venues
        - For Walking transport: keep stops within walkable distance per day
        - Respect dietary restrictions when suggesting food stops

        Return ONLY valid JSON matching this exact structure, no markdown, no explanation:
        {
          "days": [
            {
              "day_number": 1,
              "stops": [
                {
                  "name": "Place Name",
                  "category": "attraction",
                  "address": "Full address",
                  "latitude": 0.0,
                  "longitude": 0.0,
                  "start_time": "09:00",
                  "arrival_time": "09:00",
                  "duration": 90,
                  "notes": "3-4 rich sentences about this place: its history, what makes it unique, what visitors experience there, and why it matches the traveler's interests. Be specific and evocative, not generic."
                }
              ]
            }
          ]
        }

        Rules:
        - category must be one of: attraction, restaurant, cafe, hotel, transport, shopping, nature, other
        - Include 4-6 stops per day
        - Use real coordinates for the destination
        - duration is in minutes
        - start_time and arrival_time are "HH:MM" 24-hour format; arrival_time accounts for previous stop duration and travel time, Day 1 starts at 09:00
        """

        let content = try await complete(prompt: prompt, systemPrompt: systemPrompt, model: Config.groqTextModel)

        let cleaned = content
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let jsonData = cleaned.data(using: .utf8) else {
            throw GroqError.parseError
        }

        return try JSONDecoder().decode(GroqItineraryResponse.self, from: jsonData)
    }

    func generatePlaceOneLiners(
        places: [NearbyPlace],
        interests: [String],
        travelStyle: String
    ) async throws -> [String: String] {
        let placesList = places.prefix(15)
            .map { "\($0.id): \($0.name) (\($0.category.rawValue))" }
            .joined(separator: "\n")

        let interestsList = interests.isEmpty ? "general travel" : interests.joined(separator: ", ")

        let prompt = """
        You are a travel expert. For each place below,
        write ONE compelling sentence (max 12 words)
        about why a traveler who loves \(interestsList)
        with \(travelStyle) travel style would enjoy it.

        Places:
        \(placesList)

        Return ONLY valid JSON. No markdown. No explanation.
        Format:
        {
          "placeId": "one sentence here",
          "placeId2": "one sentence here"
        }

        Use the exact IDs provided as keys.
        Keep each sentence under 12 words.
        Make them specific and enticing, not generic.
        """

        let content = try await complete(
            prompt: prompt,
            systemPrompt: "Return only valid JSON. No markdown.",
            model: Config.groqTextModel
        )

        let cleaned = content
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let jsonData = cleaned.data(using: .utf8),
              let dict = try? JSONSerialization.jsonObject(with: jsonData) as? [String: String]
        else { return [:] }

        return dict
    }

    // MARK: - Journal Generation

    func generateTravelJournal(trip: Trip) async throws -> [JournalBlock] {
        let daysSummary = trip.days.map { day in
            let stopNames = day.stops
                .map { "- \($0.name) (\($0.category.rawValue)): \($0.notes ?? "a memorable stop")" }
                .joined(separator: "\n")
            return "Day \(day.dayNumber):\n\(stopNames)"
        }.joined(separator: "\n\n")

        let durationText = "\(trip.durationDays) day\(trip.durationDays > 1 ? "s" : "")"

        let prompt = """
        Write a personal travel journal for a \(durationText) trip to \(trip.destination).

        Places visited:
        \(daysSummary)

        Return ONLY a valid JSON array of block objects.
        No markdown. No explanation. Raw JSON only.

        Each block must have "type" and "text" fields.
        Available types: title, subtitle, body, bullet, divider

        Required structure:
        - First block: type "title" — evocative trip title (not just city name)
          e.g. "Lost in the Lantern Light of Kyoto"
        - Second block: type "subtitle" — one poetic line summarizing the journey
        - Then: mix of body, bullet, divider blocks
        - Use divider between day sections
        - Use bullets for memorable highlights, foods tried, or tips
        - Use body for narrative paragraphs
        - Each body block: 3-5 sentences, vivid prose
        - Total blocks: 15-25
        - Writing style: first person, warm, vivid, personal like a private travel diary
        - Reference specific places naturally
        - Include sensory details and emotions

        Example format:
        [
          {"type": "title", "text": "Lost in the Lantern Light of Kyoto"},
          {"type": "subtitle", "text": "Five days of temples, matcha, and magic"},
          {"type": "body", "text": "The bullet train slid into Kyoto..."},
          {"type": "divider", "text": ""},
          {"type": "body", "text": "Day two started before sunrise..."},
          {"type": "bullet", "text": "Matcha ice cream at Nishiki Market"},
          {"type": "bullet", "text": "The bamboo grove at 6am — completely empty"}
        ]
        """

        let requestBody: [String: Any] = [
            "model": Config.groqTextModel,
            "max_tokens": 2000,
            "temperature": 0.85,
            "messages": [
                [
                    "role": "system",
                    "content": "You are a talented travel writer. Always respond with valid JSON array only. Never include markdown, code blocks, or explanations. Return only the raw JSON array."
                ],
                ["role": "user", "content": prompt]
            ]
        ]

        guard let url = URL(string: "\(baseURL)/chat/completions") else {
            throw GroqError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(Config.groqAPIKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        request.timeoutInterval = 45

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw GroqError.badResponse
        }

        let groqResponse = try JSONDecoder().decode(ChatResponse.self, from: data)
        guard let content = groqResponse.choices.first?.message.content else {
            throw GroqError.emptyResponse
        }

        let cleaned = content
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let jsonData = cleaned.data(using: .utf8) else {
            throw GroqError.parseError
        }

        guard let rawArray = try? JSONSerialization.jsonObject(with: jsonData) as? [[String: String]] else {
            throw GroqError.parseError
        }

        return rawArray.compactMap { dict in
            guard let typeStr = dict["type"],
                  let type = JournalBlockType(rawValue: typeStr)
            else { return nil }
            return JournalBlock(type: type, text: dict["text"] ?? "")
        }
    }

    func analyzeImage(base64Image: String, prompt: String) async throws -> String {
        struct VisionMessage: Codable {
            let role: String
            let content: [VisionContent]
        }
        struct VisionContent: Codable {
            let type: String
            let text: String?
            let imageURL: VisionImageURL?
            enum CodingKeys: String, CodingKey {
                case type, text
                case imageURL = "image_url"
            }
        }
        struct VisionImageURL: Codable { let url: String }

        struct VisionRequest: Codable {
            let model: String
            let messages: [VisionMessage]
            let maxTokens: Int
            enum CodingKeys: String, CodingKey {
                case model, messages
                case maxTokens = "max_tokens"
            }
        }

        let content: [VisionContent] = [
            VisionContent(type: "text", text: prompt, imageURL: nil),
            VisionContent(type: "image_url", text: nil, imageURL: VisionImageURL(url: "data:image/jpeg;base64,\(base64Image)"))
        ]
        let message = VisionMessage(role: "user", content: content)
        let body = VisionRequest(model: Config.groqVisionModel, messages: [message], maxTokens: 1024)
        let url = URL(string: "\(baseURL)/chat/completions")!
        let response: ChatResponse = try await network.post(url: url, body: body, headers: headers)
        return response.choices.first?.message.content ?? ""
    }
}
