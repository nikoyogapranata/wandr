import SwiftUI

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:  (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:  (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:  (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }

    // MARK: - Asset catalog colors
    static let wandrPrimary = Color("WandrPrimary")
    static let wandrAccent = Color("WandrAccent")
    static let wandrBackground = Color("WandrBackground")
    static let wandrSurface = Color("WandrSurface")

    // MARK: - Auth design tokens
    static let authBg       = Color(hex: "0A0A0F")
    static let authSurface  = Color(hex: "1A1A2E")
    static let authCard     = Color(hex: "1C1C1E")
    static let authBorder   = Color(hex: "2C2C2E")
    static let authAccent   = Color(hex: "1A73E8")
    static let authSubtext  = Color(hex: "8E8E93")

    // MARK: - Light theme semantic tokens
    static let wandrBG            = Color(hex: "F8F9FF")
    static let wandrCard          = Color.white
    static let wandrInput         = Color(hex: "F0F2FF")
    static let wandrDivider       = Color(hex: "E5E7EB")
    static let wandrBlue          = Color(hex: "4F6EF7")
    static let wandrPurple        = Color(hex: "7C3AED")
    static let wandrGreen         = Color(hex: "059669")
    static let wandrAmber         = Color(hex: "D97706")
    static let wandrRed           = Color(hex: "DC2626")
    static let wandrTextPrimary   = Color(hex: "0A0A1A")
    static let wandrTextSecondary = Color(hex: "6B7280")
    static let wandrTextTertiary  = Color(hex: "9CA3AF")
}
