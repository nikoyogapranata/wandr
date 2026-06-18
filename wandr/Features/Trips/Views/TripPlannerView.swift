import SwiftUI

struct TripPlannerView: View {
    @ObservedObject var viewModel: TripViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showLoading = false

    private let popularDestinations = [
        "Tokyo 🇯🇵", "Paris 🇫🇷", "Bali 🇮🇩",
        "New York 🇺🇸", "Kyoto 🇯🇵", "Santorini 🇬🇷",
        "Istanbul 🇹🇷", "Barcelona 🇪🇸", "Seoul 🇰🇷",
        "Amsterdam 🇳🇱", "Rome 🇮🇹", "Lisbon 🇵🇹"
    ]
    private let durationOptions = [1, 2, 3, 5, 7, 10, 14]
    private let vibeOptions = [
        "History", "Food", "Nature", "Nightlife",
        "Art", "Adventure", "Architecture", "Music",
        "Shopping", "Beaches", "Hiking", "Culture"
    ]

    var body: some View {
        NavigationView {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 28) {
                    destinationSection
                    durationSection
                    datesSection
                    vibeSection
                    detailsSection
                    Spacer().frame(height: 8)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 16)
            }
            .background(Color.wandrBG.ignoresSafeArea())
            .navigationTitle("Plan a Trip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(Color.wandrTextSecondary)
                    }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                bottomBar
            }
        }
        .fullScreenCover(isPresented: $showLoading) {
            TripLoadingView(destination: viewModel.plannerDestination) {}
        }
        .onAppear { viewModel.generatedTrip = nil }
        .alert("Error", isPresented: errorBinding) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    // MARK: - Section 1: Destination

    @ViewBuilder
    private var destinationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            PlannerSectionHeader(number: "01", title: "Where to?", subtitle: "Pick a destination")

            // Search field
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16))
                    .foregroundColor(viewModel.plannerDestination.isEmpty
                        ? Color.wandrTextTertiary : Color.wandrBlue)

                TextField("Search destination...", text: $viewModel.plannerDestination)
                    .font(.system(size: 15))
                    .foregroundColor(Color.wandrTextPrimary)
                    .autocorrectionDisabled()

                if !viewModel.plannerDestination.isEmpty {
                    Button { viewModel.plannerDestination = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundColor(Color.wandrTextTertiary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 52)
            .background(Color.white)
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        viewModel.plannerDestination.isEmpty ? Color.wandrDivider : Color.wandrBlue,
                        lineWidth: viewModel.plannerDestination.isEmpty ? 1 : 1.5
                    )
            )
            .shadow(color: .black.opacity(0.04), radius: 8, y: 2)

            // Popular destinations
            VStack(alignment: .leading, spacing: 8) {
                Text("Popular")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color.wandrTextTertiary)
                    .tracking(0.5)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(popularDestinations, id: \.self) { chip in
                            Button {
                                let city = chip.components(separatedBy: " ").dropLast().joined(separator: " ")
                                viewModel.plannerDestination = city
                            } label: {
                                Text(chip)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(Color.wandrTextPrimary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(Color.white)
                                    .cornerRadius(20)
                                    .overlay(RoundedRectangle(cornerRadius: 20)
                                        .stroke(Color.wandrDivider, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Section 2: Duration

    @ViewBuilder
    private var durationSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            PlannerSectionHeader(number: "02", title: "How long?", subtitle: "Select trip duration")

            HStack(spacing: 8) {
                ForEach(durationOptions, id: \.self) { days in
                    let isSelected = viewModel.plannerDurationDays == days
                    Button { viewModel.plannerDurationDays = days } label: {
                        VStack(spacing: 2) {
                            Text("\(days)")
                                .font(.system(size: 18, weight: .bold))
                            Text(days == 1 ? "day" : "days")
                                .font(.system(size: 10))
                        }
                        .foregroundColor(isSelected ? .white : Color.wandrTextPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            (isSelected
                                ? LinearGradient(colors: [Color.wandrBlue, Color.wandrPurple],
                                                 startPoint: .topLeading, endPoint: .bottomTrailing)
                                : LinearGradient(colors: [Color.white, Color.white],
                                                 startPoint: .topLeading, endPoint: .bottomTrailing))
                            .cornerRadius(14)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(isSelected ? Color.clear : Color.wandrDivider, lineWidth: 1.5)
                        )
                        .shadow(color: isSelected ? Color.wandrBlue.opacity(0.3) : .clear, radius: 8, y: 3)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Section 3: Dates

    @ViewBuilder
    private var datesSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            PlannerSectionHeader(number: "03", title: "When?", subtitle: "Choose travel dates")

            HStack(spacing: 10) {
                dateModeChip(mode: "flexible", label: "Flexible 📅")
                dateModeChip(mode: "specific", label: "Pick dates 🗓")
                Spacer()
            }

            if viewModel.plannerDateMode == "specific" {
                DatePicker("Start date",
                           selection: $viewModel.plannerStartDate,
                           displayedComponents: .date)
                    .datePickerStyle(.compact)
                    .accentColor(Color.wandrBlue)
                    .labelsHidden()
                    .padding(16)
                    .background(Color.white)
                    .cornerRadius(16)
                    .overlay(RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.wandrDivider, lineWidth: 1))
            }
        }
    }

    // MARK: - Section 4: Vibe

    @ViewBuilder
    private var vibeSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            PlannerSectionHeader(number: "04", title: "What's your vibe?",
                                 subtitle: "Personalize your experience")

            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                spacing: 8
            ) {
                ForEach(vibeOptions, id: \.self) { vibe in
                    let isSelected = viewModel.plannerInterests.contains(vibe)
                    Button {
                        if isSelected {
                            viewModel.plannerInterests.removeAll { $0 == vibe }
                        } else {
                            viewModel.plannerInterests.append(vibe)
                        }
                    } label: {
                        Text(vibe)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(isSelected ? .white : Color.wandrTextPrimary)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity)
                            .frame(height: 40)
                            .background(
                                (isSelected
                                    ? LinearGradient(colors: [Color.wandrBlue, Color.wandrPurple],
                                                     startPoint: .leading, endPoint: .trailing)
                                    : LinearGradient(colors: [Color.white, Color.white],
                                                     startPoint: .leading, endPoint: .trailing))
                                .cornerRadius(20)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(isSelected ? Color.clear : Color.wandrDivider, lineWidth: 1)
                            )
                            .shadow(color: isSelected ? Color.wandrBlue.opacity(0.25) : .clear,
                                    radius: 6, y: 2)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Section 5: Details

    private let groupSizeOptions    = ["Solo 🧍", "Couple 👫", "Small Group 👥", "Family 👨‍👩‍👧"]
    private let accommodationOptions = ["Hostel", "Hotel", "Boutique", "Resort"]
    private let transportOptions    = ["Walking", "Public Transit", "Taxi/Rideshare", "Rental Car"]
    private let dietaryOptions      = ["None", "Vegetarian", "Vegan", "Halal", "Gluten-Free"]
    private let activityOptions     = ["Easy 🚶", "Moderate 🚵", "Active 🏃"]

    @ViewBuilder
    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            PlannerSectionHeader(number: "05", title: "Tell us more",
                                 subtitle: "Help AI plan better for you")

            PlannerChipRow(
                label: "Group size",
                chips: groupSizeOptions,
                isSelected: { $0 == viewModel.selectedGroupSize },
                onTap: { viewModel.selectedGroupSize = $0 }
            )

            PlannerChipRow(
                label: "Accommodation",
                chips: accommodationOptions,
                isSelected: { $0 == viewModel.selectedAccommodation },
                onTap: { viewModel.selectedAccommodation = $0 }
            )

            PlannerChipRow(
                label: "Getting around",
                chips: transportOptions,
                isSelected: { $0 == viewModel.selectedTransport },
                onTap: { viewModel.selectedTransport = $0 }
            )

            // Multi-select dietary (inline — multi-select logic differs from single-select)
            PlannerDietaryRow(
                chips: dietaryOptions,
                selectedChips: viewModel.selectedDietary,
                onTap: { chip in
                    if viewModel.selectedDietary.contains(chip) {
                        viewModel.selectedDietary.removeAll { $0 == chip }
                    } else {
                        viewModel.selectedDietary.append(chip)
                    }
                }
            )

            PlannerChipRow(
                label: "Activity level",
                chips: activityOptions,
                isSelected: { $0 == viewModel.selectedActivityLevel },
                onTap: { viewModel.selectedActivityLevel = $0 }
            )
        }
    }

    // MARK: - Bottom bar

    private var bottomBar: some View {
        VStack(spacing: 12) {
            if viewModel.canGenerate {
                Text(viewModel.plannerSummaryText)
                    .font(.system(size: 13))
                    .foregroundColor(Color.wandrTextSecondary)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button(action: handleGenerate) {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 15, weight: .semibold))
                    Text("Plan with AI")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(
                    (viewModel.canGenerate
                        ? LinearGradient(colors: [Color.wandrBlue, Color.wandrPurple],
                                         startPoint: .leading, endPoint: .trailing)
                        : LinearGradient(colors: [Color.wandrDivider, Color.wandrDivider],
                                         startPoint: .leading, endPoint: .trailing))
                    .cornerRadius(14)
                )
                .shadow(color: viewModel.canGenerate ? Color.wandrBlue.opacity(0.3) : .clear,
                        radius: 12, y: 4)
            }
            .buttonStyle(.plain)
            .disabled(!viewModel.canGenerate)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color.white)
        .overlay(alignment: .top) { Divider() }
    }

    // MARK: - Helpers

    private func dateModeChip(mode: String, label: String) -> some View {
        let isSelected = viewModel.plannerDateMode == mode
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                viewModel.plannerDateMode = mode
            }
        } label: {
            Text(label)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : Color.wandrTextPrimary)
                .padding(.horizontal, 16)
                .frame(height: 44)
                .background(
                    (isSelected
                        ? LinearGradient(colors: [Color.wandrBlue, Color.wandrPurple],
                                         startPoint: .leading, endPoint: .trailing)
                        : LinearGradient(colors: [Color.white, Color.white],
                                         startPoint: .leading, endPoint: .trailing))
                    .cornerRadius(22)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(isSelected ? Color.clear : Color.wandrDivider, lineWidth: 1.5)
                )
                .shadow(color: isSelected ? Color.wandrBlue.opacity(0.3) : .clear, radius: 8, y: 3)
        }
        .buttonStyle(.plain)
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }

    private func handleGenerate() {
        hideKeyboard()
        viewModel.generatedTrip = nil
        showLoading = true
        Task {
            await viewModel.generateTrip()
            showLoading = false
            if viewModel.generatedTrip != nil {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    dismiss()
                }
            }
        }
    }
}

