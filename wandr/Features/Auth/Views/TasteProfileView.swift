import SwiftUI
import FirebaseAuth

struct TasteProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var currentStep = 0
    @State private var selectedStyle = ""
    @State private var selectedInterests: [String] = []
    @State private var selectedPace = ""
    @State private var isSaving = false

    private var progress: Double { Double(currentStep + 1) / 3.0 }

    private var canContinue: Bool {
        switch currentStep {
        case 0: return !selectedStyle.isEmpty
        case 1: return !selectedInterests.isEmpty
        case 2: return !selectedPace.isEmpty
        default: return false
        }
    }

    var body: some View {
        ZStack {
            Color.wandrBG.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar.padding(.bottom, 32)

                ScrollView(showsIndicators: false) {
                    stepContent
                        .animation(.easeInOut(duration: 0.3), value: currentStep)
                }

                continueButton
                    .padding(.horizontal, 24)
                    .padding(.bottom, 48)
            }
        }
    }

    // MARK: - Top bar

    private var topBar: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Step \(currentStep + 1) of 3")
                .font(.system(size: 14))
                .foregroundColor(.wandrTextSecondary)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.wandrDivider)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(
                            LinearGradient(
                                colors: [Color.wandrBlue, Color.wandrPurple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * progress)
                }
            }
            .frame(height: 4)
            .animation(.easeInOut(duration: 0.3), value: progress)
        }
        .padding(.horizontal, 24)
        .padding(.top, 60)
    }

    // MARK: - Step router

    @ViewBuilder
    private var stepContent: some View {
        switch currentStep {
        case 0: styleStep
        case 1: interestsStep
        default: paceStep
        }
    }

    // MARK: - Step 0: Travel style

    private var styleStep: some View {
        VStack(alignment: .leading, spacing: 0) {
            stepHeadline("What's your travel style?", subtitle: "We'll tailor every itinerary to match.")
            VStack(spacing: 12) {
                optionCard(emoji: "🎒", title: "Budget",    subtitle: "Keep it lean and local",          isSelected: selectedStyle == "Budget")    { selectedStyle = "Budget" }
                optionCard(emoji: "✈️", title: "Mid-Range", subtitle: "Comfort without compromise",       isSelected: selectedStyle == "Mid-Range") { selectedStyle = "Mid-Range" }
                optionCard(emoji: "💎", title: "Luxury",    subtitle: "Only the finest experiences",      isSelected: selectedStyle == "Luxury")    { selectedStyle = "Luxury" }
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Step 1: Interests

    private var interestsStep: some View {
        let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
        let items: [(String, String)] = [
            ("🏛", "History"), ("🍜", "Food"),    ("🌿", "Nature"),
            ("🌃", "Nightlife"), ("🎨", "Art"),  ("🏔", "Adventure"),
            ("🏛", "Architecture"), ("🎵", "Music")
        ]
        return VStack(alignment: .leading, spacing: 0) {
            stepHeadline("What do you love?", subtitle: "Pick as many as you like.")
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(items, id: \.1) { emoji, name in
                    interestChip(emoji: emoji, name: name)
                }
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Step 2: Pace

    private var paceStep: some View {
        VStack(alignment: .leading, spacing: 0) {
            stepHeadline("How do you like to travel?", subtitle: "We'll plan your days accordingly.")
            VStack(spacing: 12) {
                optionCard(emoji: "🗓", title: "Packed & Planned",      subtitle: "Every hour counts",           isSelected: selectedPace == "Packed & Planned")      { selectedPace = "Packed & Planned" }
                optionCard(emoji: "🌊", title: "Relaxed & Spontaneous", subtitle: "See where the day takes me",  isSelected: selectedPace == "Relaxed & Spontaneous") { selectedPace = "Relaxed & Spontaneous" }
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Continue button

    private var continueButton: some View {
        Button(action: handleContinue) {
            Group {
                if isSaving {
                    ProgressView().tint(.white)
                } else {
                    Text(currentStep < 2 ? "Continue" : "Let's go")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(canContinue ? .white : .wandrTextTertiary)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                Group {
                    if canContinue {
                        LinearGradient(
                            colors: [Color.wandrBlue, Color.wandrPurple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    } else {
                        LinearGradient(
                            colors: [Color.wandrInput, Color.wandrInput],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    }
                }
            )
            .cornerRadius(14)
        }
        .disabled(!canContinue || isSaving)
    }

    // MARK: - Helpers

    private func stepHeadline(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.wandrTextPrimary)
            Text(subtitle)
                .font(.system(size: 15))
                .foregroundColor(.wandrTextSecondary)
        }
        .padding(.bottom, 28)
    }

    private func optionCard(emoji: String, title: String, subtitle: String, isSelected: Bool, onSelect: @escaping () -> Void) -> some View {
        Button(action: onSelect) {
            HStack(spacing: 16) {
                Text(emoji).font(.system(size: 28))
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.wandrTextPrimary)
                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundColor(.wandrTextSecondary)
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .frame(height: 80)
            .background(isSelected ? Color.wandrBlue.opacity(0.06) : Color.white)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.wandrBlue : Color.wandrDivider, lineWidth: isSelected ? 2 : 1)
            )
            .shadow(color: .black.opacity(isSelected ? 0 : 0.04), radius: 6, y: 2)
        }
        .buttonStyle(.plain)
    }

    private func interestChip(emoji: String, name: String) -> some View {
        let isSelected = selectedInterests.contains(name)
        return Button(action: {
            if isSelected {
                selectedInterests.removeAll { $0 == name }
            } else {
                selectedInterests.append(name)
            }
        }) {
            VStack(spacing: 4) {
                Text(emoji).font(.system(size: 20))
                Text(name)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(isSelected ? .white : .wandrTextPrimary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background(
                Group {
                    if isSelected {
                        LinearGradient(
                            colors: [Color.wandrBlue, Color.wandrPurple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    } else {
                        LinearGradient(
                            colors: [Color.white, Color.white],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    }
                }
            )
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.clear : Color.wandrDivider, lineWidth: 1)
            )
            .shadow(color: .black.opacity(isSelected ? 0.08 : 0.03), radius: 6, y: 2)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Navigation

    private func handleContinue() {
        if currentStep < 2 {
            withAnimation(.easeInOut(duration: 0.3)) { currentStep += 1 }
        } else {
            completeProfile()
        }
    }

    private func completeProfile() {
        isSaving = true
        Task {
            do {
                guard let uid = Auth.auth().currentUser?.uid else { return }
                try await FirebaseService.shared.saveTasteProfile(
                    uid: uid,
                    travelStyle: selectedStyle,
                    interests: selectedInterests,
                    pace: selectedPace
                )
                await MainActor.run {
                    authViewModel.isAuthenticated = true
                    authViewModel.showTasteProfileSetup = false
                }
            } catch {
                print("Error saving taste profile: \(error)")
            }
            await MainActor.run { isSaving = false }
        }
    }
}
