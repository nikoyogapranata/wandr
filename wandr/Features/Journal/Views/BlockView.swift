import SwiftUI

struct BlockView: View {
    @Binding var block: JournalBlock
    let isEditing: Bool
    let isActive: Bool
    let onTap: () -> Void
    let onAddBelow: () -> Void
    let onDelete: () -> Void
    let onChange: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 8) {

                Group {
                    switch block.type {

                    case .title:
                        if isEditing && isActive {
                            TextField("Title...", text: $block.text)
                                .font(.system(size: 28, weight: .black, design: .default))
                                .foregroundColor(Color.wandrTextPrimary)
                                .onChange(of: block.text) { _ in onChange() }
                        } else {
                            Text(block.text.isEmpty ? "Title" : block.text)
                                .font(.system(size: 28, weight: .black))
                                .foregroundColor(
                                    block.text.isEmpty
                                        ? Color.wandrTextTertiary
                                        : Color.wandrTextPrimary
                                )
                                .onTapGesture { onTap() }
                        }

                    case .subtitle:
                        if isEditing && isActive {
                            TextField("Subtitle...", text: $block.text)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(Color.wandrTextSecondary)
                                .onChange(of: block.text) { _ in onChange() }
                        } else {
                            Text(block.text.isEmpty ? "Subtitle" : block.text)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(
                                    block.text.isEmpty
                                        ? Color.wandrTextTertiary
                                        : Color.wandrTextSecondary
                                )
                                .onTapGesture { onTap() }
                        }

                    case .body:
                        if isEditing && isActive {
                            TextEditor(text: $block.text)
                                .font(.system(size: 16, weight: .regular, design: .serif))
                                .foregroundColor(Color.wandrTextPrimary)
                                .lineSpacing(5)
                                .frame(minHeight: 80)
                                .onChange(of: block.text) { _ in onChange() }
                                .onAppear {
                                    UITextView.appearance().backgroundColor = .clear
                                }
                        } else {
                            Text(block.text.isEmpty ? "Write something..." : block.text)
                                .font(.system(size: 16, weight: .regular, design: .serif))
                                .foregroundColor(
                                    block.text.isEmpty
                                        ? Color.wandrTextTertiary
                                        : Color.wandrTextPrimary
                                )
                                .lineSpacing(5)
                                .onTapGesture { onTap() }
                        }

                    case .bullet:
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            Circle()
                                .fill(Color.wandrBlue)
                                .frame(width: 6, height: 6)
                                .padding(.top, 6)
                            if isEditing && isActive {
                                TextField("Bullet point...", text: $block.text)
                                    .font(.system(size: 16, design: .serif))
                                    .foregroundColor(Color.wandrTextPrimary)
                                    .onChange(of: block.text) { _ in onChange() }
                            } else {
                                Text(block.text.isEmpty ? "Bullet point" : block.text)
                                    .font(.system(size: 16, design: .serif))
                                    .foregroundColor(
                                        block.text.isEmpty
                                            ? Color.wandrTextTertiary
                                            : Color.wandrTextPrimary
                                    )
                                    .onTapGesture { onTap() }
                            }
                        }

                    case .divider:
                        HStack {
                            Rectangle()
                                .fill(Color.wandrDivider)
                                .frame(height: 1.5)
                        }
                        .padding(.vertical, 8)
                        .onTapGesture { onTap() }

                    case .photo:
                        if let photoData = block.photoData,
                           let imageData = Data(base64Encoded: photoData),
                           let uiImage = UIImage(data: imageData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity)
                                .frame(height: 220)
                                .clipped()
                                .cornerRadius(16)
                                .onTapGesture { onTap() }
                        } else {
                            ZStack {
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.wandrInput)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 160)
                                VStack(spacing: 8) {
                                    Image(systemName: "photo")
                                        .font(.system(size: 32))
                                        .foregroundColor(Color.wandrTextTertiary)
                                    Text("Photo")
                                        .font(.system(size: 13))
                                        .foregroundColor(Color.wandrTextTertiary)
                                }
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if isEditing {
                    VStack(spacing: 6) {
                        Button(action: onAddBelow) {
                            Image(systemName: "plus.circle")
                                .font(.system(size: 16))
                                .foregroundColor(Color.wandrBlue.opacity(0.6))
                        }
                        Button(action: onDelete) {
                            Image(systemName: "trash")
                                .font(.system(size: 14))
                                .foregroundColor(Color.wandrRed.opacity(0.6))
                        }
                    }
                    .padding(.top, 4)
                }
            }
            .padding(.vertical, blockPadding)
            .background(
                isEditing && isActive
                    ? Color.wandrBlue.opacity(0.03)
                    : Color.clear
            )
            .cornerRadius(8)
        }
    }

    private var blockPadding: CGFloat {
        switch block.type {
        case .title:    return 12
        case .subtitle: return 8
        case .body:     return 6
        case .bullet:   return 4
        case .divider:  return 4
        case .photo:    return 8
        }
    }
}
