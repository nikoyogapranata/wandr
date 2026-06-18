import SwiftUI
import MapKit

struct DiscoverView: View {
    @StateObject private var viewModel = DiscoverViewModel()
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 0, longitude: 0),
        span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02))
    @State private var selectedPlace: NearbyPlace? = nil
    @State private var showPlaceDetail = false

    var body: some View {
        ZStack(alignment: .bottom) {

            // MAP (top 50%)
            VStack(spacing: 0) {
                Map(
                    coordinateRegion: $region,
                    showsUserLocation: true,
                    annotationItems: viewModel.filteredPlaces
                ) { place in
                    MapAnnotation(coordinate: place.coordinate) {
                        DiscoverMapPin(
                            place: place,
                            isSelected: selectedPlace?.id == place.id)
                        .onTapGesture {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedPlace = place
                                showPlaceDetail = true
                            }
                        }
                    }
                }
                .ignoresSafeArea(edges: .top)
                .frame(height: UIScreen.main.bounds.height * 0.50)

                Color.clear.frame(maxHeight: .infinity)
            }

            // Location permission overlay
            if viewModel.locationStatus == .denied || viewModel.locationStatus == .restricted {
                VStack(spacing: 16) {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "location.slash.fill")
                            .font(.system(size: 40))
                            .foregroundColor(Color.wandrTextTertiary)
                        Text("Location Access Needed")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color.wandrTextPrimary)
                        Text("Enable location in Settings\nto discover nearby places")
                            .font(.system(size: 14))
                            .foregroundColor(Color.wandrTextSecondary)
                            .multilineTextAlignment(.center)
                        Button("Open Settings") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .frame(height: 46)
                        .background(LinearGradient(
                            colors: [Color.wandrBlue, Color.wandrPurple],
                            startPoint: .leading,
                            endPoint: .trailing))
                        .cornerRadius(23)
                    }
                    .padding(32)
                    .background(Color.white)
                    .cornerRadius(24)
                    .padding(.horizontal, 32)
                    Spacer()
                }
                .frame(height: UIScreen.main.bounds.height * 0.50)
            }

            // BOTTOM SHEET
            VStack(spacing: 0) {
                // Handle
                RoundedRectangle(cornerRadius: 2.5)
                    .fill(Color.wandrDivider)
                    .frame(width: 36, height: 5)
                    .padding(.top, 10)
                    .padding(.bottom, 6)

                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Nearby")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Color.wandrTextPrimary)
                        if viewModel.isLoading {
                            Text("Finding places...")
                                .font(.system(size: 13))
                                .foregroundColor(Color.wandrTextSecondary)
                        } else {
                            Text("\(viewModel.filteredPlaces.count) places found")
                                .font(.system(size: 13))
                                .foregroundColor(Color.wandrTextSecondary)
                        }
                    }
                    Spacer()
                    Button(action: { viewModel.refresh() }) {
                        ZStack {
                            Circle()
                                .fill(Color.wandrInput)
                                .frame(width: 36, height: 36)
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color.wandrBlue)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 12)

                // Category filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Spacer().frame(width: 12)
                        ForEach(PlaceCategory.allCases, id: \.self) { cat in
                            let isSelected = viewModel.selectedCategory == cat
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    viewModel.selectCategory(cat)
                                }
                            }) {
                                HStack(spacing: 5) {
                                    Image(systemName: cat.icon)
                                        .font(.system(size: 12, weight: .medium))
                                    Text(cat.rawValue)
                                        .font(.system(size: 13, weight: isSelected ? .semibold : .medium))
                                }
                                .foregroundColor(isSelected ? .white : Color.wandrTextSecondary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(
                                    isSelected
                                    ? AnyView(LinearGradient(
                                        colors: [Color.wandrBlue, Color.wandrPurple],
                                        startPoint: .leading,
                                        endPoint: .trailing))
                                    : AnyView(Color.white))
                                .cornerRadius(20)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(isSelected ? Color.clear : Color.wandrDivider, lineWidth: 1.5))
                                .shadow(
                                    color: isSelected ? Color.wandrBlue.opacity(0.25) : .black.opacity(0.03),
                                    radius: isSelected ? 6 : 2,
                                    y: 1)
                            }
                            .buttonStyle(.plain)
                        }
                        Spacer().frame(width: 12)
                    }
                }
                .padding(.bottom, 12)

                Divider().background(Color.wandrDivider)

                // Places list / state views
                if viewModel.isLoading {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 12) {
                            ForEach(0..<6, id: \.self) { _ in
                                PlaceCardSkeleton()
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                    }
                } else if viewModel.locationStatus == .notDetermined {
                    VStack(spacing: 16) {
                        Spacer().frame(height: 20)
                        Image(systemName: "location.circle.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(LinearGradient(
                                colors: [Color.wandrBlue, Color.wandrPurple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing))
                        Text("Discover what's nearby")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color.wandrTextPrimary)
                        Text("Allow location access to\nfind amazing places around you")
                            .font(.system(size: 14))
                            .foregroundColor(Color.wandrTextSecondary)
                            .multilineTextAlignment(.center)
                        Button(action: { viewModel.requestLocation() }) {
                            HStack(spacing: 8) {
                                Image(systemName: "location.fill")
                                    .font(.system(size: 14, weight: .semibold))
                                Text("Enable Location")
                                    .font(.system(size: 15, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 28)
                            .frame(height: 50)
                            .background(LinearGradient(
                                colors: [Color.wandrBlue, Color.wandrPurple],
                                startPoint: .leading,
                                endPoint: .trailing))
                            .cornerRadius(25)
                            .shadow(color: Color.wandrBlue.opacity(0.3), radius: 12, y: 4)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                } else if let error = viewModel.errorMessage {
                    VStack(spacing: 12) {
                        Spacer().frame(height: 20)
                        Image(systemName: "wifi.exclamationmark")
                            .font(.system(size: 36))
                            .foregroundColor(Color.wandrTextTertiary)
                        Text("Couldn't load places")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color.wandrTextPrimary)
                        Text(error)
                            .font(.system(size: 13))
                            .foregroundColor(Color.wandrTextSecondary)
                            .multilineTextAlignment(.center)
                        Button(action: { viewModel.refresh() }) {
                            Text("Try Again")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color.wandrBlue)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 10)
                                .background(Color.wandrBlue.opacity(0.10))
                                .cornerRadius(20)
                        }
                    }
                    .padding(.horizontal, 20)
                } else if viewModel.filteredPlaces.isEmpty && viewModel.hasLoaded {
                    VStack(spacing: 12) {
                        Spacer().frame(height: 20)
                        Image(systemName: "safari")
                            .font(.system(size: 36))
                            .foregroundColor(Color.wandrTextTertiary)
                        Text("No places found")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color.wandrTextPrimary)
                        Text("Try a different category\nor expand your search area")
                            .font(.system(size: 13))
                            .foregroundColor(Color.wandrTextSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 20)
                } else {
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 12) {
                            ForEach(viewModel.filteredPlaces) { place in
                                PlaceCard(place: place) {
                                    selectedPlace = place
                                    showPlaceDetail = true
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        .padding(.bottom, 110)
                    }
                }
            }
            .background(Color.white)
            .cornerRadius(24, corners: [.topLeft, .topRight])
            .shadow(color: .black.opacity(0.10), radius: 20, y: -4)
            .frame(height: UIScreen.main.bounds.height * 0.54)
        }
        .ignoresSafeArea()
        .background(Color.wandrBG)
        .sheet(isPresented: $showPlaceDetail) {
            if let place = selectedPlace {
                PlaceDetailSheet(place: place, activeTrips: viewModel.activeTrips)
            }
        }
        .onAppear {
            viewModel.requestLocation()
        }
        .onChange(of: viewModel.userLocation) { newLoc in
            if let loc = newLoc {
                withAnimation {
                    region = MKCoordinateRegion(
                        center: loc,
                        span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02))
                }
            }
        }
    }
}

