import SwiftUI

struct TripLoadingView: View {
    let destination: String
    let onComplete: () -> Void

    @State private var currentStep: Int = 0
    @State private var progress: CGFloat = 0

    private var steps: [String] {[
        "Understanding your preferences...",
        "Researching \(destination)...",
        "Curating local experiences...",
        "Building day-by-day schedule...",
        "Adding insider tips...",
        "Finalizing your itinerary..."
    ]}

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.wandrBlue, Color.wandrPurple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Icon
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: 100, height: 100)
                    Image(systemName: "sparkles")
                        .font(.system(size: 44, weight: .medium))
                        .foregroundColor(.white)
                }
                .padding(.bottom, 32)

                Text("Planning your trip")
                    .font(.system(size: 28, weight: .black))
                    .foregroundColor(.white)
                    .padding(.bottom, 8)

                Text("to \(destination)")
                    .font(.system(size: 18))
                    .foregroundColor(.white.opacity(0.8))
                    .padding(.bottom, 48)

                // Progress bar
                VStack(spacing: 16) {
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white.opacity(0.25))
                            .frame(height: 6)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white)
                            .frame(width: max(0, UIScreen.main.bounds.width - 80) * progress, height: 6)
                            .animation(.easeInOut(duration: 0.6), value: progress)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 40)

                    if currentStep < steps.count {
                        Text(steps[currentStep])
                            .font(.system(size: 15))
                            .foregroundColor(.white.opacity(0.85))
                            .multilineTextAlignment(.center)
                            .animation(.easeInOut(duration: 0.4), value: currentStep)
                    }
                }

                Spacer()
                Spacer()
            }
        }
        .onAppear { animateProgress() }
    }

    private func animateProgress() {
        let totalDuration: Double = Double(steps.count) * 1.0
        let stepDuration = totalDuration / Double(steps.count)

        for i in 0..<steps.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + stepDuration * Double(i)) {
                withAnimation { currentStep = i }
                withAnimation(.easeInOut(duration: stepDuration)) {
                    progress = CGFloat(i + 1) / CGFloat(steps.count)
                }
            }
        }
    }
}