// MARK: - PlannerChipRow (single-select)

private struct PlannerChipRow: View {
    let label: String
    let chips: [String]
    let isSelected: (String) -> Bool
    let onTap: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Color.wandrTextSecondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(chips, id: \.self) { chip in
                        PlannerChip(
                            label: chip,
                            selected: isSelected(chip),
                            action: { onTap(chip) }
                        )
                    }
                }
            }
        }
    }
}

// MARK: - PlannerDietaryRow (multi-select)

private struct PlannerDietaryRow: View {
    let chips: [String]
    let selectedChips: [String]
    let onTap: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Dietary preferences")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Color.wandrTextSecondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(chips, id: \.self) { chip in
                        PlannerChip(
                            label: chip,
                            selected: selectedChips.contains(chip),
                            action: { onTap(chip) }
                        )
                    }
                }
            }
        }
    }
}

// MARK: - PlannerChip

private struct PlannerChip: View {
    let label: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 13, weight: selected ? .semibold : .regular))
                .foregroundColor(selected ? .white : Color.wandrTextPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    selected
                        ? LinearGradient(colors: [Color.wandrBlue, Color.wandrPurple],
                                         startPoint: .leading, endPoint: .trailing)
                        : LinearGradient(colors: [Color.white, Color.white],
                                         startPoint: .leading, endPoint: .trailing))
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(selected ? Color.clear : Color.wandrDivider, lineWidth: 1.5))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - PlannerSectionHeader

private struct PlannerSectionHeader: View {
    let number: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.wandrBlue.opacity(0.10))
                    .frame(width: 32, height: 32)
                Text(number)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color.wandrBlue)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Color.wandrTextPrimary)
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(Color.wandrTextSecondary)
            }
            Spacer()
        }
    }
}
