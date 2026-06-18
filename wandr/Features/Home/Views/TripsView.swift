import SwiftUI

struct TripsView: View {
    @StateObject private var viewModel = TripViewModel()
    @State private var showPlanner = false
    @State private var selectedTrip: Trip?

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.wandrBG.ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {

                    // ── HEADER ──
                    HStack(alignment: .center) {
                        Text("My Trips")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundColor(Color.wandrTextPrimary)
                        Spacer()
                        Button(action: { showPlanner = true }) {
                            ZStack {
                                Circle()
                                    .fill(LinearGradient(
                                        colors: [Color.wandrBlue, Color.wandrPurple],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing))
                                    .frame(width: 40, height: 40)
                                Image(systemName: "plus")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 56)
                    .padding(.bottom, 28)

                    if viewModel.isLoading {
                        VStack(spacing: 16) {
                            ForEach(0..<3, id: \.self) { _ in TripCardSkeleton() }
                        }
                        .padding(.horizontal, 20)

                    } else if viewModel.trips.isEmpty {
                        VStack(spacing: 20) {
                            Spacer().frame(height: 40)
                            Image(systemName: "map")
                                .font(.system(size: 56))
                                .foregroundColor(Color.wandrTextTertiary)
                            Text("No trips yet")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(Color.wandrTextPrimary)
                            Text("Plan your first adventure\nwith AI")
                                .font(.system(size: 15))
                                .foregroundColor(Color.wandrTextSecondary)
                                .multilineTextAlignment(.center)
                            Button(action: { showPlanner = true }) {
                                Text("Plan a Trip")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(width: 160, height: 48)
                                    .background(LinearGradient(
                                        colors: [Color.wandrBlue, Color.wandrPurple],
                                        startPoint: .leading,
                                        endPoint: .trailing))
                                    .cornerRadius(24)
                            }
                            .buttonStyle(.plain)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 24)

                    } else {
                        // Upcoming
                        if !viewModel.upcomingTrips.isEmpty {
                            sectionHeader("Upcoming")
                            VStack(spacing: 14) {
                                ForEach(viewModel.upcomingTrips) { trip in
                                    TripCard(trip: trip, viewModel: viewModel) {
                                        selectedTrip = trip
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 28)
                        }

                        // Past
                        if !viewModel.pastTrips.isEmpty {
                            sectionHeader("Past Trips")
                            VStack(spacing: 14) {
                                ForEach(viewModel.pastTrips) { trip in
                                    TripCard(trip: trip, viewModel: viewModel) {
                                        selectedTrip = trip
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 28)
                        }
                    }

                    Spacer().frame(height: 100)
                }
            }
        }
        .task { await viewModel.loadTrips() }
        .fullScreenCover(isPresented: $showPlanner) {
            TripPlannerView(viewModel: viewModel)
        }
        .sheet(item: $selectedTrip) { trip in
            TripDetailSheet(trip: trip, tripViewModel: viewModel)
        }
        .alert("Delete Trip?", isPresented: $viewModel.showDeleteConfirm) {
            Button("Delete", role: .destructive) {
                if let trip = viewModel.tripToDelete {
                    viewModel.deleteTrip(trip)
                }
                viewModel.tripToDelete = nil
            }
            Button("Cancel", role: .cancel) {
                viewModel.tripToDelete = nil
            }
        } message: {
            Text("This cannot be undone.")
        }
        .sheet(isPresented: $viewModel.showEditTrip) {
            if let trip = viewModel.tripToEdit {
                EditTripSheet(trip: trip, viewModel: viewModel)
            }
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 17, weight: .semibold))
            .foregroundColor(Color.wandrTextPrimary)
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
    }
}

// MARK: - TripCard

private struct TripCard: View {
    let trip: Trip
    @ObservedObject var viewModel: TripViewModel
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // ── PHOTO CARD ──
            ZStack(alignment: .bottomLeading) {
                // Background gradient (always rendered)
                LinearGradient(
                    colors: [Color.wandrBlue, Color.wandrPurple],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing)
                .frame(maxWidth: .infinity)
                .frame(height: 180)

                // Async photo if available
                if let photoURL = trip.coverPhotoURL, let url = URL(string: photoURL) {
                    AsyncImage(url: url) { phase in
                        if case .success(let image) = phase {
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity)
                                .frame(height: 180)
                                .clipped()
                        }
                    }
                }

                // Gradient scrim for text readability
                LinearGradient(
                    colors: [.clear, .black.opacity(0.55)],
                    startPoint: .center,
                    endPoint: .bottom)
                .frame(maxWidth: .infinity)
                .frame(height: 180)

                // Text overlay
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 5) {
                        if !trip.displayFlag.isEmpty {
                            Text(trip.displayFlag)
                                .font(.system(size: 18))
                        }
                        Text(trip.displayTitle)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                    }
                    if let subtitle = trip.customSubtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.85))
                            .lineLimit(1)
                    }
                    HStack(spacing: 8) {
                        Text(trip.destination)
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.85))
                        Text("·")
                            .foregroundColor(.white.opacity(0.6))
                        Text(trip.startDate.formatted("MMM d, yyyy"))
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.75))
                        Text("·")
                            .foregroundColor(.white.opacity(0.6))
                        Text("\(trip.durationDays)d")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.75))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 14)
            }
            .frame(height: 180)

            // ── ACTION ROW ──
            HStack(spacing: 0) {
                // Status button
                if trip.status == .planned {
                    ActionButton(
                        icon: "airplane.departure",
                        label: "Set Active",
                        color: Color.wandrBlue
                    ) { viewModel.markTripActive(trip) }
                    actionDivider
                }
                if trip.status == .active {
                    ActionButton(
                        icon: "checkmark.circle",
                        label: "Complete",
                        color: Color.wandrGreen
                    ) { viewModel.markTripComplete(trip) }
                    actionDivider
                }
                if trip.status == .completed {
                    ActionButton(
                        icon: "checkmark.circle.fill",
                        label: "Completed",
                        color: Color(hex: "6B7280")
                    ) {}
                    actionDivider
                }

                ActionButton(
                    icon: "square.and.pencil",
                    label: "View",
                    color: Color.wandrBlue
                ) { onTap() }

                actionDivider

                ActionButton(
                    icon: "slider.horizontal.3",
                    label: "Edit",
                    color: Color.wandrPurple
                ) {
                    viewModel.tripToEdit = trip
                    viewModel.showEditTrip = true
                }

                actionDivider

                ActionButton(
                    icon: "trash",
                    label: "Delete",
                    color: Color.wandrRed
                ) {
                    viewModel.tripToDelete = trip
                    viewModel.showDeleteConfirm = true
                }
            }
            .frame(height: 48)
            .background(Color.white)
        }
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.08), radius: 12, y: 4)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.wandrDivider, lineWidth: 1))
    }

    private var actionDivider: some View {
        Rectangle()
            .fill(Color.wandrDivider)
            .frame(width: 1, height: 20)
    }
}

// MARK: - ActionButton

private struct ActionButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .medium))
                Text(label)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundColor(color)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - TripCardSkeleton

private struct TripCardSkeleton: View {
    var body: some View {
        VStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 0)
                .fill(Color.wandrDivider)
                .frame(height: 180)
            HStack(spacing: 16) {
                RoundedRectangle(cornerRadius: 4).fill(Color.wandrDivider).frame(width: 80, height: 12)
                Spacer()
                RoundedRectangle(cornerRadius: 4).fill(Color.wandrDivider).frame(width: 60, height: 12)
                Spacer()
                RoundedRectangle(cornerRadius: 4).fill(Color.wandrDivider).frame(width: 50, height: 12)
            }
            .padding(.horizontal, 16)
            .frame(height: 48)
            .background(Color.white)
        }
        .cornerRadius(20)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.wandrDivider, lineWidth: 1))
        .shimmering()
    }
}

// MARK: - TripDetailSheet

private struct TripDetailSheet: View {
    let trip: Trip
    let tripViewModel: TripViewModel

    var body: some View {
        NewItineraryView(trip: trip, tripViewModel: tripViewModel)
    }
}
