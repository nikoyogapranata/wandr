import SwiftUI

// MARK: - Page data model

struct OnboardingPage {
    let pageColor: Color
    let icon: String
    let headline: String
    let body: String

    static let all: [OnboardingPage] = [
        OnboardingPage(
            pageColor: Color(hex: "4F6EF7"),
            icon: "map.fill",
            headline: "Trip planning,\nreimagined.",
            body: "Describe your dream trip in one sentence. AI builds the perfect itinerary in seconds."
        ),
        OnboardingPage(
            pageColor: Color(hex: "7C3AED"),
            icon: "camera.viewfinder",
            headline: "Every street\nhas a story.",
            body: "Point your camera at any landmark. Watch its history come alive in augmented reality."
        ),
        OnboardingPage(
            pageColor: Color(hex: "059669"),
            icon: "book.fill",
            headline: "Your journey,\nautomatically told.",
            body: "Wandr tracks everywhere you go and writes your travel story while you live it."
        )
    ]
}

// MARK: - OnboardingView

struct OnboardingView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var currentPage = 0
    @State private var showLanding = false
    @State private var showSignUp = false
    @State private var showLogin = false

    private let pages = OnboardingPage.all

    var body: some View {
        ZStack {
            if showLanding {
                LandingView()
                    .environmentObject(authViewModel)
                    .transition(.opacity)
            } else if showSignUp {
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
                onboardingContent
                    .transition(.opacity)
            }
        }
    }

    private var onboardingContent: some View {
        TabView(selection: $currentPage) {
            ForEach(0..<pages.count, id: \.self) { index in
                OnboardingPageView(
                    page: pages[index],
                    pageIndex: index,
                    currentPage: currentPage,
                    totalPages: pages.count,
                    onNext: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentPage = min(currentPage + 1, pages.count - 1)
                        }
                    },
                    onSkip: {
                        withAnimation(.easeInOut(duration: 0.3)) { showLanding = true }
                    },
                    onGetStarted: {
                        withAnimation(.easeInOut(duration: 0.3)) { showSignUp = true }
                    },
                    onSignIn: {
                        withAnimation(.easeInOut(duration: 0.3)) { showLogin = true }
                    }
                )
                .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .ignoresSafeArea()
    }
}

// MARK: - Per-page view

private struct OnboardingPageView: View {
    let page: OnboardingPage
    let pageIndex: Int
    let currentPage: Int
    let totalPages: Int
    let onNext: () -> Void
    let onSkip: () -> Void
    let onGetStarted: () -> Void
    let onSignIn: () -> Void

    @State private var floatOffset: CGFloat = 8

    var isLastPage: Bool { pageIndex == totalPages - 1 }

    var body: some View {
        ZStack {
            Color.wandrBG.ignoresSafeArea()

            Circle()
                .fill(page.pageColor.opacity(0.12))
                .frame(width: 340, height: 340)
                .offset(x: 70, y: -180)
                .blur(radius: 2)
            Circle()
                .fill(page.pageColor.opacity(0.07))
                .frame(width: 200, height: 200)
                .offset(x: -90, y: -220)

            VStack(spacing: 0) {
                Spacer()

                iconSection
                    .padding(.bottom, 48)

                Text(page.headline)
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(.wandrTextPrimary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 32)
                    .padding(.bottom, 16)

                Text(page.body)
                    .font(.system(size: 17))
                    .foregroundColor(.wandrTextSecondary)
                    .multilineTextAlignment(.leading)
                    .lineSpacing(4)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 32)

                Spacer()

                bottomSection
                    .padding(.bottom, 52)
            }
        }
        .overlay(alignment: .topTrailing) {
            if !isLastPage {
                Button("Skip", action: onSkip)
                    .font(.system(size: 15))
                    .foregroundColor(.wandrTextSecondary)
                    .padding(.top, 56)
                    .padding(.trailing, 24)
            }
        }
        .onAppear {
            withAnimation(
                Animation.easeInOut(duration: 3.0).repeatForever(autoreverses: true)
            ) {
                floatOffset = -8
            }
        }
    }

    private var iconSection: some View {
        ZStack {
            Circle()
                .fill(page.pageColor.opacity(0.12))
                .frame(width: 140, height: 140)
                .blur(radius: 20)
            Circle()
                .fill(page.pageColor.opacity(0.15))
                .frame(width: 100, height: 100)
            Image(systemName: page.icon)
                .font(.system(size: 44))
                .foregroundColor(page.pageColor)
        }
        .offset(y: floatOffset)
    }

    private var bottomSection: some View {
        VStack(spacing: 20) {
            HStack(spacing: 8) {
                ForEach(0..<totalPages, id: \.self) { i in
                    Capsule()
                        .fill(i == currentPage ? page.pageColor : Color.wandrDivider)
                        .frame(width: i == currentPage ? 24 : 8, height: 8)
                        .animation(.spring(), value: currentPage)
                }
            }

            if isLastPage {
                VStack(spacing: 12) {
                    Button(action: onGetStarted) {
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
                    Button("Sign In", action: onSignIn)
                        .font(.system(size: 15))
                        .foregroundColor(.wandrTextSecondary)
                }
                .padding(.horizontal, 32)
            } else {
                VStack(spacing: 12) {
                    Button(action: onNext) {
                        Text("Next")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(page.pageColor)
                            .cornerRadius(14)
                    }
                    Button("Skip", action: onSkip)
                        .font(.system(size: 15))
                        .foregroundColor(.wandrTextSecondary)
                }
                .padding(.horizontal, 32)
            }
        }
    }
}
