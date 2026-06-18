import Foundation
import CoreLocation

final class WeatherService {
    static let shared = WeatherService()
    private let network = NetworkManager.shared
    private init() {}

    struct WeatherResponse: Codable {
        let daily: DailyWeather
        struct DailyWeather: Codable {
            let time: [String]
            let weathercode: [Int]
            let temperature2mMax: [Double]
            let temperature2mMin: [Double]
            enum CodingKeys: String, CodingKey {
                case time, weathercode
                case temperature2mMax = "temperature_2m_max"
                case temperature2mMin = "temperature_2m_min"
            }
        }
    }

    struct DayForecast {
        let date: String
        let weatherCode: Int
        let maxTempC: Double
        let minTempC: Double

        var conditionDescription: String { WMOCode.description(for: weatherCode) }
    }

    func fetchForecast(coordinate: CLLocationCoordinate2D, days: Int = 7) async throws -> [DayForecast] {
        var components = URLComponents(string: "\(Config.openMeteoBaseURL)/forecast")!
        components.queryItems = [
            URLQueryItem(name: "latitude", value: "\(coordinate.latitude)"),
            URLQueryItem(name: "longitude", value: "\(coordinate.longitude)"),
            URLQueryItem(name: "daily", value: "weathercode,temperature_2m_max,temperature_2m_min"),
            URLQueryItem(name: "forecast_days", value: "\(days)"),
            URLQueryItem(name: "timezone", value: "auto")
        ]
        let response: WeatherResponse = try await network.get(url: components.url!)
        return zip(response.daily.time.indices, response.daily.time).map { i, date in
            DayForecast(
                date: date,
                weatherCode: response.daily.weathercode[i],
                maxTempC: response.daily.temperature2mMax[i],
                minTempC: response.daily.temperature2mMin[i]
            )
        }
    }
}

private enum WMOCode {
    static func description(for code: Int) -> String {
        switch code {
        case 0: return "Clear sky"
        case 1, 2, 3: return "Partly cloudy"
        case 45, 48: return "Foggy"
        case 51, 53, 55: return "Drizzle"
        case 61, 63, 65: return "Rainy"
        case 71, 73, 75: return "Snowy"
        case 80, 81, 82: return "Showers"
        case 95: return "Thunderstorm"
        default: return "Variable"
        }
    }
}
