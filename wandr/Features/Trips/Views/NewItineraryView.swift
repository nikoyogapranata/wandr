import SwiftUI
import MapKit

// MARK: - NewItineraryView (map-first, 52% map / 48% list)

struct NewItineraryView: View {
    @State var trip: Trip
    let tripViewModel: TripViewModel?

    @Environment(\.dismiss) private var dismiss
    @State private var selectedDayIndex: Int = 0
    @State private var selectedStop: TripStop?
    @State private var currentStatus: TripStatus
    @State private var editMode: Bool = false
    @State private var region: MKCoordinateRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 35.6762, longitude: 139.6503),
        span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)
    )

    init(trip: Trip, tripViewModel: TripViewModel? = nil) {
        _trip = State(initialValue: trip)
        self.tripViewModel = tripViewModel
        _currentStatus = State(initialValue: trip.status)
    }

    private var currentDay: TripDay? {
        guard trip.days.indices.contains(selectedDayIndex) else { return nil }
        return trip.days[selectedDayIndex]
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            // ── MAP (top 52%) ──
            GeometryReader { geo in
                VStack(spacing: 0) {
                    mapLayer
                        .frame(height: geo.size.height * 0.52)
                    Color.wandrBG
                        .frame(height: geo.size.height * 0.48)
                }
            }
            .ignoresSafeArea()

            // ── BOTTOM SHEET ──
            GeometryReader { geo in
                VStack(spacing: 0) {
                    Spacer()
                    bottomSheet
                        .frame(height: geo.size.height * 0.52)
                }
            }
            .ignoresSafeArea(edges: .bottom)

            // ── CLOSE BUTTON ──
            VStack {
                HStack {
                    Button(action: { dismiss() }) {
                        ZStack {
                            Circle()
                                .fill(Color.black.opacity(0.45))
                                .frame(width: 36, height: 36)
                            Image(systemName: "xmark")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.leading, 16)
                    .padding(.top, 52)
                    Spacer()
                }
                Spacer()
            }
            .ignoresSafeArea()
        }
        .sheet(item: $selectedStop) { stop in
            StopDetailSheet(stop: stop)
        }
        .onAppear { centerMapOnCurrentDay() }
        .onChange(of: selectedDayIndex) { _ in centerMapOnCurrentDay() }
    }

    // MARK: - Map layer

    private var mapLayer: some View {
        Group {
            if let day = currentDay, !day.stops.isEmpty {
                Map(coordinateRegion: $region, annotationItems: day.stops) { stop in
                    MapAnnotation(coordinate: stop.coordinate) {
                        MapPinView(stop: stop, isSelected: selectedStop?.id == stop.id) {
                            selectedStop = stop
                        }
                    }
                }
                .ignoresSafeArea()
            } else {
                Map(coordinateRegion: $region)
                    .ignoresSafeArea()
            }
        }
    }

    // MARK: - Bottom sheet

    private var bottomSheet: some View {
        VStack(spacing: 0) {
            // Drag handle
            RoundedRectangle(cornerRadius: 2.5)
                .fill(Color.wandrDivider)
                .frame(width: 36, height: 5)
                .padding(.top, 10)
                .padding(.bottom, 14)

            // Title row + reorder button + status badge
            HStack(alignment: .center, spacing: 10) {
                Text(trip.tripTitle)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color.wandrTextPrimary)
                    .lineLimit(1)

                Spacer(minLength: 8)

                // Reorder toggle button
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        editMode.toggle()
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: editMode ? "checkmark" : "arrow.up.arrow.down")
                            .font(.system(size: 12, weight: .semibold))
                        Text(editMode ? "Done" : "Reorder")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(Color.wandrBlue)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.wandrBlue.opacity(0.08))
                    .cornerRadius(12)
                }
                .buttonStyle(.plain)

                // Status badge — tappable Menu
                Menu {
                    if currentStatus == .planned {
                        Button {
                            currentStatus = .active
                            Task { @MainActor in tripViewModel?.markTripActive(trip) }
                        } label: {
                            Label("Mark as Active", systemImage: "airplane.departure")
                        }
                    }
                    if currentStatus != .completed {
                        Button {
                            currentStatus = .completed
                            Task { @MainActor in tripViewModel?.markTripComplete(trip) }
                        } label: {
                            Label("Mark as Complete", systemImage: "checkmark.circle")
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: statusIcon(currentStatus))
                            .font(.system(size: 12))
                        Text(currentStatus.rawValue.capitalized)
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(statusColor(currentStatus))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(statusColor(currentStatus).opacity(0.10))
                    .cornerRadius(12)
                }
            }
            .padding(.horizontal, 20)

            // Day selector
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Spacer().frame(width: 12)
                    ForEach(trip.days.indices, id: \.self) { i in
                        let day = trip.days[i]
                        Button {
                            selectedDayIndex = i
                        } label: {
                            VStack(spacing: 2) {
                                Text("Day \(day.dayNumber)")
                                    .font(.system(size: 13, weight: .semibold))
                                Text(day.date.formatted("EEE"))
                                    .font(.system(size: 11))
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                (selectedDayIndex == i
                                    ? LinearGradient(colors: [Color.wandrBlue, Color.wandrPurple],
                                                     startPoint: .leading, endPoint: .trailing)
                                    : LinearGradient(colors: [Color.white, Color.white],
                                                     startPoint: .leading, endPoint: .trailing))
                                .cornerRadius(20)
                            )
                            .foregroundColor(selectedDayIndex == i ? .white : Color.wandrTextSecondary)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(selectedDayIndex == i ? Color.clear : Color.wandrDivider,
                                            lineWidth: 1)
                            )
                            .shadow(color: selectedDayIndex == i ? Color.wandrBlue.opacity(0.25) : .clear,
                                    radius: 6, y: 2)
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer().frame(width: 12)
                }
            }
            .padding(.top, 12)
            .padding(.bottom, 14)

            Divider().padding(.horizontal, 20)

            // Stops list — normal or reorder mode
            if let day = currentDay {
                if editMode {
                    reorderList()
                } else {
                    stopsScrollView(day: day)
                }
            } else {
                Spacer()
                Text("No stops for this day")
                    .font(.system(size: 14))
                    .foregroundColor(Color.wandrTextSecondary)
                Spacer()
            }
        }
        .background(
            Color.wandrBG
                .cornerRadius(24, corners: [.topLeft, .topRight])
                .ignoresSafeArea(edges: .bottom)
        )
        .shadow(color: .black.opacity(0.08), radius: 20, y: -4)
    }

    // MARK: - Stops scroll view

    private func stopsScrollView(day: TripDay) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 10) {
                ForEach(Array(day.stops.enumerated()), id: \.element.id) { index, stop in
                    StopCard(stop: stop, index: index + 1) {
                        selectedStop = stop
                        withAnimation(.easeInOut(duration: 0.4)) {
                            region.center = stop.coordinate
                        }
                    }
                }
                Spacer().frame(height: 30)
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
        }
    }

    // MARK: - Reorder list

    private func reorderList() -> some View {
        List {
            ForEach(trip.days[selectedDayIndex].stops.indices, id: \.self) { idx in
                let stop = trip.days[selectedDayIndex].stops[idx]
                HStack(spacing: 12) {
                    Image(systemName: "line.3.horizontal")
                        .foregroundColor(Color.wandrTextTertiary)
                        .font(.system(size: 16))
                    ZStack {
                        Circle()
                            .fill(Color(hex: stop.category.color))
                            .frame(width: 28, height: 28)
                        Text("\(idx + 1)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(stop.name)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color.wandrTextPrimary)
                        if let time = stop.arrivalTime ?? stop.startTime {
                            Text(time)
                                .font(.system(size: 12))
                                .foregroundColor(Color.wandrBlue)
                        }
                    }
                    Spacer()
                    if let dur = stop.duration {
                        Text("\(dur)m")
                            .font(.system(size: 12))
                            .foregroundColor(Color.wandrTextSecondary)
                    }
                }
                .padding(.vertical, 4)
                .listRowBackground(Color.white)
                .listRowSeparatorTint(Color.wandrDivider)
            }
            .onMove { from, to in
                trip.days[selectedDayIndex].stops.move(fromOffsets: from, toOffset: to)
                Task {
                    try? await FirebaseService.shared.saveTrip(trip)
                }
            }
        }
        .listStyle(.plain)
        .environment(\.editMode, .constant(.active))
        .frame(maxHeight: .infinity)
    }

    // MARK: - Status helpers

    private func statusIcon(_ status: TripStatus) -> String {
        switch status {
        case .planned:   return "clock"
        case .active:    return "airplane"
        case .completed: return "checkmark.circle.fill"
        }
    }

    private func statusColor(_ status: TripStatus) -> Color {
        switch status {
        case .planned:   return Color.wandrBlue
        case .active:    return Color.wandrGreen
        case .completed: return Color(hex: "6B7280")
        }
    }

    // MARK: - Map helpers

    private func centerMapOnCurrentDay() {
        guard let day = currentDay, let first = day.stops.first else { return }
        withAnimation(.easeInOut(duration: 0.5)) {
            region.center = first.coordinate
        }
    }
}

