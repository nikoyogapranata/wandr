import SwiftUI
import MapKit

struct PlaceDetailSheet: View {
    let place: NearbyPlace
    let activeTrips: [Trip]
    @Environment(\.dismiss) var dismiss
    @State private var showAddToTrip = false
    @State private var addedToTrip = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {

                    // Hero
                    ZStack(alignment: .bottomLeading) {
                        Rectangle()
                            .fill(LinearGradient(
                                colors: gradientForPlaceCategory(place.category),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing))
                            .frame(maxWidth: .infinity)
                            .frame(height: 240)

                        if let photoURL = place.photoURL, let url = URL(string: photoURL) {
                            AsyncImage(url: url) { phase in
                                if case .success(let img) = phase {
                                    img.resizable()
                                        .scaledToFill()
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 240)
                                        .clipped()
                                }
                            }
                        } else {
                            ZStack {
                                Image(systemName: place.category.icon)
                                    .font(.system(size: 64))
                                    .foregroundColor(.white.opacity(0.3))
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 240)
                        }

                        LinearGradient(
                            colors: [.clear, .black.opacity(0.55)],
                            startPoint: .center,
                            endPoint: .bottom)
                        .frame(height: 240)

                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 5) {
                                Image(systemName: place.category.icon)
                                    .font(.system(size: 11, weight: .bold))
                                Text(place.category.rawValue.uppercased())
                                    .font(.system(size: 11, weight: .bold))
                                    .tracking(1)
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color(hex: place.category.color).opacity(0.8))
                            .cornerRadius(10)

                            Text(place.name)
                                .font(.system(size: 28, weight: .black))
                                .foregroundColor(.white)
                        }
                        .padding(20)
                    }

                    // Content
                    VStack(alignment: .leading, spacing: 20) {

                        // Info chips row
                        HStack(spacing: 10) {
                            InfoChip(icon: "location.fill", text: place.distanceString)
                            if let rating = place.rating {
                                InfoChip(icon: "star.fill", text: String(format: "%.1f", rating / 2))
                            }
                            Spacer()
                        }

                        // Address
                        if !place.address.isEmpty {
                            HStack(spacing: 8) {
                                Image(systemName: "mappin.circle.fill")
                                    .foregroundColor(Color.wandrBlue)
                                    .font(.system(size: 16))
                                Text(place.address)
                                    .font(.system(size: 14))
                                    .foregroundColor(Color.wandrTextSecondary)
                            }
                        }

                        // AI one-liner highlight
                        if let oneLiner = place.aiOneLiner {
                            VStack(alignment: .leading, spacing: 8) {
                                Label("Why you'll love it", systemImage: "sparkles")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(Color.wandrBlue)
                                Text(oneLiner)
                                    .font(.system(size: 15))
                                    .foregroundColor(Color.wandrTextPrimary)
                                    .lineSpacing(3)
                            }
                            .padding(16)
                            .background(Color.wandrBlue.opacity(0.06))
                            .cornerRadius(16)
                        }

                        // Mini map
                        Map(
                            coordinateRegion: .constant(MKCoordinateRegion(
                                center: place.coordinate,
                                span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005))),
                            annotationItems: [place]
                        ) { p in
                            MapMarker(coordinate: p.coordinate, tint: Color(hex: place.category.color))
                        }
                        .frame(height: 160)
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.wandrDivider, lineWidth: 1))
                        .disabled(true)

                        // Action buttons
                        VStack(spacing: 12) {
                            if !activeTrips.isEmpty {
                                Button(action: { showAddToTrip = true }) {
                                    HStack(spacing: 8) {
                                        Image(systemName: addedToTrip ? "checkmark.circle.fill" : "plus.circle.fill")
                                            .font(.system(size: 16, weight: .semibold))
                                        Text(addedToTrip ? "Added to Trip!" : "Add to Trip")
                                            .font(.system(size: 16, weight: .semibold))
                                    }
                                    .foregroundColor(addedToTrip ? Color.wandrGreen : .white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 52)
                                    .background(
                                        addedToTrip
                                        ? AnyView(Color.wandrGreen.opacity(0.12))
                                        : AnyView(LinearGradient(
                                            colors: [Color.wandrBlue, Color.wandrPurple],
                                            startPoint: .leading,
                                            endPoint: .trailing)))
                                    .cornerRadius(14)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(addedToTrip ? Color.wandrGreen : Color.clear, lineWidth: 1.5))
                                    .shadow(
                                        color: addedToTrip ? .clear : Color.wandrBlue.opacity(0.3),
                                        radius: 12, y: 4)
                                }
                            }

                            Button(action: { openInMaps() }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "location.fill")
                                        .font(.system(size: 15, weight: .semibold))
                                    Text("Get Directions")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                                .foregroundColor(Color.wandrBlue)
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(Color.wandrBlue.opacity(0.08))
                                .cornerRadius(14)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.wandrBlue.opacity(0.2), lineWidth: 1.5))
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .ignoresSafeArea(edges: .top)

            // Close button
            Button(action: { dismiss() }) {
                ZStack {
                    Circle()
                        .fill(Color.black.opacity(0.4))
                        .frame(width: 34, height: 34)
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .padding(.top, 48)
            .padding(.trailing, 16)
        }
        .background(Color.wandrBG)
        .sheet(isPresented: $showAddToTrip) {
            AddToTripSheet(
                place: place,
                trips: activeTrips,
                onAdd: { _ in
                    withAnimation {
                        addedToTrip = true
                        showAddToTrip = false
                    }
                })
        }
    }

    func openInMaps() {
        let placemark = MKPlacemark(coordinate: place.coordinate)
        let item = MKMapItem(placemark: placemark)
        item.name = place.name
        item.openInMaps(launchOptions: [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving
        ])
    }
}

