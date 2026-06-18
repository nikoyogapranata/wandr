import SwiftUI

struct AROverlayView: View {
    let discovery: ARDiscovery
    @ObservedObject var viewModel: ARViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(discovery.placeName)
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
                Button {
                    if viewModel.isNarrating {
                        viewModel.stopNarration()
                    } else {
                        viewModel.narrateDiscovery(discovery)
                    }
                } label: {
                    Image(systemName: viewModel.isNarrating ? "speaker.slash.fill" : "speaker.wave.2.fill")
                        .foregroundColor(.white)
                }
            }

            Text(discovery.summary)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.9))
                .lineLimit(4)

            if let wikiURL = discovery.wikiURL, let url = URL(string: wikiURL) {
                Link("Read more on Wikipedia", destination: url)
                    .font(.caption)
                    .foregroundColor(.wandrAccent)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(AppConstants.Layout.cardCornerRadius)
        .padding(.horizontal)
        .padding(.bottom, 16)
    }
}
