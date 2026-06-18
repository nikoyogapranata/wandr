import SwiftUI

struct AddToTripSheet: View {
    let place: NearbyPlace
    let trips: [Trip]
    let onAdd: (Trip) -> Void
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Handle
            RoundedRectangle(cornerRadius: 2.5)
                .fill(Color.wandrDivider)
                .frame(width: 36, height: 5)
                .padding(.top, 10)
                .frame(maxWidth: .infinity)

            // Header
            VStack(alignment: .leading, spacing: 4) {
                Text("Add to Trip")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(Color.wandrTextPrimary)
                Text("Choose which trip to add \(place.name) to")
                    .font(.system(size: 14))
                    .foregroundColor(Color.wandrTextSecondary)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 20)

            Divider().background(Color.wandrDivider)

            // Trip list
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(trips) { trip in
                        Button(action: { onAdd(trip) }) {
                            HStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(LinearGradient(
                                            colors: [Color.wandrBlue, Color.wandrPurple],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing))
                                        .frame(width: 48, height: 48)
                                    Image(systemName: "airplane")
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundColor(.white)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(trip.destination)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(Color.wandrTextPrimary)
                                    Text("\(trip.durationDays) days · \(trip.status.rawValue.capitalized)")
                                        .font(.system(size: 13))
                                        .foregroundColor(Color.wandrTextSecondary)
                                }
                                Spacer()
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundColor(Color.wandrBlue)
                            }
                            .padding(14)
                            .background(Color.white)
                            .cornerRadius(16)
                            .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.wandrDivider, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 40)
            }
        }
        .background(Color.wandrBG)
        .presentationDetents([.medium])
    }
}
