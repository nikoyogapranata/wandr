import SwiftUI

struct DynamicDestinationCard: View {
    let destination: DestinationSuggestion
    @State private var showDetail: Bool = false

    var body: some View {
        Button(action: { showDetail = true }) {
            ZStack(alignment: .bottomLeading) {

                // Fallback gradient background (always rendered first)
                RoundedRectangle(cornerRadius: 20)
                    .fill(LinearGradient(
                        colors: fallbackGradient,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing))
                    .frame(width: 154, height: 196)

                // Async photo layer — covers gradient when loaded
                if let photoURL = destination.photoURL,
                   let url = URL(string: photoURL) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 154, height: 196)
                                .clipped()
                                .cornerRadius(20)
                        case .failure:
                            EmptyView()
                        case .empty:
                            DestinationCardSkeleton()
                        @unknown default:
                            EmptyView()
                        }
                    }
                }

                // Scrim for text readability
                LinearGradient(
                    colors: [.clear, .black.opacity(0.6)],
                    startPoint: .center,
                    endPoint: .bottom)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .frame(width: 154, height: 196)

                // Text content
                VStack(alignment: .leading, spacing: 3) {
                    Text(destination.flag)
                        .font(.system(size: 26))
                    Text(destination.city)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Text(destination.country)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.85))
                        .lineLimit(1)
                    if let firstTag = destination.tags.first {
                        Text(firstTag)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.white.opacity(0.20))
                            .cornerRadius(10)
                    }
                }
                .padding(12)
            }
            .shadow(color: .black.opacity(0.14), radius: 10, y: 4)
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showDetail) {
            DestinationDetailSheet(destination: destination)
        }
    }

    private var fallbackGradient: [Color] {
        let gradients: [[Color]] = [
            [Color(hex: "667EEA"), Color(hex: "764BA2")],
            [Color(hex: "F093FB"), Color(hex: "F5576C")],
            [Color(hex: "4FACFE"), Color(hex: "00F2FE")],
            [Color(hex: "43E97B"), Color(hex: "38F9D7")],
            [Color(hex: "FA709A"), Color(hex: "FEE140")],
            [Color(hex: "A18CD1"), Color(hex: "FBC2EB")],
            [Color(hex: "FCCB90"), Color(hex: "D57EEB")],
            [Color(hex: "96FBC4"), Color(hex: "F9F586")],
        ]
        let index = abs(destination.city.hashValue) % gradients.count
        return gradients[index]
    }
}
