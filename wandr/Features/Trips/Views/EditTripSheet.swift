import SwiftUI

struct EditTripSheet: View {
    let trip: Trip
    @ObservedObject var viewModel: TripViewModel
    @Environment(\.dismiss) var dismiss

    @State private var customTitle: String
    @State private var customSubtitle: String
    @State private var customFlag: String
    @State private var coverPhotoURL: String
    @State private var showUnsplashPicker = false
    @State private var isSaving = false

    init(trip: Trip, viewModel: TripViewModel) {
        self.trip = trip
        self.viewModel = viewModel
        _customTitle    = State(initialValue: trip.customTitle    ?? "")
        _customSubtitle = State(initialValue: trip.customSubtitle ?? "")
        _customFlag     = State(initialValue: trip.customFlag     ?? "")
        _coverPhotoURL  = State(initialValue: trip.coverPhotoURL  ?? "")
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.wandrBG.ignoresSafeArea()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {

                        // MARK: Cover Photo Preview
                        ZStack(alignment: .bottomTrailing) {
                            Group {
                                if let url = URL(string: coverPhotoURL), !coverPhotoURL.isEmpty {
                                    AsyncImage(url: url) { phase in
                                        if case .success(let img) = phase {
                                            img.resizable()
                                                .scaledToFill()
                                                .frame(maxWidth: .infinity)
                                                .frame(height: 180)
                                                .clipped()
                                        } else {
                                            coverPlaceholder
                                        }
                                    }
                                } else {
                                    coverPlaceholder
                                }
                            }
                            .cornerRadius(16)

                            Button(action: { showUnsplashPicker = true }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "photo.on.rectangle")
                                        .font(.system(size: 13, weight: .medium))
                                    Text("Change Photo")
                                        .font(.system(size: 13, weight: .semibold))
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Color.black.opacity(0.55))
                                .cornerRadius(20)
                            }
                            .padding(12)
                        }

                        // MARK: Fields
                        VStack(spacing: 16) {
                            fieldRow(label: "Custom Title", placeholder: trip.tripTitle, value: $customTitle)
                            fieldRow(label: "Subtitle", placeholder: "e.g. A week of temples and matcha", value: $customSubtitle)

                            VStack(alignment: .leading, spacing: 6) {
                                Text("Flag Emoji")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Color.wandrTextSecondary)
                                    .textCase(.uppercase)
                                    .tracking(0.5)
                                TextField("e.g. 🇯🇵", text: $customFlag)
                                    .font(.system(size: 28))
                                    .padding(.horizontal, 16)
                                    .frame(height: 54)
                                    .background(Color.wandrInput)
                                    .cornerRadius(12)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.wandrDivider, lineWidth: 1))
                            }
                        }

                        Spacer().frame(height: 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("Customize Trip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(Color.wandrTextSecondary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: save) {
                        if isSaving {
                            ProgressView()
                                .tint(Color.wandrBlue)
                        } else {
                            Text("Save")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(Color.wandrBlue)
                        }
                    }
                    .disabled(isSaving)
                }
            }
        }
        .sheet(isPresented: $showUnsplashPicker) {
            UnsplashPickerView(query: trip.destination) { url in
                coverPhotoURL = url
            }
        }
    }

    private func save() {
        isSaving = true
        viewModel.updateTripCustomization(
            trip: trip,
            customTitle:    customTitle.trimmingCharacters(in: .whitespaces).isEmpty    ? nil : customTitle.trimmingCharacters(in: .whitespaces),
            customSubtitle: customSubtitle.trimmingCharacters(in: .whitespaces).isEmpty ? nil : customSubtitle.trimmingCharacters(in: .whitespaces),
            customFlag:     customFlag.trimmingCharacters(in: .whitespaces).isEmpty     ? nil : customFlag.trimmingCharacters(in: .whitespaces),
            coverPhotoURL:  coverPhotoURL.trimmingCharacters(in: .whitespaces).isEmpty  ? nil : coverPhotoURL.trimmingCharacters(in: .whitespaces)
        )
        viewModel.tripToEdit = nil
        viewModel.showEditTrip = false
        dismiss()
    }

    @ViewBuilder
    private var coverPlaceholder: some View {
        LinearGradient(
            colors: [Color.wandrBlue, Color.wandrPurple],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .frame(maxWidth: .infinity)
        .frame(height: 180)
        .overlay(
            VStack(spacing: 8) {
                Image(systemName: "photo")
                    .font(.system(size: 28))
                    .foregroundColor(.white.opacity(0.6))
                Text("Tap to add a cover photo")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.6))
            }
        )
    }

    private func fieldRow(label: String, placeholder: String, value: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Color.wandrTextSecondary)
                .textCase(.uppercase)
                .tracking(0.5)
            TextField(placeholder, text: value)
                .font(.system(size: 16))
                .padding(.horizontal, 16)
                .frame(height: 50)
                .background(Color.wandrInput)
                .cornerRadius(12)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.wandrDivider, lineWidth: 1))
        }
    }
}
