import SwiftUI

struct ConnectingView: View {
    @EnvironmentObject private var model: AppModel
    let device: TVDevice

    var body: some View {
        ZStack {
            PultBackground()

            VStack(spacing: 26) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(.thinMaterial)
                        .frame(width: 154, height: 154)

                    ProgressView()
                        .controlSize(.large)
                        .tint(PultTheme.accent)
                }

                VStack(spacing: 9) {
                    Text("Connecting")
                        .font(.system(size: 34, weight: .bold, design: .rounded))

                    Text(device.name)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }

                if let error = model.connectionError {
                    VStack(spacing: 16) {
                        Text(error)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)

                        HStack {
                            Button("Find another") {
                                model.beginDiscovery()
                            }
                            .buttonStyle(.bordered)

                            Button("Try again") {
                                model.reconnect()
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(PultTheme.accent)
                        }
                    }
                    .padding(20)
                    .pultCard()
                    .padding(.horizontal, 20)
                } else {
                    Text("If this is your first connection, a pairing code will appear on the TV.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 38)
                }

                Spacer()

                Button("Cancel") {
                    model.beginDiscovery()
                }
                .font(.subheadline.weight(.semibold))
                .padding(.bottom, 22)
            }
        }
    }
}

#Preview {
    ConnectingView(device: PreviewSupport.device)
        .environmentObject(PreviewSupport.appModel)
}
