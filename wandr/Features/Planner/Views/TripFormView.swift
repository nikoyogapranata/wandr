import SwiftUI

struct TripFormView: View {
    @ObservedObject var viewModel: PlannerViewModel

    private let styleOptions = ["budget", "mid-range", "luxury"]

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "mappin.circle.fill").foregroundColor(.wandrPrimary)
                TextField("Destination (e.g. Tokyo, Japan)", text: $viewModel.destination)
            }
            .padding()
            .background(Color.wandrSurface)
            .cornerRadius(12)

            DatePicker("Start Date", selection: $viewModel.startDate, displayedComponents: .date)

            Stepper("Duration: \(viewModel.durationDays) day\(viewModel.durationDays == 1 ? "" : "s")",
                    value: $viewModel.durationDays, in: 1...30)

            VStack(alignment: .leading, spacing: 8) {
                Text("Travel Style").font(.subheadline).foregroundColor(.secondary)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(styleOptions, id: \.self) { style in
                            Button(style.capitalized) {
                                viewModel.travelStyle = style
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(viewModel.travelStyle == style ? Color.wandrPrimary : Color.wandrSurface)
                            .foregroundColor(viewModel.travelStyle == style ? .white : .primary)
                            .cornerRadius(20)
                        }
                    }
                }
            }
        }
        .padding(.horizontal)
    }
}
