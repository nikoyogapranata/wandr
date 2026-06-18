import Foundation

enum AppConstants {
    enum Animation {
        static let defaultDuration: Double = 0.3
        static let springResponse: Double = 0.5
        static let springDamping: Double = 0.8
    }

    enum Layout {
        static let screenPadding: CGFloat = 16
        static let cardCornerRadius: CGFloat = 16
        static let buttonHeight: CGFloat = 52
    }

    enum Firestore {
        static let usersCollection = "users"
        static let tripsCollection = "trips"
        static let journalsCollection = "journals"
    }

    enum Cache {
        static let maxImageCacheMB = 100
        static let tripCacheTTLSeconds: TimeInterval = 300
    }
}