// MARK: - DiscoverMapPin

struct DiscoverMapPin: View {
    let place: NearbyPlace
    let isSelected: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(hex: place.category.color).opacity(0.2))
                .frame(width: isSelected ? 48 : 32, height: isSelected ? 48 : 32)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
            Circle()
                .fill(Color(hex: place.category.color))
                .frame(width: isSelected ? 36 : 24, height: isSelected ? 36 : 24)
                .shadow(color: Color(hex: place.category.color).opacity(0.4), radius: 4, y: 2)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
            Image(systemName: place.category.icon)
                .font(.system(size: isSelected ? 14 : 10, weight: .semibold))
                .foregroundColor(.white)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        }
    }
}

// MARK: - PlaceCard

struct PlaceCard: View {
    let place: NearbyPlace
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(LinearGradient(
                            colors: gradientForPlaceCategory(place.category),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing))
                        .frame(width: 80, height: 80)

                    if let photoURL = place.photoURL, let url = URL(string: photoURL) {
                        AsyncImage(url: url) { phase in
                            if case .success(let img) = phase {
                                img.resizable()
                                    .scaledToFill()
                                    .frame(width: 80, height: 80)
                                    .clipped()
                                    .cornerRadius(14)
                            }
                        }
                    } else {
                        Image(systemName: place.category.icon)
                            .font(.system(size: 28, weight: .medium))
                            .foregroundColor(.white.opacity(0.9))
                    }
                }
                .frame(width: 80, height: 80)

                VStack(alignment: .leading, spacing: 6) {
                    Text(place.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Color.wandrTextPrimary)
                        .lineLimit(1)

                    if let oneLiner = place.aiOneLiner {
                        Text(oneLiner)
                            .font(.system(size: 12))
                            .foregroundColor(Color.wandrTextSecondary)
                            .lineLimit(2)
                    }

                    HStack(spacing: 8) {
                        HStack(spacing: 3) {
                            Image(systemName: "location.fill")
                                .font(.system(size: 9))
                            Text(place.distanceString)
                                .font(.system(size: 11, weight: .medium))
                        }
                        .foregroundColor(Color.wandrBlue)

                        if let rating = place.rating {
                            HStack(spacing: 3) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 9))
                                Text(String(format: "%.1f", rating / 2))
                                    .font(.system(size: 11, weight: .medium))
                            }
                            .foregroundColor(Color.wandrAmber)
                        }

                        Spacer()

                        Text(place.category.rawValue)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(Color(hex: place.category.color))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color(hex: place.category.color).opacity(0.12))
                            .cornerRadius(8)
                    }
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(Color.wandrTextTertiary)
            }
            .padding(14)
            .background(Color.white)
            .cornerRadius(18)
            .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.wandrDivider, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - PlaceCardSkeleton

struct PlaceCardSkeleton: View {
    @State private var isAnimating = false

    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.wandrDivider)
                .frame(width: 80, height: 80)
            VStack(alignment: .leading, spacing: 8) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.wandrDivider)
                    .frame(width: 140, height: 14)
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.wandrDivider)
                    .frame(width: 200, height: 12)
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.wandrDivider)
                    .frame(width: 80, height: 10)
            }
            Spacer()
        }
        .padding(14)
        .background(Color.white)
        .cornerRadius(18)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.wandrDivider, lineWidth: 1))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .fill(LinearGradient(
                    colors: [
                        Color.white.opacity(0),
                        Color.white.opacity(0.5),
                        Color.white.opacity(0)
                    ],
                    startPoint: isAnimating ? .leading : .init(x: -1, y: 0),
                    endPoint: isAnimating ? .trailing : .leading))
                .animation(.linear(duration: 1.2).repeatForever(autoreverses: false), value: isAnimating))
        .onAppear { isAnimating = true }
    }
}
