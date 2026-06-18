import SwiftUI

struct TripSummaryView: View {
    let trip: Trip

    var totalStops: Int { trip.days.flatMap(\.stops).count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(trip.destination).font(.largeTitle.bold())
                    Text("\(trip.startDate.formatted("MMM d")) – \(trip.endDate.formatted("MMM d, yyyy"))")
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)

                HStack(spacing: 16) {
                    StatCard(label: "Days",  value: "\(trip.durationDays)")
                    StatCard(label: "Stops", value: "\(totalStops)")
                }
                .padding(.horizontal)

                Text("Itinerary").font(.headline).padding(.horizontal)

                ForEach(trip.days) { day in
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Day \(day.dayNumber) — \(day.date.formatted("EEEE, MMM d"))")
                            .font(.subheadline).fontWeight(.semibold).padding(.horizontal)
                        ForEach(day.stops) { stop in
                            HStack {
                                Image(systemName: stop.category.icon)
                                    .foregroundColor(Color(hex: stop.category.color))
                                    .frame(width: 24)
                                Text(stop.name).font(.subheadline)
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("Trip Summary")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct StatCard: View {
    let label: String
    let value: String
    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.title.bold()).foregroundColor(.wandrPrimary)
            Text(label).font(.caption).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.wandrSurface)
        .cornerRadius(12)
    }
}
