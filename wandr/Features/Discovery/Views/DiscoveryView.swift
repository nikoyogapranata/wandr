import SwiftUI
import MapKit

struct DiscoveryView: View {
    @StateObject private var viewModel = DiscoveryViewModel()
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 35.6762, longitude: 139.6503),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    @State private var selectedPlace: FoursquareService.Place?

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                    TextField("Search places...", text: $viewModel.searchQuery)
                        .onSubmit {
                            Task { await viewModel.searchNearby(coordinate: region.center) }
                        }
                }
                .padding(10)
                .background(Color.wandrSurface)
                .cornerRadius(10)
                .padding(.horizontal)
                .padding(.vertical, 8)

                Map(coordinateRegion: $region, annotationItems: viewModel.places) { place in
                    MapAnnotation(coordinate: CLLocationCoordinate2D(
                        latitude: place.location.lat,
                        longitude: place.location.lng
                    )) {
                        Button {
                            selectedPlace = place
                        } label: {
                            Image(systemName: "mappin.circle.fill")
                                .font(.title2)
                                .foregroundColor(.wandrPrimary)
                        }
                    }
                }
                .ignoresSafeArea(edges: .bottom)
            }
            .navigationTitle("Discover")
            .sheet(item: $selectedPlace) { place in
                PlaceDetailView(place: place)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task { await viewModel.searchNearby(coordinate: region.center) }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
        }
    }
}
