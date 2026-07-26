import SwiftUI

struct RemoteView: View {
    @EnvironmentObject private var model: AppModel
    @State private var showsSettings = false

    let device: TVDevice

    var body: some View {
        ZStack {
            PultBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    header

                    if model.connectionStatus != .connected {
                        disconnectedBanner
                    }

                    DPadView(onCommand: model.send)
                        .padding(.vertical, 2)

                    HStack(spacing: 12) {
                        RemoteActionButton(
                            title: "Back",
                            symbol: "chevron.backward"
                        ) {
                            send(.back)
                        }

                        RemoteActionButton(
                            title: "Home",
                            symbol: "house.fill"
                        ) {
                            send(.home)
                        }

                        RemoteActionButton(
                            title: "Play",
                            symbol: "playpause.fill"
                        ) {
                            send(.playPause)
                        }
                    }

                    volumeControl
                }
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 28)
            }
        }
        .sheet(isPresented: $showsSettings) {
            SettingsView(device: device)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    private var header: some View {
        HStack(spacing: 13) {
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 7) {
                    Circle()
                        .fill(statusColor)
                        .frame(width: 8, height: 8)
                    Text(model.connectionStatus.label.uppercased())
                        .font(.caption2.weight(.bold))
                        .tracking(1.2)
                        .foregroundStyle(.secondary)
                }

                Text(device.name)
                    .font(.title2.weight(.bold))
                    .lineLimit(1)
            }

            Spacer()

            Button {
                showsSettings = true
            } label: {
                Image(systemName: "ellipsis")
                    .font(.headline)
                    .frame(width: 44, height: 44)
                    .background(.thinMaterial)
                    .clipShape(Circle())
            }
            .buttonStyle(PultPressStyle())
            .accessibilityLabel("Settings")
        }
    }

    private var disconnectedBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "wifi.exclamationmark")
                .foregroundStyle(PultTheme.accent)

            Text("Connection paused")
                .font(.subheadline.weight(.semibold))

            Spacer()

            Button("Reconnect") {
                model.reconnect()
            }
            .font(.subheadline.weight(.bold))
            .foregroundStyle(PultTheme.accent)
        }
        .padding(14)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var volumeControl: some View {
        HStack(spacing: 0) {
            volumeButton(.volumeDown, symbol: "speaker.minus.fill", label: "Volume down")

            Divider()
                .frame(height: 34)

            volumeButton(.mute, symbol: "speaker.slash.fill", label: "Mute")

            Divider()
                .frame(height: 34)

            volumeButton(.volumeUp, symbol: "speaker.plus.fill", label: "Volume up")
        }
        .frame(height: 72)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(.white.opacity(0.14))
        }
        .shadow(color: .black.opacity(0.06), radius: 20, y: 10)
    }

    private func volumeButton(
        _ command: RemoteCommand,
        symbol: String,
        label: String
    ) -> some View {
        Button {
            send(command)
        } label: {
            Image(systemName: symbol)
                .font(.title3)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(PultPressStyle(scale: 0.9))
        .buttonRepeatBehavior(command == .mute ? .disabled : .enabled)
        .accessibilityLabel(label)
    }

    private var statusColor: Color {
        model.connectionStatus == .connected ? .green : PultTheme.accent
    }

    private func send(_ command: RemoteCommand) {
        command == .select ? Haptics.select() : Haptics.tap()
        model.send(command)
    }
}

private struct RemoteActionButton: View {
    let title: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 9) {
                Image(systemName: symbol)
                    .font(.title3)
                Text(title)
                    .font(.caption.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 78)
            .background(.thinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(PultPressStyle(scale: 0.94))
    }
}

#Preview {
    RemoteView(device: PreviewSupport.device)
        .environmentObject(PreviewSupport.appModel)
}
