import SwiftUI

struct SignUpView: View {
    let onBack: () -> Void
    let onSignIn: () -> Void

    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""

    private var passwordsMatch: Bool {
        confirmPassword.isEmpty || password == confirmPassword
    }

    private var isFormValid: Bool {
        !fullName.isEmpty &&
        !email.isEmpty &&
        !password.isEmpty &&
        !confirmPassword.isEmpty &&
        password == confirmPassword
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.white.ignoresSafeArea()

            Circle()
                .fill(Color.wandrPurple.opacity(0.06))
                .frame(width: 260, height: 260)
                .offset(x: 110, y: -60)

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

                    Text("Create account.")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.wandrTextPrimary)
                        .padding(.bottom, 8)

                    Text("Join thousands of smarter travelers.")
                        .font(.system(size: 16))
                        .foregroundColor(.wandrTextSecondary)
                        .padding(.bottom, 32)

                    VStack(spacing: 12) {
                        WandrTextField(icon: "person.fill", placeholder: "Full name", text: $fullName)
                        WandrTextField(icon: "envelope", placeholder: "Email address", text: $email, keyboardType: .emailAddress)
                        WandrSecureField(icon: "lock", placeholder: "Password", text: $password)
                        WandrSecureField(icon: "lock.fill", placeholder: "Confirm password", text: $confirmPassword)

                        if !passwordsMatch {
                            Text("Passwords do not match")
                                .font(.system(size: 13))
                                .foregroundColor(.wandrRed)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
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
                        Task { await authViewModel.signUp(email: email, password: password, fullName: fullName) }
                    }) {
                        Group {
                            if authViewModel.isLoading {
                                ProgressView().tint(.white)
                            } else {
                                Text("Create Account")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(isFormValid ? .white : .wandrTextTertiary)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(
                            Group {
                                if isFormValid {
                                    LinearGradient(
                                        colors: [Color.wandrBlue, Color.wandrPurple],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                } else {
                                    LinearGradient(
                                        colors: [Color.wandrInput, Color.wandrInput],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                }
                            }
                        )
                        .cornerRadius(14)
                    }
                    .disabled(!isFormValid || authViewModel.isLoading)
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
                        Text("Already have an account?")
                            .font(.system(size: 14))
                            .foregroundColor(.wandrTextSecondary)
                        Button("Sign in", action: onSignIn)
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
