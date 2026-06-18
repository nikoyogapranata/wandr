import SwiftUI

struct DestinationDetailSheet: View {
    let destination: DestinationSuggestion
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {

                    // ── HERO ──
                    ZStack(alignment: .bottomLeading) {
                        Rectangle()
                            .fill(LinearGradient(
                                colors: [Color.wandrBlue, Color.wandrPurple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing))
                            .frame(maxWidth: .infinity)
                            .frame(height: 280)

                        if let photoURL = destination.photoURL,
                           let url = URL(string: photoURL) {
                            AsyncImage(url: url) { phase in
                                if case .success(let image) = phase {
                                    image
                                        .resizable()
                                        .scaledToFill()
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 280)
                                        .clipped()
                                }
                            }
                        }

                        LinearGradient(
                            colors: [.clear, .black.opacity(0.55)],
                            startPoint: .center,
                            endPoint: .bottom)
                        .frame(maxWidth: .infinity)
                        .frame(height: 280)

                        VStack(alignment: .leading, spacing: 6) {
                            Text(destination.flag)
                                .font(.system(size: 40))
                            Text(destination.city)
                                .font(.system(size: 32, weight: .black))
                                .foregroundColor(.white)
                            Text(destination.country)
                                .font(.system(size: 17))
                                .foregroundColor(.white.opacity(0.85))
                        }
                        .padding(24)
                    }

                    // ── CONTENT ──
                    VStack(alignment: .leading, spacing: 20) {

                        // Why you'll love it
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Why you'll love it", systemImage: "sparkles")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(Color.wandrBlue)
                            Text(destination.shortDescription)
                                .font(.system(size: 16))
                                .foregroundColor(Color.wandrTextPrimary)
                                .lineSpacing(4)
                        }
                        .padding(18)
                        .background(Color.wandrBlue.opacity(0.06))
                        .cornerRadius(16)

                        // Tags
                        VStack(alignment: .leading, spacing: 10) {
                            Text("HIGHLIGHTS")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(Color.wandrTextTertiary)
                                .tracking(1.5)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(destination.tags, id: \.self) { tag in
                                        Text(tag)
                                            .font(.system(size: 13, weight: .medium))
                                            .foregroundColor(Color.wandrBlue)
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 7)
                                            .background(Color.wandrBlue.opacity(0.10))
                                            .cornerRadius(20)
                                    }
                                }
                            }
                        }

                        // Plan trip CTA
                        Button(action: { dismiss() }) {
                            HStack(spacing: 8) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 15, weight: .semibold))
                                Text("Plan a trip here")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(LinearGradient(
                                colors: [Color.wandrBlue, Color.wandrPurple],
                                startPoint: .leading,
                                endPoint: .trailing))
                            .cornerRadius(14)
                            .shadow(color: Color.wandrBlue.opacity(0.3), radius: 12, y: 4)
                        }
                        .padding(.top, 8)
                    }
                    .padding(24)
                }
            }
            .ignoresSafeArea(edges: .top)

            // Close button
            Button(action: { dismiss() }) {
                ZStack {
                    Circle()
                        .fill(Color.black.opacity(0.4))
                        .frame(width: 34, height: 34)
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .padding(.top, 48)
            .padding(.trailing, 16)
        }
        .background(Color.wandrBG)
    }
}
