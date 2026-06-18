import SwiftUI

struct DestinationCardSkeleton: View {
    @State private var isAnimating: Bool = false

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.wandrDivider)
                .frame(width: 154, height: 196)

            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0),
                            Color.white.opacity(0.5),
                            Color.white.opacity(0),
                        ],
                        startPoint: isAnimating
                            ? .leading
                            : UnitPoint(x: -1, y: 0.5),
                        endPoint: isAnimating
                            ? .trailing
                            : .leading
                    )
                )
                .frame(width: 154, height: 196)
                .animation(
                    .linear(duration: 1.2).repeatForever(autoreverses: false),
                    value: isAnimating
                )

            VStack(alignment: .leading, spacing: 6) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.3))
                    .frame(width: 24, height: 24)
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.3))
                    .frame(width: 90, height: 16)
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 60, height: 12)
            }
            .padding(12)
        }
        .onAppear { isAnimating = true }
    }
}
