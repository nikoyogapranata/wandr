import SwiftUI

struct ItineraryView: View {
    @StateObject private var viewModel: ItineraryViewModel

    init(trip: Trip) {
        _viewModel = StateObject(wrappedValue: ItineraryViewModel(trip: trip))
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(viewModel.trip.days.indices, id: \.self) { i in
                        let day = viewModel.trip.days[i]
                        Button {
                            viewModel.selectedDayIndex = i
                        } label: {
                            VStack(spacing: 2) {
                                Text("Day \(day.dayNumber)").font(.caption.bold())
                                Text(day.date.formatted("EEE")).font(.caption2)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(viewModel.selectedDayIndex == i ? Color.wandrPrimary : Color.wandrSurface)
                            .foregroundColor(viewModel.selectedDayIndex == i ? .white : .primary)
                            .cornerRadius(20)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
            }
            .background(Color.wandrBackground)

            if let day = viewModel.selectedDay {
                DayView(day: day, viewModel: viewModel)
            } else {
                Text("No days planned yet").foregroundColor(.secondary).frame(maxHeight: .infinity)
            }
        }
        .navigationTitle(viewModel.trip.tripTitle)
        .navigationBarTitleDisplayMode(.inline)
    }
}
