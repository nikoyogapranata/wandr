import SwiftUI

struct UnsplashPickerView: View {
    let query: String
    let onSelect: (String) -> Void
    @Environment(\.dismiss) var dismiss

    @State private var searchText: String = ""
    @State private var photos: [UnsplashService.Photo] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let columns = [
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2)
    ]

    var body: some View {
        NavigationView {
            ZStack {
                Color.wandrBG.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Search bar
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 15))
                            .foregroundColor(Color.wandrTextTertiary)
                        TextField("Search photos...", text: $searchText)
                            .font(.system(size: 16))
                            .submitLabel(.search)
                            .onSubmit { performSearch() }
                        if !searchText.isEmpty {
                            Button(action: {
                                searchText = ""
                                Task { await loadPhotos(query: query) }
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(Color.wandrTextTertiary)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .frame(height: 44)
                    .background(Color.wandrInput)
                    .cornerRadius(12)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)

                    if isLoading {
                        Spacer()
                        ProgressView()
                            .tint(Color.wandrBlue)
                        Spacer()
                    } else if let error = errorMessage {
                        Spacer()
                        Text(error)
                            .font(.system(size: 14))
                            .foregroundColor(Color.wandrTextSecondary)
                            .multilineTextAlignment(.center)
                            .padding()
                        Spacer()
                    } else if photos.isEmpty {
                        Spacer()
                        VStack(spacing: 10) {
                            Image(systemName: "photo.stack")
                                .font(.system(size: 40))
                                .foregroundColor(Color.wandrTextTertiary)
                            Text("No photos found")
                                .font(.system(size: 15))
                                .foregroundColor(Color.wandrTextSecondary)
                        }
                        Spacer()
                    } else {
                        ScrollView(.vertical, showsIndicators: false) {
                            LazyVGrid(columns: columns, spacing: 2) {
                                ForEach(photos) { photo in
                                    PhotoCell(photo: photo) {
                                        onSelect(photo.urls.regular)
                                        dismiss()
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Choose Photo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(Color.wandrTextSecondary)
                }
            }
        }
        .task { await loadPhotos(query: query) }
    }

    private func performSearch() {
        let q = searchText.trimmingCharacters(in: .whitespaces)
        Task { await loadPhotos(query: q.isEmpty ? query : q) }
    }

    private func loadPhotos(query: String) async {
        guard !query.isEmpty else { return }
        isLoading = true
        errorMessage = nil
        do {
            photos = try await UnsplashService.shared.search(query: query, perPage: 21)
        } catch {
            errorMessage = "Could not load photos. Please try again."
        }
        isLoading = false
    }
}

private struct PhotoCell: View {
    let photo: UnsplashService.Photo
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            AsyncImage(url: URL(string: photo.urls.thumb)) { phase in
                if case .success(let img) = phase {
                    img.resizable()
                        .scaledToFill()
                } else {
                    Color.wandrInput
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 120)
            .clipped()
        }
        .buttonStyle(.plain)
    }
}
