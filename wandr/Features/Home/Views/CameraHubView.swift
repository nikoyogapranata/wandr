import SwiftUI

struct CameraHubView: View {
    var body: some View {
        ZStack {
            Color.wandrBG.ignoresSafeArea()

            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Camera")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.wandrTextPrimary)
                    Text("Explore the world through your lens")
                        .font(.system(size: 15))
                        .foregroundColor(.wandrTextSecondary)
                }
                .padding(.horizontal, 24)
                .padding(.top, 56)
                .padding(.bottom, 40)
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(spacing: 16) {
                    // AR City Storyteller
                    Button(action: { print("AR tapped") }) {
                        ZStack(alignment: .bottomLeading) {
                            RoundedRectangle(cornerRadius: 24)
                                .fill(LinearGradient(
                                    colors: [Color(hex: "1A0D3E"), Color(hex: "0D0A2E")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                                .frame(height: 200)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 24)
                                        .stroke(Color(hex: "7C3AED").opacity(0.4), lineWidth: 1)
                                )

                            Image(systemName: "camera.viewfinder")
                                .font(.system(size: 80))
                                .foregroundColor(Color(hex: "7C3AED").opacity(0.15))
                                .padding(24)
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)

                            VStack(alignment: .leading, spacing: 8) {
                                HStack(spacing: 6) {
                                    Image(systemName: "arkit")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(Color(hex: "7C3AED"))
                                    Text("AUGMENTED REALITY")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(Color(hex: "7C3AED"))
                                        .tracking(1.5)
                                }
                                Text("AR City\nStoryteller")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(.white)
                                Text("Point at any landmark to reveal its story")
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(hex: "AEAEB2"))
                            }
                            .padding(24)
                        }
                    }
                    .buttonStyle(.plain)
                    .shadow(color: Color(hex: "7C3AED").opacity(0.2), radius: 16, y: 8)

                    // Food Scanner
                    Button(action: { print("Food tapped") }) {
                        ZStack(alignment: .bottomLeading) {
                            RoundedRectangle(cornerRadius: 24)
                                .fill(LinearGradient(
                                    colors: [Color(hex: "0D2E1A"), Color(hex: "0A1A0F")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                                .frame(height: 200)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 24)
                                        .stroke(Color(hex: "059669").opacity(0.4), lineWidth: 1)
                                )

                            Image(systemName: "fork.knife")
                                .font(.system(size: 80))
                                .foregroundColor(Color(hex: "059669").opacity(0.15))
                                .padding(24)
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)

                            VStack(alignment: .leading, spacing: 8) {
                                HStack(spacing: 6) {
                                    Image(systemName: "cpu")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(Color(hex: "059669"))
                                    Text("AI VISION")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(Color(hex: "059669"))
                                        .tracking(1.5)
                                }
                                Text("Food\nScanner")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(.white)
                                Text("Identify any dish and learn its story")
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(hex: "AEAEB2"))
                            }
                            .padding(24)
                        }
                    }
                    .buttonStyle(.plain)
                    .shadow(color: Color(hex: "059669").opacity(0.2), radius: 16, y: 8)
                }
                .padding(.horizontal, 24)

                Spacer()
            }
        }
    }
}
