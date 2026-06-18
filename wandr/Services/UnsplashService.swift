import Foundation

final class UnsplashService {
    static let shared = UnsplashService()
    private let network = NetworkManager.shared
    private let baseURL = "https://api.unsplash.com"
    private init() {}

    struct Photo: Codable, Identifiable {
        let id: String
        let description: String?
        let urls: URLs
        let user: UnsplashUser

        struct URLs: Codable {
            let raw: String
            let full: String
            let regular: String
            let thumb: String
        }

        struct UnsplashUser: Codable {
            let name: String
            let username: String
        }
    }

    struct SearchResponse: Codable {
        let results: [Photo]
        let total: Int
    }

    private var headers: [String: String] {
        ["Authorization": "Client-ID \(Config.unsplashAccessKey)"]
    }

    func search(query: String, perPage: Int = 10) async throws -> [Photo] {
        var components = URLComponents(string: "\(baseURL)/search/photos")!
        components.queryItems = [
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "per_page", value: "\(perPage)"),
            URLQueryItem(name: "orientation", value: "landscape")
        ]
        let response: SearchResponse = try await network.get(url: components.url!, headers: headers)
        return response.results
    }

    // MARK: - City photo for destination cards (portrait orientation)

    func fetchCityPhoto(city: String, country: String) async -> String? {
        let query = "\(city) \(country) travel landmark"
        var components = URLComponents(string: "\(baseURL)/search/photos")!
        components.queryItems = [
            URLQueryItem(name: "query",       value: query),
            URLQueryItem(name: "per_page",    value: "5"),
            URLQueryItem(name: "orientation", value: "portrait"),
        ]
        guard let url = components.url else { return nil }
        do {
            let response: SearchResponse = try await network.get(url: url, headers: headers)
            let photos = response.results
            guard !photos.isEmpty else { return nil }
            return photos[Int.random(in: 0..<min(photos.count, 5))].urls.regular
        } catch {
            print("Unsplash error for \(city): \(error.localizedDescription)")
            return nil
        }
    }

    // MARK: - Stop photo for individual places

    func fetchStopPhoto(stopName: String, destination: String) async -> String? {
        let queries = [
            "\(stopName) \(destination)",
            "\(stopName) landmark travel",
            "\(destination) travel photography"
        ]
        for query in queries {
            if let url = await fetchWithQuery(query) { return url }
        }
        return nil
    }

    private func fetchWithQuery(_ query: String) async -> String? {
        var components = URLComponents(string: "\(baseURL)/search/photos")!
        components.queryItems = [
            URLQueryItem(name: "query",       value: query),
            URLQueryItem(name: "per_page",    value: "5"),
            URLQueryItem(name: "orientation", value: "landscape"),
        ]
        guard let url = components.url else { return nil }
        do {
            let response: SearchResponse = try await network.get(url: url, headers: headers)
            guard !response.results.isEmpty else { return nil }
            let idx = Int.random(in: 0..<min(response.results.count, 5))
            return response.results[idx].urls.regular
        } catch {
            return nil
        }
    }

    // Fetch photos for multiple destinations concurrently — returns [city: photoURL]
    func fetchPhotos(for destinations: [DestinationSuggestion]) async -> [String: String] {
        await withTaskGroup(of: (String, String?).self) { group in
            for dest in destinations {
                group.addTask {
                    let url = await self.fetchCityPhoto(city: dest.city, country: dest.country)
                    return (dest.city, url)
                }
            }
            var results: [String: String] = [:]
            for await (city, url) in group {
                if let url { results[city] = url }
            }
            return results
        }
    }

    func randomPhoto(query: String) async throws -> Photo {
        var components = URLComponents(string: "\(baseURL)/photos/random")!
        components.queryItems = [
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "orientation", value: "landscape")
        ]
        return try await network.get(url: components.url!, headers: headers)
    }
}
