import SwiftUI

struct PlaceDetailView: View {
    let place: FoursquareService.Place
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let photo = place.photos?.first {
                        AsyncImage(url: URL(string: photo.url(size: "600x400"))) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            Color.wandrSurface
                        }
                        .frame(height: 220)
                        .clipped()
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text(place.name).font(.title2.bold())

                        if let category = place.categories.first {
                            Text(category.name).font(.subheadline).foregroundColor(.wandrPrimary)
                        }

                        if let address = place.location.address {
                            Label(address, systemImage: "mappin.circle.fill")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        if let rating = place.rating {
                            Label(String(format: "%.1f / 10", rating), systemImage: "star.fill")
                                .foregroundColor(.orange)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .navigationTitle(place.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
