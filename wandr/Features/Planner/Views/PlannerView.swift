import SwiftUI

struct PlannerView: View {
    @StateObject private var viewModel = PlannerViewModel()
    @EnvironmentObject private var authViewModel: AuthViewModel
    @State private var showPreview = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    TripFormView(viewModel: viewModel)

                    Button {
                        Task {
                            await viewModel.generateItinerary()
                            if viewModel.generatedTrip != nil { showPreview = true }
                        }
                    } label: {
                        HStack {
                            Image(systemName: "sparkles")
                            Text(viewModel.isGenerating ? "Generating..." : "Generate with AI")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity, minHeight: AppConstants.Layout.buttonHeight)
                    }
                    .background(Color.wandrPrimary)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .disabled(viewModel.isGenerating || viewModel.destination.isBlank)
                    .padding(.horizontal)

                    if let error = viewModel.errorMessage {
                        Text(error).foregroundColor(.red).font(.caption)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Plan a Trip")
            .sheet(isPresented: $showPreview) {
                if let trip = viewModel.generatedTrip {
                    ItineraryPreviewView(trip: trip, viewModel: viewModel)
                }
            }
        }
    }
}
