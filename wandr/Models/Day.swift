import Foundation

struct Day: Identifiable, Codable {
    let id: String
    var date: Date
    var dayNumber: Int
    var stops: [Stop]
    var notes: String?
    var weather: WeatherSnapshot?

    struct WeatherSnapshot: Codable {
        var temperatureC: Double
        var conditionCode: Int
        var description: String
    }
}
