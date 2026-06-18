import SwiftUI

struct ContentView: View {
    @StateObject private var authViewModel = AuthViewModel()

    var body: some View {
        Group {
            if authViewModel.isAuthenticated {
                MainTabView()
            } else if authViewModel.showTasteProfileSetup {
                TasteProfileView()
                    .environmentObject(authViewModel)
            } else {
                SplashView()
                    .environmentObject(authViewModel)
            }
        }
        .environmentObject(authViewModel)
        .preferredColorScheme(.light)
    }
}
