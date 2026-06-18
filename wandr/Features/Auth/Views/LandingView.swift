import SwiftUI

struct LandingView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showSignUp = false
    @State private var showLogin = false

    var body: some View {
        ZStack {
            if showSignUp {
                SignUpView(
                    onBack: { withAnimation(.easeInOut(duration: 0.3)) { showSignUp = false } },
                    onSignIn: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showSignUp = false
                            showLogin = true
                        }
                    }
                )
                .environmentObject(authViewModel)
                .transition(.opacity)
            } else if showLogin {
                LoginView(
                    onBack: { withAnimation(.easeInOut(duration: 0.3)) { showLogin = false } },
                    onSignUp: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showLogin = false
                            showSignUp = true
                        }
                    }
                )
                .environmentObject(authViewModel)
                .transition(.opacity)
            } else {
                landingContent
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: showSignUp)
        .animation(.easeInOut(duration: 0.3), value: showLogin)
    }

    private var landingContent: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [Color.wandrBlue, Color.wandrPurple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color.white.opacity(0.1))
                .frame(width: 280, height: 280)
                .offset(x: -90, y: -360)
            Circle()
                .fill(Color.white.opacity(0.07))
                .frame(width: 200, height: 200)
                .offset(x: 110, y: -260)

            VStack(spacing: 8) {
                Text("wandr")
                    .font(.system(size: 56, weight: .black))
                    .foregroundColor(.white)
                Text("Your AI travel companion")
                    .font(.system(size: 17))
                    .foregroundColor(.white.opacity(0.85))
            }
            .padding(.bottom, 290)

            VStack(spacing: 12) {
                Button(action: { withAnimation(.easeInOut(duration: 0.3)) { showSignUp = true } }) {
                    Text("Get Started")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(
                            LinearGradient(
                                colors: [Color.wandrBlue, Color.wandrPurple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(14)
                }

                Button(action: { withAnimation(.easeInOut(duration: 0.3)) { showLogin = true } }) {
                    Text("Sign In")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.wandrTextPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.wandrDivider, lineWidth: 1.5)
                        )
                }

                Text("By continuing, you agree to our Terms & Privacy Policy")
                    .font(.system(size: 12))
                    .foregroundColor(.wandrTextTertiary)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 24)
            .padding(.top, 28)
            .padding(.bottom, 52)
            .background(
                RoundedRectangle(cornerRadius: 32)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.08), radius: 24, y: -4)
            )
        }
        .ignoresSafeArea(edges: .bottom)
    }
}
