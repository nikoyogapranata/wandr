import Foundation

extension String {
    var isBlank: Bool { trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    func truncated(to limit: Int, trailing: String = "...") -> String {
        count > limit ? String(prefix(limit)) + trailing : self
    }
}
