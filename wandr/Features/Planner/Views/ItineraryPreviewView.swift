import SwiftUI

struct ItineraryPreviewView: View {
    let trip: Trip
    @ObservedObject var viewModel: PlannerViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var isSaving = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(trip.destination)
                        .font(.largeTitle.bold())
                        .padding(.horizontal)

                    Text("\(trip.durationDays) days · \(trip.startDate.formatted("MMM d")) – \(trip.endDate.formatted("MMM d, yyyy"))")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)

                    ForEach(trip.days) { day in
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Day \(day.dayNumber)").font(.headline).padding(.horizontal)
                            ForEach(day.stops) { stop in
                                StopRowView(stop: stop)
                            }
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Your Itinerary")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Discard") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isSaving = true
                        Task {
                            await viewModel.saveTrip(trip)
                            isSaving = false
                            dismiss()
                        }
                    } label: {
                        if isSaving { ProgressView() } else { Text("Save").fontWeight(.semibold) }
                    }
                }
            }
        }
    }
}

struct StopRowView: View {
    let stop: TripStop
    var body: some View {
        HStack {
            Image(systemName: stop.category.icon)
                .foregroundColor(.wandrPrimary)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(stop.name).font(.subheadline).fontWeight(.medium)
                Text(stop.address).font(.caption).foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding(.horizontal)
        .padding(.vertical, 4)
    }
}
