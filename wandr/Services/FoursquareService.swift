import Foundation
import CoreLocation

final class OverpassService {
    static let shared = OverpassService()
    private let baseURL = "https://overpass-api.de/api/interpreter"
    private init() {}

    // MARK: - Place (mirrors old FoursquareService.Place — DiscoveryViewModel/View depend on this shape)

    struct Place: Codable, Identifiable {
        let fsqID: String
        let name: String
        let categories: [Category]
        let location: Location
        let rating: Double?
        let photos: [Photo]?

        var id: String { fsqID }

        struct Category: Codable {
            let id: Int
            let name: String
            let icon: Icon
            struct Icon: Codable { let prefix: String; let suffix: String }
        }

        struct Location: Codable {
            let address: String?
            let locality: String?
            let country: String?
            let lat: Double
            let lng: Double
        }

        struct Photo: Codable {
            let prefix: String
            let suffix: String
            func url(size: String = "300x300") -> String { "\(prefix)\(size)\(suffix)" }
        }
    }

    // MARK: - Overpass response

    private struct OverpassResponse: Decodable {
        let elements: [Element]
    }

    private struct Element: Decodable {
        let id: Int
        let lat: Double?
        let lon: Double?
        let tags: [String: String]?
    }

    // MARK: - Query builder

    private func buildQuery(lat: Double, lng: Double, radius: Int, category: PlaceCategory, outputLimit: Int) -> String {
        let coords = "around:\(radius),\(lat),\(lng)"

        let nodes: String
        switch category {
        case .all:
            nodes = """
              node["amenity"]["name"](\(coords));
              node["tourism"]["name"](\(coords));
              node["leisure"]["name"](\(coords));
            """
        case .food:
            nodes = #"node["amenity"~"^(restaurant|food_court|fast_food)$"]["name"]("# + coords + ");"
        case .cafe:
            nodes = #"node["amenity"="cafe"]["name"]("# + coords + ");"
        case .culture:
            nodes = """
              node["tourism"~"^(museum|gallery|artwork|attraction)$"]["name"](\(coords));
              node["amenity"~"^(theatre|cinema)$"]["name"](\(coords));
            """
        case .nature:
            nodes = #"node["leisure"~"^(park|nature_reserve|garden)$"]["name"]("# + coords + ");"
        case .nightlife:
            nodes = #"node["amenity"~"^(bar|nightclub|pub)$"]["name"]("# + coords + ");"
        case .shopping:
            nodes = """
              node["shop"]["name"](\(coords));
              node["amenity"="marketplace"]["name"](\(coords));
            """
        }

        return "[out:json][timeout:15];\n(\(nodes));\nout body \(outputLimit);"
    }

    // MARK: - Network fetch

    private func fetchElements(query: String) async throws -> [Element] {
        guard let url = URL(string: baseURL) else { throw NetworkError.invalidURL }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 20
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        request.httpBody = "data=\(encoded)".data(using: .utf8)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw NetworkError.invalidResponse
        }
        return try JSONDecoder().decode(OverpassResponse.self, from: data).elements
    }

    // MARK: - Tag helpers

    private func mapCategory(_ tags: [String: String]) -> PlaceCategory {
        switch tags["amenity"] ?? "" {
        case "restaurant", "food_court", "fast_food": return .food
        case "cafe":                                   return .cafe
        case "bar", "nightclub", "pub":                return .nightlife
        case "theatre", "cinema":                      return .culture
        case "marketplace":                            return .shopping
        default: break
        }
        switch tags["tourism"] ?? "" {
        case "museum", "gallery", "artwork", "attraction": return .culture
        default: break
        }
        switch tags["leisure"] ?? "" {
        case "park", "nature_reserve", "garden": return .nature
        default: break
        }
        if tags["shop"] != nil { return .shopping }
        return .culture
    }

    private func categoryName(_ tags: [String: String]) -> String {
        if let v = tags["amenity"] { return v.replacingOccurrences(of: "_", with: " ").capitalized }
        if let v = tags["tourism"] { return v.capitalized }
        if let v = tags["leisure"] { return v.capitalized }
        if tags["shop"] != nil    { return "Shop" }
        return "Place"
    }

    private func buildAddress(_ tags: [String: String]) -> String {
        [tags["addr:street"], tags["addr:city"]].compactMap { $0 }.joined(separator: ", ")
    }

    private func namedNodes(_ elements: [Element]) -> [Element] {
        elements.filter {
            guard let tags = $0.tags, let name = tags["name"], !name.isEmpty,
                  $0.lat != nil, $0.lon != nil else { return false }
            return true
        }
    }

    // MARK: - searchNearby → [NearbyPlace]  (DiscoverViewModel)

    func searchNearby(
        latitude: Double,
        longitude: Double,
        category: PlaceCategory = .all,
        radius: Int = 1500,
        limit: Int = 20
    ) async throws -> [NearbyPlace] {
        let query = buildQuery(lat: latitude, lng: longitude, radius: radius,
                               category: category, outputLimit: limit * 4)
        let elements = try await fetchElements(query: query)
        let userLocation = CLLocation(latitude: latitude, longitude: longitude)

        return Array(namedNodes(elements).prefix(limit)).map { el in
            let tags = el.tags ?? [:]
            let elLat = el.lat!, elLon = el.lon!
            let dist = CLLocation(latitude: elLat, longitude: elLon).distance(from: userLocation)
            return NearbyPlace(
                id: "\(el.id)",
                name: tags["name"] ?? "Unknown",
                category: mapCategory(tags),
                latitude: elLat,
                longitude: elLon,
                address: buildAddress(tags),
                distance: dist,
                rating: nil,
                foursquareId: "\(el.id)"
            )
        }
    }

    // MARK: - searchNearby → [Place]  (DiscoveryViewModel)

    func searchNearby(
        coordinate: CLLocationCoordinate2D,
        query searchQuery: String? = nil,
        radius: Int = 1000,
        limit: Int = 20
    ) async throws -> [Place] {
        let query = buildQuery(lat: coordinate.latitude, lng: coordinate.longitude,
                               radius: radius, category: .all, outputLimit: limit * 4)
        let elements = try await fetchElements(query: query)

        return Array(
            namedNodes(elements)
                .filter { el in
                    guard let sq = searchQuery, !sq.isEmpty else { return true }
                    return (el.tags?["name"] ?? "").localizedCaseInsensitiveContains(sq)
                }
                .prefix(limit)
        ).map { el in
            let tags = el.tags ?? [:]
            let addr = buildAddress(tags)
            return Place(
                fsqID: "\(el.id)",
                name: tags["name"] ?? "Unknown",
                categories: [Place.Category(
                    id: 0,
                    name: categoryName(tags),
                    icon: Place.Category.Icon(prefix: "", suffix: "")
                )],
                location: Place.Location(
                    address: addr.isEmpty ? nil : addr,
                    locality: tags["addr:city"],
                    country: tags["addr:country"],
                    lat: el.lat!,
                    lng: el.lon!
                ),
                rating: nil,
                photos: nil
            )
        }
    }

    // MARK: - placeDetails (unused by active views — stub)

    func placeDetails(fsqID: String) async throws -> Place {
        throw NetworkError.invalidURL
    }
}

typealias FoursquareService = OverpassService