// MARK: - MapPinView

private struct MapPinView: View {
    let stop: TripStop
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack {
                Circle()
                    .fill(Color(hex: stop.category.mapPinColor))
                    .frame(width: isSelected ? 40 : 32, height: isSelected ? 40 : 32)
                    .shadow(color: Color(hex: stop.category.color).opacity(0.4), radius: 6, y: 2)
                Image(systemName: stop.category.icon)
                    .font(.system(size: isSelected ? 16 : 13, weight: .semibold))
                    .foregroundColor(.white)
            }
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - StopCard

private struct StopCard: View {
    let stop: TripStop
    let index: Int
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                // Photo thumbnail with gradient fallback
                ZStack {
                    if let imageURL = stop.imageURL, let url = URL(string: imageURL) {
                        AsyncImage(url: url) { phase in
                            if case .success(let image) = phase {
                                image
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 64, height: 64)
                                    .clipped()
                                    .cornerRadius(12)
                            } else {
                                gradientThumbnail
                            }
                        }
                    } else {
                        gradientThumbnail
                    }
                }
                .frame(width: 64, height: 64)

                VStack(alignment: .leading, spacing: 6) {
                    Text(stop.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Color.wandrTextPrimary)
                        .lineLimit(1)

                    HStack(spacing: 8) {
                        if let time = stop.arrivalTime ?? stop.startTime {
                            HStack(spacing: 4) {
                                Image(systemName: "clock")
                                    .font(.system(size: 10))
                                Text(time)
                                    .font(.system(size: 11, weight: .medium))
                            }
                            .foregroundColor(Color.wandrBlue)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.wandrBlue.opacity(0.08))
                            .cornerRadius(8)
                        }
                        if let dur = stop.duration {
                            HStack(spacing: 4) {
                                Image(systemName: "timer")
                                    .font(.system(size: 10))
                                Text("\(dur)m")
                                    .font(.system(size: 11))
                            }
                            .foregroundColor(Color.wandrTextTertiary)
                        }
                        Spacer()
                        Text(stop.category.rawValue.capitalized)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(Color(hex: stop.category.color))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color(hex: stop.category.color).opacity(0.12))
                            .cornerRadius(8)
                    }
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color.wandrTextTertiary)
            }
            .padding(14)
            .background(Color.white)
            .cornerRadius(14)
            .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.wandrDivider, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var gradientThumbnail: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(LinearGradient(
                    colors: gradientForCategory(stop.category),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing))
                .frame(width: 64, height: 64)
            Image(systemName: stop.category.icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(.white)
        }
    }
}
