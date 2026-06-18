import SwiftUI

struct JournalEntryView: View {
    let trip: Trip
    @ObservedObject var viewModel: JournalViewModel
    @Environment(\.dismiss) var dismiss

    @State private var blocks: [JournalBlock] = []
    @State private var isEditing: Bool = false
    @State private var showShareSheet: Bool = false
    @State private var hasUnsavedChanges: Bool = false
    @State private var showDiscardAlert: Bool = false
    @State private var showBlockPicker: Bool = false
    @State private var showImagePicker: Bool = false
    @State private var insertAfterBlockId: String? = nil
    @State private var activeBlockId: String? = nil

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.wandrBG.ignoresSafeArea()

            VStack(spacing: 0) {
                // MARK: Nav Bar
                HStack(spacing: 12) {
                    Button(action: {
                        if hasUnsavedChanges {
                            showDiscardAlert = true
                        } else {
                            dismiss()
                        }
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.wandrInput)
                                .frame(width: 36, height: 36)
                            Image(systemName: "xmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(Color.wandrTextSecondary)
                        }
                    }

                    Spacer()

                    VStack(spacing: 2) {
                        Text(trip.destination)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(Color.wandrTextPrimary)
                        Text("\(viewModel.wordCount(for: trip.id)) words")
                            .font(.system(size: 11))
                            .foregroundColor(Color.wandrTextSecondary)
                    }

                    Spacer()

                    HStack(spacing: 8) {
                        Button(action: { showShareSheet = true }) {
                            ZStack {
                                Circle()
                                    .fill(Color.wandrInput)
                                    .frame(width: 36, height: 36)
                                Image(systemName: "square.and.arrow.up")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(Color.wandrBlue)
                            }
                        }

                        Button(action: {
                            if isEditing {
                                viewModel.saveBlocks(tripId: trip.id, blocks: blocks)
                                hasUnsavedChanges = false
                                isEditing = false
                                activeBlockId = nil
                            } else {
                                isEditing = true
                            }
                        }) {
                            HStack(spacing: 5) {
                                Image(systemName: isEditing ? "checkmark" : "pencil")
                                    .font(.system(size: 12, weight: .semibold))
                                Text(isEditing ? "Save" : "Edit")
                                    .font(.system(size: 13, weight: .semibold))
                            }
                            .foregroundColor(isEditing ? .white : Color.wandrBlue)
                            .padding(.horizontal, 14)
                            .frame(height: 36)
                            .background(
                                isEditing
                                    ? AnyView(
                                        LinearGradient(
                                            colors: [Color.wandrBlue, Color.wandrPurple],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    : AnyView(Color.wandrBlue.opacity(0.10))
                            )
                            .cornerRadius(18)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 12)

                Divider()
                    .background(Color.wandrDivider)

                // MARK: Cover Photo
                if let photoURL = trip.coverPhotoURL,
                   let url = URL(string: photoURL) {
                    AsyncImage(url: url) { phase in
                        if case .success(let img) = phase {
                            img.resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity)
                                .frame(height: 180)
                                .clipped()
                                .overlay(
                                    LinearGradient(
                                        colors: [.clear, Color.wandrBG.opacity(0.9)],
                                        startPoint: .center,
                                        endPoint: .bottom
                                    )
                                )
                        }
                    }
                    .frame(height: 180)
                }

                // MARK: Blocks ScrollView
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(blocks.indices, id: \.self) { idx in
                            BlockView(
                                block: $blocks[idx],
                                isEditing: isEditing,
                                isActive: activeBlockId == blocks[idx].id,
                                onTap: {
                                    if isEditing {
                                        activeBlockId = blocks[idx].id
                                    }
                                },
                                onAddBelow: {
                                    insertAfterBlockId = blocks[idx].id
                                    showBlockPicker = true
                                },
                                onDelete: {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        blocks.remove(at: idx)
                                        hasUnsavedChanges = true
                                    }
                                },
                                onChange: {
                                    hasUnsavedChanges = true
                                }
                            )
                        }

                        if isEditing {
                            Button(action: {
                                insertAfterBlockId = nil
                                showBlockPicker = true
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "plus.circle")
                                        .font(.system(size: 16))
                                    Text("Add block")
                                        .font(.system(size: 14, weight: .medium))
                                }
                                .foregroundColor(Color.wandrTextTertiary)
                                .padding(.vertical, 20)
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.plain)
                        }

                        Spacer().frame(height: 120)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

            // MARK: Block Type Toolbar
            if isEditing {
                BlockTypeToolbar(
                    onSelectType: { type in
                        addBlock(type: type, afterId: insertAfterBlockId)
                        insertAfterBlockId = nil
                        showBlockPicker = false
                    },
                    onAddPhoto: {
                        showImagePicker = true
                        showBlockPicker = false
                    }
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [
                trip.destination + "\n\n" + JournalBlock.toPlainText(blocks)
            ])
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePickerView { image in
                if let data = image.jpegData(compressionQuality: 0.7) {
                    let base64 = data.base64EncodedString()
                    addBlock(type: .photo, afterId: insertAfterBlockId, photoData: base64)
                    insertAfterBlockId = nil
                }
            }
        }
        .alert("Discard Changes?", isPresented: $showDiscardAlert) {
            Button("Discard", role: .destructive) { dismiss() }
            Button("Keep Editing", role: .cancel) {}
        } message: {
            Text("You have unsaved edits.")
        }
        .onAppear {
            loadBlocks()
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isEditing)
    }

    // MARK: - Helpers

    private func loadBlocks() {
        if let existing = viewModel.journalBlocks[trip.id], !existing.isEmpty {
            blocks = existing
        } else if let plainText = viewModel.journals[trip.id], !plainText.isEmpty {
            blocks = JournalBlock.fromPlainText(plainText)
        }
    }

    private func addBlock(type: JournalBlockType, afterId: String?, photoData: String? = nil) {
        let newBlock = JournalBlock(type: type, photoData: photoData)
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            if let afterId = afterId,
               let idx = blocks.firstIndex(where: { $0.id == afterId }) {
                blocks.insert(newBlock, at: idx + 1)
            } else {
                blocks.append(newBlock)
            }
            activeBlockId = newBlock.id
            hasUnsavedChanges = true
        }
    }
}
