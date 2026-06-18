import SwiftUI

struct LoginView: View {
    let onBack: () -> Void
    let onSignUp: () -> Void

    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.white.ignoresSafeArea()

            Circle()
                .fill(Color.wandrBlue.opacity(0.06))
                .frame(width: 280, height: 280)
                .offset(x: 100, y: -80)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.wandrTextPrimary)
                            .frame(width: 36, height: 36)
                    }
                    .padding(.top, 56)
                    .padding(.bottom, 40)

                    Text("Welcome back.")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.wandrTextPrimary)
                        .padding(.bottom, 8)

                    Text("Sign in to continue your journey.")
                        .font(.system(size: 16))
                        .foregroundColor(.wandrTextSecondary)
                        .padding(.bottom, 32)

                    VStack(spacing: 12) {
                        WandrTextField(icon: "envelope", placeholder: "Email address", text: $email, keyboardType: .emailAddress)
                        WandrSecureField(icon: "lock", placeholder: "Password", text: $password)
                    }
                    .padding(.bottom, 12)

                    if let error = authViewModel.errorMessage {
                        Text(error)
                            .font(.system(size: 14))
                            .foregroundColor(.wandrRed)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.bottom, 12)
                    }

                    Button(action: {
                        Task { await authViewModel.signIn(email: email, password: password) }
                    }) {
                        Group {
                            if authViewModel.isLoading {
                                ProgressView().tint(.white)
                            } else {
                                Text("Sign In")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                        }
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
                    .disabled(authViewModel.isLoading)
                    .padding(.bottom, 24)

                    HStack(spacing: 12) {
                        Rectangle().fill(Color.wandrDivider).frame(height: 1)
                        Text("or").font(.system(size: 14)).foregroundColor(.wandrTextTertiary)
                        Rectangle().fill(Color.wandrDivider).frame(height: 1)
                    }
                    .padding(.bottom, 24)

                    Button(action: { authViewModel.signInWithApple() }) {
                        HStack(spacing: 8) {
                            Image(systemName: "apple.logo")
                                .font(.system(size: 16, weight: .medium))
                            Text("Continue with Apple")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(Color.black)
                        .cornerRadius(14)
                    }
                    .padding(.bottom, 48)

                    HStack {
                        Spacer()
                        Text("Don't have an account?")
                            .font(.system(size: 14))
                            .foregroundColor(.wandrTextSecondary)
                        Button("Sign up", action: onSignUp)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.wandrBlue)
                        Spacer()
                    }
                    .padding(.bottom, 32)
                }
                .padding(.horizontal, 24)
            }
        }
    }
}
