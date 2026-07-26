import SwiftUI
import UIKit

enum PultTheme {
    static let accent = Color(
        red: 0.95,
        green: 0.32,
        blue: 0.16
    )
    static let warmGlow = Color(
        red: 1.0,
        green: 0.74,
        blue: 0.42
    )
    static let coolGlow = Color(
        red: 0.30,
        green: 0.68,
        blue: 0.92
    )
    static let canvas = Color(uiColor: .systemGroupedBackground)
    static let raised = Color(uiColor: .secondarySystemGroupedBackground)
}

struct PultBackground: View {
    var body: some View {
        ZStack {
            PultTheme.canvas

            Circle()
                .fill(PultTheme.warmGlow.opacity(0.24))
                .frame(width: 340, height: 340)
                .blur(radius: 90)
                .offset(x: 170, y: -310)

            Circle()
                .fill(PultTheme.coolGlow.opacity(0.15))
                .frame(width: 300, height: 300)
                .blur(radius: 100)
                .offset(x: -190, y: 330)
        }
        .ignoresSafeArea()
    }
}

struct PultCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(.thinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(.white.opacity(0.16))
            }
            .shadow(color: .black.opacity(0.07), radius: 24, y: 12)
    }
}

extension View {
    func pultCard() -> some View {
        modifier(PultCardModifier())
    }
}

struct PultPressStyle: ButtonStyle {
    var scale = 0.96

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .opacity(configuration.isPressed ? 0.82 : 1)
            .animation(
                .spring(response: 0.24, dampingFraction: 0.76),
                value: configuration.isPressed
            )
    }
}

enum Haptics {
    static func tap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func select() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
}
