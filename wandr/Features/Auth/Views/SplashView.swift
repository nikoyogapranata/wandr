import SwiftUI

struct SplashView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showOnboarding = false
    @State private var logoOpacity: Double = 0
    @State private var logoScale: CGFloat = 0.85
    @State private var taglineOpacity: Double = 0

    var body: some View {
        ZStack {
            if showOnboarding {
                OnboardingView()
                    .environmentObject(authViewModel)
                    .transition(.opacity)
            } else {
                splashContent
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: showOnboarding)
    }

    private var splashContent: some View {
        ZStack {
            Color.wandrBG.ignoresSafeArea()

            Circle()
                .fill(Color.wandrBlue.opacity(0.08))
                .frame(width: 320, height: 320)
                .offset(x: -90, y: -220)
            Circle()
                .fill(Color.wandrPurple.opacity(0.06))
                .frame(width: 240, height: 240)
                .offset(x: 110, y: 200)

            VStack(spacing: 0) {
                Text("wandr")
                    .font(.system(size: 64, weight: .black))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.wandrBlue, Color.wandrPurple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .opacity(logoOpacity)
                    .scaleEffect(logoScale)
                Text("Plan it. Explore it. Remember it.")
                    .font(.system(size: 16))
                    .foregroundColor(.wandrTextSecondary)
                    .padding(.top, 8)
                    .opacity(taglineOpacity)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                logoOpacity = 1
                logoScale = 1.0
            }
            withAnimation(.easeOut(duration: 0.6).delay(0.3)) {
                taglineOpacity = 1
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                showOnboarding = true
            }
        }
    }
}
