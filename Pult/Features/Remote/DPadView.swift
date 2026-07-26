import SwiftUI

struct DPadView: View {
    let onCommand: (RemoteCommand) -> Void

    var body: some View {
        ZStack {
            Circle()
                .fill(.thinMaterial)
                .overlay {
                    Circle()
                        .strokeBorder(.white.opacity(0.16))
                }
                .shadow(color: .black.opacity(0.08), radius: 30, y: 16)

            directionButton(.up, symbol: "chevron.up")
                .offset(y: -96)

            directionButton(.down, symbol: "chevron.down")
                .offset(y: 96)

            directionButton(.left, symbol: "chevron.left")
                .offset(x: -96)

            directionButton(.right, symbol: "chevron.right")
                .offset(x: 96)

            Button {
                Haptics.select()
                onCommand(.select)
            } label: {
                Text("OK")
                    .font(.title3.weight(.bold))
                    .frame(width: 88, height: 88)
                    .foregroundStyle(Color(uiColor: .systemBackground))
                    .background(Color.primary)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.2), radius: 18, y: 8)
            }
            .buttonStyle(PultPressStyle(scale: 0.92))
            .accessibilityLabel("Select")
        }
        .frame(width: 290, height: 290)
    }

    private func directionButton(
        _ command: RemoteCommand,
        symbol: String
    ) -> some View {
        Button {
            Haptics.tap()
            onCommand(command)
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 24, weight: .bold))
                .frame(width: 66, height: 66)
                .contentShape(Circle())
        }
        .buttonStyle(PultPressStyle(scale: 0.86))
        .buttonRepeatBehavior(.enabled)
        .accessibilityLabel(command.rawValue)
    }
}

#Preview {
    DPadView(onCommand: { _ in })
        .padding()
        .background(PultBackground())
}
