import Foundation

final class WikipediaService {
    static let shared = WikipediaService()
    private let network = NetworkManager.shared
    private init() {}

    struct ArticleSummary: Codable {
        let title: String
        let extract: String
        let contentURLs: ContentURLs?
        let thumbnail: Thumbnail?

        enum CodingKeys: String, CodingKey {
            case title, extract
            case contentURLs = "content_urls"
            case thumbnail
        }

        struct ContentURLs: Codable {
            let desktop: DesktopURL
            struct DesktopURL: Codable { let page: String }
        }

        struct Thumbnail: Codable { let source: String }
    }

    func summary(for title: String) async throws -> ArticleSummary {
        let encoded = title.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? title
        let url = URL(string: "\(Config.wikipediaBaseURL)/page/summary/\(encoded)")!
        return try await network.get(url: url)
    }

    func search(query: String, limit: Int = 5) async throws -> [String] {
        var components = URLComponents(string: "https://en.wikipedia.org/w/api.php")!
        components.queryItems = [
            URLQueryItem(name: "action", value: "opensearch"),
            URLQueryItem(name: "search", value: query),
            URLQueryItem(name: "limit", value: "\(limit)"),
            URLQueryItem(name: "format", value: "json")
        ]

        struct OpenSearchResponse: Codable {
            let titles: [String]
            init(from decoder: Decoder) throws {
                var container = try decoder.unkeyedContainer()
                _ = try container.decode(String.self)
                titles = try container.decode([String].self)
            }
        }

        let response: OpenSearchResponse = try await network.get(url: components.url!)
        return response.titles
    }
}
