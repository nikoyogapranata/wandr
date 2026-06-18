import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel
    @StateObject private var viewModel = SettingsViewModel()

    var body: some View {
        Form {
            Section("Profile") {
                if let user = authViewModel.currentUser {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.title)
                            .foregroundColor(.wandrPrimary)
                        VStack(alignment: .leading) {
                            Text(user.displayName ?? "").fontWeight(.semibold)
                            Text(user.email ?? "").font(.caption).foregroundColor(.secondary)
                        }
                    }
                }
            }

            Section("Travel Preferences") {
                Picker("Travel Style", selection: $viewModel.travelStyle) {
                    ForEach(User.TravelStyle.allCases, id: \.self) { style in
                        Text(style.rawValue.capitalized).tag(style)
                    }
                }
            }

            Section("Notifications") {
                Toggle("Enable Notifications", isOn: $viewModel.notificationsEnabled)
            }

            Section {
                Button("Save Changes") {
                    if let uid = authViewModel.currentUser?.uid {
                        Task { await viewModel.saveSettings(uid: uid) }
                    }
                }
                .foregroundColor(.wandrPrimary)
            }

            Section {
                Button("Sign Out", role: .destructive) {
                    authViewModel.signOut()
                }
            }
        }
        .navigationTitle("Settings")
        .onAppear {
            if let uid = authViewModel.currentUser?.uid {
                Task { await viewModel.loadSettings(uid: uid) }
            }
        }
    }
}
