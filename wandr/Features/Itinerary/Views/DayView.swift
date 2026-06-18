import SwiftUI

struct DayView: View {
    let day: TripDay
    @ObservedObject var viewModel: ItineraryViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(day.stops) { stop in
                    NavigationLink(destination: StopDetailView(stop: stop, viewModel: viewModel)) {
                        HStack(spacing: 12) {
                            Circle()
                                .fill(Color(hex: stop.category.color))
                                .frame(width: 12, height: 12)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(stop.name).font(.subheadline).fontWeight(.medium)
                                Text(stop.category.rawValue.capitalized).font(.caption).foregroundColor(.secondary)
                            }
                            Spacer()
                            if let time = stop.startTime {
                                Text(time).font(.caption).foregroundColor(.secondary)
                            }
                            Image(systemName: "chevron.right").foregroundColor(.secondary).font(.caption)
                        }
                        .padding()
                        .background(Color.wandrBackground)
                    }
                    .buttonStyle(.plain)
                    Divider()
                }
            }
        }
    }
}
