import Foundation

enum JournalBlockType: String, Codable {
    case title
    case subtitle
    case body
    case bullet
    case divider
    case photo
}

struct JournalBlock: Identifiable, Codable {
    var id: String = UUID().uuidString
    var type: JournalBlockType
    var text: String = ""
    var photoData: String? = nil

    static func title(_ text: String) -> JournalBlock {
        JournalBlock(type: .title, text: text)
    }
    static func subtitle(_ text: String) -> JournalBlock {
        JournalBlock(type: .subtitle, text: text)
    }
    static func body(_ text: String) -> JournalBlock {
        JournalBlock(type: .body, text: text)
    }
    static func bullet(_ text: String) -> JournalBlock {
        JournalBlock(type: .bullet, text: text)
    }
    static func divider() -> JournalBlock {
        JournalBlock(type: .divider, text: "")
    }
    static func photo(_ base64: String) -> JournalBlock {
        JournalBlock(type: .photo, photoData: base64)
    }
}

extension JournalBlock {
    static func fromPlainText(_ text: String) -> [JournalBlock] {
        let paragraphs = text
            .components(separatedBy: "\n\n")
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

        return paragraphs.enumerated().map { idx, para in
            let trimmed = para.trimmingCharacters(in: .whitespacesAndNewlines)
            if idx == 0 {
                return JournalBlock.title(trimmed)
            }
            if trimmed.hasPrefix("- ") || trimmed.hasPrefix("• ") {
                let cleaned = trimmed
                    .replacingOccurrences(of: "- ", with: "")
                    .replacingOccurrences(of: "• ", with: "")
                return JournalBlock.bullet(cleaned)
            }
            return JournalBlock.body(trimmed)
        }
    }

    static func toPlainText(_ blocks: [JournalBlock]) -> String {
        blocks.compactMap { block -> String? in
            switch block.type {
            case .title:    return block.text.uppercased()
            case .subtitle: return block.text
            case .body:     return block.text
            case .bullet:   return "• \(block.text)"
            case .divider:  return "---"
            case .photo:    return "[Photo]"
            }
        }.joined(separator: "\n\n")
    }
}
