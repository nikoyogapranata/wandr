import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Int = 0
    @EnvironmentObject var authViewModel: AuthViewModel

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case 0:  HomeView().environmentObject(authViewModel)
                case 1:  TripsView().environmentObject(authViewModel)
                case 2:  CameraHubView().environmentObject(authViewModel)
                case 3:  DiscoverView().environmentObject(authViewModel)
                case 4:  JournalView().environmentObject(authViewModel)
                default: HomeView().environmentObject(authViewModel)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            FloatingTabBar(selectedTab: $selectedTab)
        }
        .background(Color.wandrBG)
        .ignoresSafeArea(edges: .bottom)
    }
}
