import SwiftUI

struct HistoryView: View {
    @StateObject private var viewModel = HistoryViewModel()
    @EnvironmentObject private var authViewModel: AuthViewModel

    var body: some View {
        NavigationView {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else if viewModel.completedTrips.isEmpty {
                    Text("No past trips yet. Go explore!")
                        .foregroundColor(.secondary)
                } else {
                    List(viewModel.completedTrips) { trip in
                        NavigationLink(destination: TripSummaryView(trip: trip)) {
                            TripHistoryRowView(trip: trip)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("History")
            .task {
                if let uid = authViewModel.currentUser?.uid {
                    await viewModel.loadHistory(for: uid)
                }
            }
        }
    }
}

struct TripHistoryRowView: View {
    let trip: Trip
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(trip.tripTitle).font(.headline)
            Text(trip.destination).font(.subheadline).foregroundColor(.secondary)
            Text("\(trip.startDate.formatted("MMM d")) – \(trip.endDate.formatted("MMM d, yyyy"))")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}
