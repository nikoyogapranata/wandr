import SwiftUI
import MapKit

struct StopDetailView: View {
    let stop: TripStop
    @ObservedObject var viewModel: ItineraryViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let imageURL = stop.imageURL, let url = URL(string: imageURL) {
                    AsyncImage(url: url) { image in
                        image.resizable().scaledToFill()
                    } placeholder: {
                        Color.wandrSurface
                    }
                    .frame(height: 220)
                    .clipped()
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text(stop.name).font(.title2.bold())
                    Label(stop.address, systemImage: "mappin.circle.fill").font(.subheadline).foregroundColor(.secondary)

                    if let rating = stop.rating {
                        Label(String(format: "%.1f", rating), systemImage: "star.fill")
                            .foregroundColor(.orange)
                            .font(.subheadline)
                    }
                }
                .padding(.horizontal)

                Map(coordinateRegion: .constant(MKCoordinateRegion(
                    center: stop.coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                )), annotationItems: [stop]) { s in
                    MapMarker(coordinate: s.coordinate, tint: .wandrPrimary)
                }
                .frame(height: 180)
                .cornerRadius(12)
                .padding(.horizontal)

                if let notes = stop.notes {
                    Text(notes).font(.body).padding(.horizontal)
                }
            }
            .padding(.bottom, 32)
        }
        .navigationTitle(stop.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
