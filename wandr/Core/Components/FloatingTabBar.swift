import SwiftUI

private struct TabItem {
    let icon: String
    let label: String
    let tag: Int
}

struct FloatingTabBar: View {
    @Binding var selectedTab: Int

    private let tabs: [TabItem] = [
        TabItem(icon: "house.fill",   label: "Home",     tag: 0),
        TabItem(icon: "map.fill",     label: "Trips",    tag: 1),
        TabItem(icon: "camera.fill",  label: "Camera",   tag: 2),
        TabItem(icon: "safari.fill",  label: "Discover", tag: 3),
        TabItem(icon: "book.fill",    label: "Journal",  tag: 4),
    ]

    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(tabs, id: \.tag) { tab in
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedTab = tab.tag
                        }
                    } label: {
                        if tab.tag == 2 {
                            cameraTab
                        } else {
                            regularTab(tab)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 32)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 32)
                            .stroke(Color.wandrDivider, lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.1), radius: 20, y: 4)
            )
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 24)
    }

    private var cameraTab: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.wandrBlue, Color.wandrPurple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 52, height: 52)
                .shadow(color: Color.wandrBlue.opacity(0.4), radius: 12, y: 4)
            Image(systemName: "camera.fill")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
        }
        .scaleEffect(selectedTab == 2 ? 1.1 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedTab)
    }

    private func regularTab(_ tab: TabItem) -> some View {
        VStack(spacing: 2) {
            if selectedTab == tab.tag {
                ZStack {
                    Circle()
                        .fill(Color.wandrBlue.opacity(0.1))
                        .frame(width: 44, height: 44)
                    Image(systemName: tab.icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.wandrBlue)
                }
                Text(tab.label)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.wandrBlue)
            } else {
                Image(systemName: tab.icon)
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(.wandrTextTertiary)
            }
        }
    }
}
