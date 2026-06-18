import Foundation
import CoreLocation

// MARK: - TripStatus

enum TripStatus: String, Codable {
    case planned, active, completed
}

// MARK: - StopCategory

enum StopCategory: String, Codable, CaseIterable {
    case attraction, restaurant, cafe, hotel, transport, shopping, nature, other

    var icon: String {
        switch self {
        case .attraction: return "star.fill"
        case .restaurant: return "fork.knife"
        case .cafe:       return "cup.and.saucer.fill"
        case .hotel:      return "bed.double.fill"
        case .transport:  return "tram.fill"
        case .shopping:   return "bag.fill"
        case .nature:     return "leaf.fill"
        case .other:      return "mappin.fill"
        }
    }

    var color: String {
        switch self {
        case .attraction: return "F59E0B"
        case .restaurant: return "EF4444"
        case .cafe:       return "8B5CF6"
        case .hotel:      return "3B82F6"
        case .transport:  return "6B7280"
        case .shopping:   return "EC4899"
        case .nature:     return "10B981"
        case .other:      return "6B7280"
        }
    }

    var mapPinColor: String { color }
}

// MARK: - TripStop

struct TripStop: Identifiable, Codable {
    let id: String
    var name: String
    var category: StopCategory
    var address: String
    var latitude: Double
    var longitude: Double
    var startTime: String?
    var arrivalTime: String? = nil
    var duration: Int?
    var notes: String?
    var imageURL: String?
    var rating: Double?

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    func toDict() -> [String: Any] {
        var dict: [String: Any] = [
            "id": id,
            "name": name,
            "category": category.rawValue,
            "address": address,
            "latitude": latitude,
            "longitude": longitude
        ]
        if let startTime   { dict["startTime"]   = startTime   }
        if let arrivalTime { dict["arrivalTime"] = arrivalTime }
        if let duration    { dict["duration"]    = duration    }
        if let notes       { dict["notes"]       = notes       }
        if let imageURL    { dict["imageURL"]    = imageURL    }
        if let rating      { dict["rating"]      = rating      }
        return dict
    }

    static func fromDict(_ dict: [String: Any]) -> TripStop? {
        guard
            let id       = dict["id"]        as? String,
            let name     = dict["name"]      as? String,
            let catRaw   = dict["category"]  as? String,
            let category = StopCategory(rawValue: catRaw),
            let address  = dict["address"]   as? String,
            let lat      = dict["latitude"]  as? Double,
            let lng      = dict["longitude"] as? Double
        else { return nil }
        return TripStop(
            id: id, name: name, category: category, address: address,
            latitude: lat, longitude: lng,
            startTime:   dict["startTime"]   as? String,
            arrivalTime: dict["arrivalTime"] as? String,
            duration:    dict["duration"]    as? Int,
            notes:       dict["notes"]       as? String,
            imageURL:    dict["imageURL"]    as? String,
            rating:      dict["rating"]      as? Double
        )
    }
}

// MARK: - TripDay

struct TripDay: Identifiable, Codable {
    let id: String
    var dayNumber: Int
    var date: Date
    var stops: [TripStop]
    var notes: String?

    func toDict() -> [String: Any] {
        var dict: [String: Any] = [
            "id": id,
            "dayNumber": dayNumber,
            "date": date.timeIntervalSince1970,
            "stops": stops.map { $0.toDict() }
        ]
        if let notes { dict["notes"] = notes }
        return dict
    }

    static func fromDict(_ dict: [String: Any]) -> TripDay? {
        guard
            let id        = dict["id"]        as? String,
            let dayNumber = dict["dayNumber"]  as? Int,
            let ts        = dict["date"]       as? Double
        else { return nil }
        let stopDicts = dict["stops"] as? [[String: Any]] ?? []
        return TripDay(
            id: id,
            dayNumber: dayNumber,
            date: Date(timeIntervalSince1970: ts),
            stops: stopDicts.compactMap(TripStop.fromDict),
            notes: dict["notes"] as? String
        )
    }
}

// MARK: - Trip

struct Trip: Identifiable, Codable {
    let id: String
    var userId: String
    var tripTitle: String
    var destination: String
    var startDate: Date
    var durationDays: Int
    var days: [TripDay]
    var status: TripStatus
    var coverPhotoURL: String?
    var createdAt: Date
    var customTitle: String? = nil
    var customSubtitle: String? = nil
    var customFlag: String? = nil

    var displayTitle: String { customTitle ?? tripTitle }
    var displayFlag: String { customFlag ?? "" }

    var endDate: Date {
        Calendar.current.date(byAdding: .day, value: durationDays - 1, to: startDate) ?? startDate
    }

    func toDict() -> [String: Any] {
        var dict: [String: Any] = [
            "id": id,
            "userId": userId,
            "tripTitle": tripTitle,
            "destination": destination,
            "startDate": startDate.timeIntervalSince1970,
            "durationDays": durationDays,
            "days": days.map { $0.toDict() },
            "status": status.rawValue,
            "createdAt": createdAt.timeIntervalSince1970
        ]
        if let coverPhotoURL  { dict["coverPhotoURL"]  = coverPhotoURL  }
        if let customTitle    { dict["customTitle"]    = customTitle    }
        if let customSubtitle { dict["customSubtitle"] = customSubtitle }
        if let customFlag     { dict["customFlag"]     = customFlag     }
        return dict
    }

    static func fromDict(_ dict: [String: Any]) -> Trip? {
        guard
            let id          = dict["id"]           as? String,
            let userId      = dict["userId"]        as? String,
            let tripTitle   = dict["tripTitle"]     as? String,
            let destination = dict["destination"]   as? String,
            let startTs     = dict["startDate"]     as? Double,
            let duration    = dict["durationDays"]  as? Int,
            let statusRaw   = dict["status"]        as? String,
            let status      = TripStatus(rawValue: statusRaw),
            let createdTs   = dict["createdAt"]     as? Double
        else { return nil }
        let dayDicts = dict["days"] as? [[String: Any]] ?? []
        return Trip(
            id: id,
            userId: userId,
            tripTitle: tripTitle,
            destination: destination,
            startDate: Date(timeIntervalSince1970: startTs),
            durationDays: duration,
            days: dayDicts.compactMap(TripDay.fromDict),
            status: status,
            coverPhotoURL: dict["coverPhotoURL"] as? String,
            createdAt: Date(timeIntervalSince1970: createdTs),
            customTitle:    dict["customTitle"]    as? String,
            customSubtitle: dict["customSubtitle"] as? String,
            customFlag:     dict["customFlag"]     as? String
        )
    }
}
