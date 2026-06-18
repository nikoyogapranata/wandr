import SwiftUI

struct FoodScannerView: View {
    @StateObject private var viewModel = FoodScannerViewModel()
    @State private var showDetail = false

    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Image(systemName: "barcode.viewfinder")
                    .font(.system(size: 80))
                    .foregroundColor(.wandrPrimary)

                Text("Scan a barcode or take a photo of food to get instant AI analysis")
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)

                VStack(spacing: 12) {
                    Button {
                        // Launch barcode scanner
                    } label: {
                        Label("Scan Barcode", systemImage: "barcode.viewfinder")
                            .frame(maxWidth: .infinity, minHeight: AppConstants.Layout.buttonHeight)
                    }
                    .background(Color.wandrPrimary)
                    .foregroundColor(.white)
                    .cornerRadius(12)

                    Button {
                        // Launch camera for photo analysis
                    } label: {
                        Label("Take Photo", systemImage: "camera.fill")
                            .frame(maxWidth: .infinity, minHeight: AppConstants.Layout.buttonHeight)
                    }
                    .background(Color.wandrSurface)
                    .foregroundColor(.wandrPrimary)
                    .cornerRadius(12)
                }
                .padding(.horizontal)

                if viewModel.isLoading { ProgressView("Analyzing...") }

                if let error = viewModel.errorMessage {
                    Text(error).foregroundColor(.red).font(.caption)
                }

                Spacer()
            }
            .padding(.top, 40)
            .navigationTitle("Food Scanner")
            .sheet(isPresented: $showDetail) {
                if let info = viewModel.foodInfo {
                    FoodDetailView(foodInfo: info, aiAnalysis: viewModel.aiAnalysis)
                }
            }
        }
    }
}
