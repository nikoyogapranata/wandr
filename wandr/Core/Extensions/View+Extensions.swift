import SwiftUI

private struct ShimmerModifier: ViewModifier {
    @State private var animating = false
    func body(content: Content) -> some View {
        content
            .opacity(animating ? 0.3 : 0.7)
            .animation(
                Animation.easeInOut(duration: 0.85).repeatForever(autoreverses: true),
                value: animating
            )
            .onAppear { animating = true }
    }
}

extension View {
    func shimmering() -> some View {
        modifier(ShimmerModifier())
    }
    func cardStyle(radius: CGFloat = 16) -> some View {
        self
            .padding()
            .background(Color.wandrSurface)
            .cornerRadius(radius)
            .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 2)
    }

    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat
    var corners: UIRectCorner
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
