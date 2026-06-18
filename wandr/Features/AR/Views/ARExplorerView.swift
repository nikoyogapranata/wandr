import SwiftUI

struct ARExplorerView: View {
    @StateObject private var viewModel = ARViewModel()
    @State private var showOverlay = false

    var body: some View {
        ZStack {
            ARCameraView(viewModel: viewModel)
                .ignoresSafeArea()

            VStack {
                Spacer()

                if let discovery = viewModel.activeDiscovery {
                    AROverlayView(discovery: discovery, viewModel: viewModel)
                        .transition(.move(edge: .bottom))
                }

                HStack(spacing: 24) {
                    if viewModel.isLoading {
                        ProgressView().tint(.white)
                    } else {
                        Button {
                            // Capture and identify via camera
                        } label: {
                            Image(systemName: "camera.circle.fill")
                                .font(.system(size: 64))
                                .foregroundColor(.white)
                        }
                    }
                }
                .padding(.bottom, 32)
            }
        }
        .navigationTitle("AR Explorer")
    }
}
