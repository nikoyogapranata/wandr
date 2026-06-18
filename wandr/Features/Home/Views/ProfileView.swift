import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct ProfileView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var displayName = ""
    @State private var email = ""
    @State var travelStyle: String = "—"
    @State var pace: String = "—"
    @State var tripCount: Int = 0

    var body: some View {
        ZStack {
            Color.wandrBG.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Close button
                    Button(action: { dismiss() }) {
                        ZStack {
                            Circle()
                                .fill(Color.wandrInput)
                                .frame(width: 34, height: 34)
                            Image(systemName: "xmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(Color.wandrTextSecondary)
                        }
                    }
                    .padding(.trailing, 20)
                    .padding(.top, 16)
                    .frame(maxWidth: .infinity, alignment: .trailing)

                    profileHeader
                    tasteCard
                    settingsSection
                    signOutButton
                }
            }
        }
        .onAppear {
            guard let user = Auth.auth().currentUser else { return }
            displayName = user.displayName ?? "Traveler"
            email = user.email ?? ""
            let db = Firestore.firestore()
            db.collection("users").document(user.uid).getDocument { snap, _ in
                DispatchQueue.main.async {
                    guard let data = snap?.data() else { return }
                    travelStyle = data["travelStyle"] as? String ?? "—"
                    pace        = data["pace"]        as? String ?? "—"
                }
            }
            db.collection("trips")
                .whereField("userId", isEqualTo: user.uid)
                .getDocuments { snap, _ in
                    DispatchQueue.main.async {
                        tripCount = snap?.documents.count ?? 0
                    }
                }
        }
    }

    // MARK: - Header

    private var profileHeader: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [Color.wandrBlue, Color.wandrPurple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 88, height: 88)
                    .shadow(color: Color.wandrBlue.opacity(0.3), radius: 16, y: 8)
                Text(String(displayName.prefix(1)).uppercased())
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
            }
            Text(displayName)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.wandrTextPrimary)
            Text(email)
                .font(.system(size: 14))
                .foregroundColor(.wandrTextSecondary)
        }
        .padding(.top, 16)
        .padding(.bottom, 32)
    }

    // MARK: - Taste profile card

    private var tasteCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("TRAVEL PROFILE")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.wandrTextTertiary)
                .tracking(1)
            HStack {
                ProfileStatItem(label: "Style", value: travelStyle)
                Rectangle()
                    .fill(Color.wandrDivider)
                    .frame(width: 1, height: 32)
                ProfileStatItem(label: "Pace", value: pace)
                Rectangle()
                    .fill(Color.wandrDivider)
                    .frame(width: 1, height: 32)
                ProfileStatItem(label: "Trips", value: "\(tripCount)")
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.wandrDivider, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
        .padding(.horizontal, 24)
        .padding(.bottom, 24)
    }

    // MARK: - Settings section

    private var settingsSection: some View {
        VStack(spacing: 0) {
            SettingsRow(icon: "person.fill",              label: "Edit Profile",    color: "4F6EF7")
            Rectangle().fill(Color.wandrDivider).frame(height: 0.5).padding(.leading, 56)
            SettingsRow(icon: "paintbrush.fill",          label: "Preferences",     color: "7C3AED")
            Rectangle().fill(Color.wandrDivider).frame(height: 0.5).padding(.leading, 56)
            SettingsRow(icon: "bell.fill",                label: "Notifications",   color: "D97706")
            Rectangle().fill(Color.wandrDivider).frame(height: 0.5).padding(.leading, 56)
            SettingsRow(icon: "questionmark.circle.fill", label: "Help & Support",  color: "059669")
        }
        .background(Color.white)
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.wandrDivider, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
        .padding(.horizontal, 24)
        .padding(.bottom, 16)
    }

    // MARK: - Sign out

    private var signOutButton: some View {
        Button(action: { authViewModel.signOut() }) {
            HStack(spacing: 10) {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 16))
                Text("Sign Out")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundColor(.wandrRed)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(Color.wandrRed.opacity(0.06))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.wandrRed.opacity(0.2), lineWidth: 1)
            )
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 40)
    }
}

// MARK: - Subviews

private struct ProfileStatItem: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.wandrTextPrimary)
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.wandrTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct SettingsRow: View {
    let icon: String
    let label: String
    let color: String

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: color).opacity(0.12))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(Color(hex: color))
            }
            Text(label)
                .font(.system(size: 16))
                .foregroundColor(.wandrTextPrimary)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13))
                .foregroundColor(.wandrTextTertiary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }
}
