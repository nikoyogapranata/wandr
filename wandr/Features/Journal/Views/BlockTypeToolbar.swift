import SwiftUI

struct BlockTypeToolbar: View {
    let onSelectType: (JournalBlockType) -> Void
    let onAddPhoto: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Divider()
                .background(Color.wandrDivider)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    Spacer().frame(width: 14)

                    ToolbarBlockButton(icon: "textformat.size.larger", label: "Title",   color: "0A0A1A") { onSelectType(.title) }
                    ToolbarBlockButton(icon: "textformat.size",        label: "Subtitle", color: "6B7280") { onSelectType(.subtitle) }
                    ToolbarBlockButton(icon: "text.alignleft",         label: "Text",     color: "4F6EF7") { onSelectType(.body) }
                    ToolbarBlockButton(icon: "list.bullet",            label: "Bullet",   color: "059669") { onSelectType(.bullet) }
                    ToolbarBlockButton(icon: "minus",                  label: "Divider",  color: "9CA3AF") { onSelectType(.divider) }
                    ToolbarBlockButton(icon: "photo",                  label: "Photo",    color: "7C3AED") { onAddPhoto() }

                    Spacer().frame(width: 14)
                }
                .padding(.vertical, 12)
            }
            .background(Color.white)
        }
        .background(Color.white)
        .shadow(color: .black.opacity(0.08), radius: 16, y: -4)
    }
}

struct ToolbarBlockButton: View {
    let icon: String
    let label: String
    let color: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(hex: color).opacity(0.10))
                        .frame(width: 44, height: 44)
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(Color(hex: color))
                }
                Text(label)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(Color.wandrTextSecondary)
            }
        }
        .buttonStyle(.plain)
    }
}
