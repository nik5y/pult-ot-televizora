import SwiftUI
import UIKit

struct DiscoveryView: View {
    @EnvironmentObject private var model: AppModel
    @State private var showsManualEntry = false

    var body: some View {
        ZStack {
            PultBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header

                    RadarView(isSearching: model.discoveryState == .searching)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)

                    deviceList

                    Button {
                        showsManualEntry = true
                    } label: {
                        Label("Enter address manually", systemImage: "keyboard")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(.thinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .buttonStyle(PultPressStyle())

                    Text("Your iPhone and TV must be on the same Wi-Fi network. Pult will ask for Local Network access the first time it scans.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineSpacing(3)
                        .padding(.horizontal, 4)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 18)
            }
        }
        .sheet(isPresented: $showsManualEntry) {
            ManualAddressView()
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("SETUP")
                .font(.caption.weight(.bold))
                .tracking(2)
                .foregroundStyle(PultTheme.accent)

            Text("Find your TV")
                .font(.system(size: 38, weight: .bold, design: .rounded))
                .tracking(-1.2)

            Text("Compatible Android and Google TVs appear automatically.")
                .font(.body)
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var deviceList: some View {
        if model.discoveredDevices.isEmpty {
            VStack(spacing: 10) {
                if case .failed(let message) = model.discoveryState {
                    Image(systemName: "wifi.exclamationmark")
                        .font(.title2)
                        .foregroundStyle(PultTheme.accent)

                    Text(message)
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)

                    HStack {
                        Button("Try again") {
                            model.beginDiscovery()
                        }
                        .buttonStyle(.borderedProminent)

                        Button("Open Settings") {
                            guard let url = URL(string: UIApplication.openSettingsURLString) else {
                                return
                            }
                            UIApplication.shared.open(url)
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding(.top, 4)
                } else {
                    Text("Looking for nearby TVs...")
                        .font(.headline)

                    Text("This usually takes just a few seconds.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(24)
            .pultCard()
        } else {
            VStack(spacing: 10) {
                ForEach(model.discoveredDevices) { device in
                    Button {
                        Haptics.select()
                        model.connect(to: device)
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: "tv.fill")
                                .font(.title3)
                                .foregroundStyle(PultTheme.accent)
                                .frame(width: 42, height: 42)
                                .background(PultTheme.accent.opacity(0.12))
                                .clipShape(Circle())

                            VStack(alignment: .leading, spacing: 3) {
                                Text(device.name)
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                Text("Android / Google TV")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(14)
                        .background(.thinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    }
                    .buttonStyle(PultPressStyle(scale: 0.98))
                }
            }
        }
    }
}

private struct RadarView: View {
    let isSearching: Bool
    @State private var pulses = false

    var body: some View {
        ZStack {
            ForEach(0..<3) { index in
                Circle()
                    .stroke(PultTheme.accent.opacity(0.22), lineWidth: 1.5)
                    .frame(width: 72, height: 72)
                    .scaleEffect(pulses ? 1.15 + Double(index) * 0.36 : 0.72)
                    .opacity(pulses ? 0.05 : 0.65)
                    .animation(
                        .easeOut(duration: 2)
                            .repeatForever(autoreverses: false)
                            .delay(Double(index) * 0.34),
                        value: pulses
                    )
            }

            Image(systemName: "tv.and.hifispeaker.fill")
                .font(.system(size: 34, weight: .medium))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(PultTheme.accent)
                .frame(width: 86, height: 86)
                .background(.regularMaterial)
                .clipShape(Circle())
                .shadow(color: PultTheme.accent.opacity(0.16), radius: 24)
        }
        .frame(height: 180)
        .onAppear {
            pulses = isSearching
        }
        .onChange(of: isSearching) { _, value in
            pulses = value
        }
    }
}

private struct ManualAddressView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    @State private var host = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                Text("Use this if your router blocks automatic discovery. You can find the address in your TV's network settings.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                TextField("192.168.1.42", text: $host)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .keyboardType(.numbersAndPunctuation)
                    .font(.title3.monospaced())
                    .padding(16)
                    .background(PultTheme.raised)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .focused($isFocused)
                    .submitLabel(.connect)
                    .onSubmit(connect)

                Spacer()

                Button(action: connect) {
                    Text("Connect")
                        .font(.headline)
                        .foregroundStyle(Color(uiColor: .systemBackground))
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(Color.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(PultPressStyle())
            }
            .padding(20)
            .navigationTitle("TV address")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                isFocused = true
            }
        }
    }

    private func connect() {
        guard !host.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        dismiss()
        model.connectManually(host: host)
    }
}

#Preview {
    DiscoveryView()
        .environmentObject(PreviewSupport.appModel)
}
