import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel
    @ObservedObject var viewModel: HomeViewModel

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let trip = viewModel.activeTrip {
                        ActiveTripBannerView(trip: trip)
                    }

                    Text("Upcoming Trips")
                        .font(.headline)
                        .padding(.horizontal)

                    if viewModel.isLoading {
                        ProgressView().frame(maxWidth: .infinity)
                    } else if viewModel.upcomingTrips.isEmpty {
                        Text("No upcoming trips. Start planning!")
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding()
                    } else {
                        ForEach(viewModel.upcomingTrips) { trip in
                            NavigationLink(destination: ItineraryView(trip: trip)) {
                                TripCardView(trip: trip)
                            }
                            .buttonStyle(.plain)
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Welcome, \(authViewModel.currentUser?.displayName ?? "Traveler")")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: SettingsView()) {
                        Image(systemName: "gearshape.fill")
                    }
                }
            }
        }
    }
}

struct ActiveTripBannerView: View {
    let trip: Trip
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Active Trip").font(.caption).foregroundColor(.white.opacity(0.8))
            Text(trip.tripTitle).font(.title2.bold()).foregroundColor(.white)
            Text(trip.destination).font(.subheadline).foregroundColor(.white.opacity(0.9))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.wandrPrimary)
        .cornerRadius(AppConstants.Layout.cardCornerRadius)
        .padding(.horizontal)
    }
}

struct TripCardView: View {
    let trip: Trip
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(trip.tripTitle).font(.headline)
                Text(trip.destination).font(.subheadline).foregroundColor(.secondary)
                Text("\(trip.durationDays) days").font(.caption).foregroundColor(.wandrPrimary)
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundColor(.secondary)
        }
        .cardStyle()
    }
}
