import SwiftUI
import FirebaseAuth

// MARK: - Mock data (AR discoveries — static until AR feature is built)

private struct MockDiscovery: Identifiable {
    let id = UUID()
    let landmark: String
    let snippet: String
    let icon: String
}

private let mockDiscoveries: [MockDiscovery] = [
    MockDiscovery(landmark: "Senso-ji Temple",
                  snippet: "Built in 628 AD, Tokyo's oldest temple survived...",
                  icon: "building.columns.fill"),
    MockDiscovery(landmark: "Eiffel Tower",
                  snippet: "Designed by Gustave Eiffel, originally intended...",
                  icon: "building.2.fill"),
]

// MARK: - HomeView

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showProfile: Bool = false

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {

                // ── HEADER ──
                HStack(alignment: .center, spacing: 0) {
                    VStack(alignment: .leading, spacing: 6) {
                        if viewModel.isLoading {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.wandrDivider)
                                .frame(width: 180, height: 24)
                                .shimmering()
                        } else {
                            Text("\(viewModel.greeting), \(viewModel.displayName) 👋")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(Color.wandrTextPrimary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        if viewModel.isLoading {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.wandrDivider)
                                .frame(width: 120, height: 16)
                        } else {
                            Text(viewModel.personalizedSubtitle)
                                .font(.system(size: 14))
                                .foregroundColor(Color.wandrTextSecondary)
                                .lineLimit(1)
                        }
                    }
                    Spacer(minLength: 12)

                    Button(action: { showProfile = true }) {
                        ZStack {
                            Circle()
                                .fill(LinearGradient(
                                    colors: [Color.wandrBlue, Color.wandrPurple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing))
                                .frame(width: 46, height: 46)
                                .shadow(color: Color.wandrBlue.opacity(0.3), radius: 8, y: 3)
                            if viewModel.isLoading {
                                ProgressView()
                                    .tint(.white)
                                    .scaleEffect(0.7)
                            } else {
                                Text(viewModel.userInitial.isEmpty ? "?" : viewModel.userInitial)
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.top, 56)
                .padding(.bottom, 24)

                // ── HERO CARD ──
                ZStack(alignment: .bottomLeading) {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(LinearGradient(
                            colors: [Color.wandrBlue, Color.wandrPurple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing))
                        .frame(maxWidth: .infinity)
                        .frame(height: 186)
                        .shadow(color: Color.wandrBlue.opacity(0.3), radius: 16, y: 6)

                    GeometryReader { geo in
                        Circle()
                            .fill(Color.white.opacity(0.08))
                            .frame(width: 140, height: 140)
                            .offset(x: geo.size.width - 60, y: -40)
                        Circle()
                            .fill(Color.white.opacity(0.05))
                            .frame(width: 90, height: 90)
                            .offset(x: geo.size.width - 20, y: 10)
                    }
                    .clipped()

                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 6) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 11, weight: .bold))
                            Text("AI TRIP PLANNER")
                                .font(.system(size: 11, weight: .bold))
                                .tracking(1.5)
                        }
                        .foregroundColor(.white.opacity(0.85))

                        Text("Plan your next\nadventure")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                            .lineSpacing(2)

                        HStack(spacing: 10) {
                            HStack(spacing: 8) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 13))
                                    .foregroundColor(.white.opacity(0.7))
                                Text("Where do you want to go?")
                                    .font(.system(size: 13))
                                    .foregroundColor(.white.opacity(0.7))
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, 14)
                            .frame(height: 38)
                            .background(Color.white.opacity(0.15))
                            .cornerRadius(19)

                            ZStack {
                                Circle()
                                    .fill(Color.white.opacity(0.2))
                                    .frame(width: 38, height: 38)
                                Image(systemName: "mic.fill")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 20)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 28)

                // ── QUICK ACTIONS ──
                VStack(alignment: .leading, spacing: 14) {
                    Text("Quick Actions")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(Color.wandrTextPrimary)
                        .padding(.horizontal, 20)

                    HStack(spacing: 0) {
                        QuickActionButton(icon: "camera.viewfinder", label: "AR Explore", color: "7C3AED")
                        QuickActionButton(icon: "fork.knife",        label: "Food Scan",  color: "059669")
                        QuickActionButton(icon: "safari.fill",       label: "Nearby",     color: "D97706")
                        QuickActionButton(icon: "book.fill",         label: "Journal",    color: "DC2626")
                    }
                    .padding(.horizontal, 12)
                }
                .padding(.bottom, 28)

                // ── STATS ROW ──
                HStack(spacing: 12) {
                    HomeStatCard(
                        value: "\(viewModel.tripCount)",
                        label: "Trips Planned",
                        icon: "map.fill",
                        color: "4F6EF7")
                    HomeStatCard(
                        value: viewModel.travelStyle.isEmpty ? "—" : viewModel.travelStyle,
                        label: "Travel Style",
                        icon: "tag.fill",
                        color: "7C3AED")
                    HomeStatCard(
                        value: "\(viewModel.userInterests.count)",
                        label: "Interests",
                        icon: "heart.fill",
                        color: "DC2626")
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 28)

                // ── SUGGESTED DESTINATIONS ──
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Explore the World")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(Color.wandrTextPrimary)
                            if !viewModel.travelStyle.isEmpty {
                                Text("Picked for your \(viewModel.travelStyle) style")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color.wandrTextSecondary)
                            }
                        }
                        Spacer()
                        Button(action: {}) {
                            Text("See all")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color.wandrBlue)
                        }
                    }
                    .padding(.horizontal, 20)

                    if viewModel.isLoadingDestinations {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                Spacer().frame(width: 6)
                                ForEach(0..<5, id: \.self) { _ in
                                    DestinationCardSkeleton()
                                }
                                Spacer().frame(width: 6)
                            }
                        }
                    } else if viewModel.destinationsError != nil {
                        VStack(spacing: 12) {
                            Image(systemName: "wifi.exclamationmark")
                                .font(.system(size: 28))
                                .foregroundColor(Color.wandrTextTertiary)
                            Text("Couldn't load destinations")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color.wandrTextSecondary)
                            Button(action: {
                                viewModel.hasLoadedDestinations = false
                                Task { await viewModel.loadDestinations() }
                            }) {
                                Text("Try again")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Color.wandrBlue)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 8)
                                    .background(Color.wandrBlue.opacity(0.10))
                                    .cornerRadius(20)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 28)
                        .background(Color.white)
                        .cornerRadius(20)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.wandrDivider, lineWidth: 1))
                        .padding(.horizontal, 20)
                    } else if viewModel.destinations.isEmpty {
                        HStack {
                            Spacer()
                            Text("No destinations found")
                                .font(.system(size: 14))
                                .foregroundColor(Color.wandrTextSecondary)
                            Spacer()
                        }
                        .padding(.vertical, 32)
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                Spacer().frame(width: 6)
                                ForEach(viewModel.destinations) { dest in
                                    DynamicDestinationCard(destination: dest)
                                }
                                Spacer().frame(width: 6)
                            }
                        }
                    }
                }
                .padding(.bottom, 28)

                // ── AR DISCOVERIES ──
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("AR Discoveries")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(Color.wandrTextPrimary)
                        Spacer()
                        Button("See all") {}
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.wandrBlue)
                    }
                    .padding(.horizontal, 20)

                    if mockDiscoveries.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "camera.viewfinder")
                                .font(.system(size: 32))
                                .foregroundColor(Color.wandrTextTertiary)
                            Text("Scan your first landmark")
                                .font(.system(size: 14))
                                .foregroundColor(Color.wandrTextSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 32)
                        .background(Color.white)
                        .cornerRadius(20)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.wandrDivider, lineWidth: 1))
                        .padding(.horizontal, 20)
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                Spacer().frame(width: 6)
                                ForEach(mockDiscoveries) { d in
                                    ARDiscoveryCard(discovery: d)
                                }
                                Spacer().frame(width: 6)
                            }
                        }
                    }
                }
                .padding(.bottom, 110)
            }
        }
        .background(Color.wandrBG.ignoresSafeArea())
        .sheet(isPresented: $showProfile) {
            ProfileView()
                .environmentObject(authViewModel)
        }
    }
}

// MARK: - Subviews

private struct HomeStatCard: View {
    let value: String
    let label: String
    let icon: String
    let color: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: color).opacity(0.12))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Color(hex: color))
            }
            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color.wandrTextPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(Color.wandrTextSecondary)
                .lineLimit(1)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(18)
        .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.wandrDivider, lineWidth: 1))
    }
}

private struct QuickActionButton: View {
    let icon: String
    let label: String
    let color: String

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(hex: color).opacity(0.10))
                    .frame(width: 56, height: 56)
                    .shadow(color: Color(hex: color).opacity(0.15), radius: 6, y: 2)
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(Color(hex: color))
            }
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Color.wandrTextSecondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 4)
    }
}

private struct ARDiscoveryCard: View {
    let discovery: MockDiscovery

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.wandrPurple.opacity(0.10))
                    .frame(width: 44, height: 44)
                Image(systemName: discovery.icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Color.wandrPurple)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(discovery.landmark)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color.wandrTextPrimary)
                    .lineLimit(1)
                Text(discovery.snippet)
                    .font(.system(size: 12))
                    .foregroundColor(Color.wandrTextSecondary)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(width: 260)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.wandrDivider, lineWidth: 1))
    }
}
