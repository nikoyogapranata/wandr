import SwiftUI

struct JournalView: View {
    @StateObject private var viewModel = JournalViewModel()
    @State private var selectedTrip: Trip? = nil

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {

                // MARK: Header
                VStack(alignment: .leading, spacing: 6) {
                    Text("Journal")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(Color.wandrTextPrimary)
                    Text("Your travel stories")
                        .font(.system(size: 15))
                        .foregroundColor(Color.wandrTextSecondary)
                }
                .padding(.horizontal, 20)
                .padding(.top, 56)
                .padding(.bottom, 24)

                if viewModel.isLoadingTrips {
                    VStack(spacing: 16) {
                        ForEach(0..<3, id: \.self) { _ in
                            JournalCardSkeleton()
                        }
                    }
                    .padding(.horizontal, 20)

                } else if viewModel.completedTrips.isEmpty {
                    VStack(spacing: 20) {
                        Spacer().frame(height: 40)
                        ZStack {
                            Circle()
                                .fill(Color.wandrBlue.opacity(0.08))
                                .frame(width: 120, height: 120)
                            Image(systemName: "book.closed")
                                .font(.system(size: 48))
                                .foregroundColor(Color.wandrBlue.opacity(0.6))
                        }
                        VStack(spacing: 8) {
                            Text("No journals yet")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(Color.wandrTextPrimary)
                            Text("Complete a trip and Wandr\nwill help you write its story")
                                .font(.system(size: 15))
                                .foregroundColor(Color.wandrTextSecondary)
                                .multilineTextAlignment(.center)
                                .lineSpacing(3)
                        }
                        VStack(spacing: 12) {
                            HintRow(icon: "checkmark.circle.fill", color: "059669", text: "Mark a trip as Complete")
                            HintRow(icon: "sparkles",              color: "4F6EF7", text: "AI writes your travel story")
                            HintRow(icon: "pencil",                color: "7C3AED", text: "Edit and make it your own")
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(20)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.wandrDivider, lineWidth: 1)
                        )
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                    }
                    .frame(maxWidth: .infinity)

                } else {
                    VStack(spacing: 16) {
                        ForEach(viewModel.completedTrips) { trip in
                            JournalCard(
                                trip: trip,
                                hasJournal: viewModel.hasJournal(for: trip.id),
                                wordCount: viewModel.wordCount(for: trip.id),
                                isGenerating: viewModel.generatingTripId == trip.id,
                                onTap: {
                                    selectedTrip = trip
                                },
                                onGenerate: {
                                    Task {
                                        await viewModel.generateJournal(for: trip)
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 110)
                }
            }
        }
        .background(Color.wandrBG.ignoresSafeArea())
        .fullScreenCover(item: $selectedTrip) { trip in
            JournalEntryView(trip: trip, viewModel: viewModel)
        }
        .onAppear {
            viewModel.loadData()
        }
    }
}

// MARK: - JournalCard

struct JournalCard: View {
    let trip: Trip
    let hasJournal: Bool
    let wordCount: Int
    let isGenerating: Bool
    let onTap: () -> Void
    let onGenerate: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Photo header
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [Color.wandrBlue, Color.wandrPurple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(maxWidth: .infinity)
                    .frame(height: 120)

                if let photoURL = trip.coverPhotoURL,
                   let url = URL(string: photoURL) {
                    AsyncImage(url: url) { phase in
                        if case .success(let img) = phase {
                            img.resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity)
                                .frame(height: 120)
                                .clipped()
                                .cornerRadius(20, corners: [.topLeft, .topRight])
                        }
                    }
                }

                LinearGradient(
                    colors: [.clear, .black.opacity(0.5)],
                    startPoint: .center,
                    endPoint: .bottom
                )
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .frame(height: 120)

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(trip.destination)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                        Text("\(trip.durationDays) days")
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.85))
                    }
                    Spacer()
                    if hasJournal {
                        HStack(spacing: 4) {
                            Image(systemName: "book.fill")
                                .font(.system(size: 10))
                            Text("\(wordCount) words")
                                .font(.system(size: 11, weight: .medium))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(10)
                    }
                }
                .padding(14)
            }
            .frame(height: 120)

            // Action row
            HStack(spacing: 0) {
                if hasJournal {
                    Button(action: onTap) {
                        HStack(spacing: 6) {
                            Image(systemName: "book.fill")
                                .font(.system(size: 13))
                            Text("Read Journal")
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .foregroundColor(Color.wandrBlue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                    }
                    .buttonStyle(.plain)

                    Divider()
                        .frame(height: 20)
                        .background(Color.wandrDivider)

                    Button(action: onGenerate) {
                        HStack(spacing: 6) {
                            Image(systemName: isGenerating ? "arrow.triangle.2.circlepath" : "sparkles")
                                .font(.system(size: 13))
                            Text(isGenerating ? "Writing..." : "Regenerate")
                                .font(.system(size: 13, weight: .medium))
                        }
                        .foregroundColor(isGenerating ? Color.wandrTextTertiary : Color.wandrPurple)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                    }
                    .buttonStyle(.plain)
                    .disabled(isGenerating)

                } else {
                    Button(action: onGenerate) {
                        HStack(spacing: 8) {
                            if isGenerating {
                                ProgressView()
                                    .scaleEffect(0.7)
                                    .tint(Color.wandrBlue)
                                Text("Writing your story...")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(Color.wandrTextSecondary)
                            } else {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 14, weight: .semibold))
                                Text("Generate Journal")
                                    .font(.system(size: 14, weight: .semibold))
                            }
                        }
                        .foregroundColor(isGenerating ? Color.wandrTextSecondary : .white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(
                            isGenerating
                                ? AnyView(Color.wandrInput)
                                : AnyView(
                                    LinearGradient(
                                        colors: [Color.wandrBlue, Color.wandrPurple],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                        .cornerRadius(0)
                    }
                    .buttonStyle(.plain)
                    .disabled(isGenerating)
                }
            }
            .background(Color.white)
        }
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.06), radius: 12, y: 4)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.wandrDivider, lineWidth: 1)
        )
    }
}

// MARK: - HintRow

struct HintRow: View {
    let icon: String
    let color: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color(hex: color))
                .frame(width: 24)
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(Color.wandrTextPrimary)
            Spacer()
        }
    }
}

// MARK: - JournalCardSkeleton

struct JournalCardSkeleton: View {
    @State private var isAnimating = false

    var body: some View {
        VStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.wandrDivider)
                .frame(maxWidth: .infinity)
                .frame(height: 120)
            Rectangle()
                .fill(Color.white)
                .frame(height: 48)
        }
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0),
                            Color.white.opacity(0.4),
                            Color.white.opacity(0)
                        ],
                        startPoint: isAnimating ? .leading : .init(x: -1, y: 0),
                        endPoint: isAnimating ? .trailing : .leading
                    )
                )
                .animation(
                    .linear(duration: 1.2).repeatForever(autoreverses: false),
                    value: isAnimating
                )
        )
        .onAppear { isAnimating = true }
    }
}
