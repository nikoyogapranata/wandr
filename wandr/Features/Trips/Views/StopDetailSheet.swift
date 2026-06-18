import SwiftUI
import MapKit

struct StopDetailSheet: View {
    let stop: TripStop
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {

                    // ── HERO ──
                    ZStack(alignment: .bottomLeading) {
                        // Background: photo or rich gradient fallback
                        if let imageURL = stop.imageURL, let url = URL(string: imageURL) {
                            AsyncImage(url: url) { phase in
                                if case .success(let image) = phase {
                                    image
                                        .resizable()
                                        .scaledToFill()
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 240)
                                        .clipped()
                                } else {
                                    gradientHeroFallback
                                }
                            }
                        } else {
                            gradientHeroFallback
                        }

                        // Scrim overlay for text readability
                        LinearGradient(
                            colors: [.clear, .black.opacity(0.55)],
                            startPoint: .center,
                            endPoint: .bottom
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 240)

                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 6) {
                                Image(systemName: stop.category.icon)
                                    .font(.system(size: 11, weight: .bold))
                                Text(stop.category.rawValue.capitalized.uppercased())
                                    .font(.system(size: 11, weight: .bold))
                                    .tracking(1.2)
                            }
                            .foregroundColor(.white.opacity(0.8))

                            Text(stop.name)
                                .font(.system(size: 26, weight: .black))
                                .foregroundColor(.white)
                        }
                        .padding(20)
                    }
                    .frame(height: 240)

                    // ── CONTENT ──
                    VStack(alignment: .leading, spacing: 20) {

                        // Info chips
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                if let arr = stop.arrivalTime {
                                    InfoChip(icon: "clock", text: arr)
                                } else if let dur = stop.startTime {
                                    InfoChip(icon: "clock", text: dur)
                                }
                                if let dur = stop.duration {
                                    InfoChip(icon: "hourglass", text: "\(dur) min")
                                }
                                InfoChip(icon: stop.category.icon, text: stop.category.rawValue.capitalized)
                                if let rating = stop.rating {
                                    InfoChip(icon: "star.fill", text: String(format: "%.1f", rating))
                                }
                                InfoChip(icon: "mappin", text: stop.address)
                            }
                            .padding(.horizontal, 20)
                        }

                        // Notes / AI blurb
                        if let notes = stop.notes, !notes.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Label("About", systemImage: "info.circle.fill")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(Color(hex: stop.category.color))
                                Text(notes)
                                    .font(.system(size: 15))
                                    .foregroundColor(Color.wandrTextPrimary)
                                    .lineSpacing(4)
                            }
                            .padding(16)
                            .background(Color(hex: stop.category.color).opacity(0.07))
                            .cornerRadius(14)
                            .padding(.horizontal, 20)
                        }

                        // Mini map
                        Map(coordinateRegion: .constant(MKCoordinateRegion(
                            center: stop.coordinate,
                            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                        )), annotationItems: [stop]) { s in
                            MapMarker(coordinate: s.coordinate,
                                      tint: Color(hex: stop.category.mapPinColor))
                        }
                        .frame(height: 200)
                        .cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.wandrDivider, lineWidth: 1))
                        .clipped()
                        .padding(.horizontal, 20)

                        Spacer().frame(height: 40)
                    }
                    .padding(.top, 20)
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

    private var gradientHeroFallback: some View {
        ZStack {
            Rectangle()
                .fill(LinearGradient(
                    colors: gradientForCategory(stop.category),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing))
                .frame(maxWidth: .infinity)
                .frame(height: 240)
            VStack(spacing: 12) {
                Image(systemName: stop.category.icon)
                    .font(.system(size: 56, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                Text(stop.name)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
        }
    }
}

// MARK: - InfoChip

struct InfoChip: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(Color.wandrTextSecondary)
            Text(text)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Color.wandrTextPrimary)
                .lineLimit(1)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.04), radius: 4, y: 1)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.wandrDivider, lineWidth: 1))
    }
}

// MARK: - Gradient helper

func gradientForCategory(_ category: StopCategory) -> [Color] {
    switch category {
    case .attraction:
        return [Color(hex: "F59E0B"), Color(hex: "EF4444")]
    case .restaurant:
        return [Color(hex: "059669"), Color(hex: "34D399")]
    case .cafe:
        return [Color(hex: "8B5CF6"), Color(hex: "A78BFA")]
    case .hotel:
        return [Color(hex: "D97706"), Color(hex: "F59E0B")]
    case .transport:
        return [Color(hex: "6B7280"), Color(hex: "9CA3AF")]
    case .shopping:
        return [Color(hex: "EC4899"), Color(hex: "F43F5E")]
    case .nature:
        return [Color(hex: "34D399"), Color(hex: "059669")]
    case .other:
        return [Color(hex: "4F6EF7"), Color(hex: "7C3AED")]
    }
}
