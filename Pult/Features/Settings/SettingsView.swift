import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss

    let device: TVDevice

    var body: some View {
        NavigationStack {
            List {
                Section("Connected TV") {
                    LabeledContent {
                        Text(device.name)
                    } label: {
                        Label("Device", systemImage: "tv")
                    }

                    LabeledContent {
                        Text(model.connectionStatus.label)
                            .foregroundStyle(
                                model.connectionStatus == .connected
                                    ? Color.green
                                    : PultTheme.accent
                            )
                    } label: {
                        Label("Status", systemImage: "dot.radiowaves.left.and.right")
                    }

                    Button {
                        dismiss()
                        model.reconnect()
                    } label: {
                        Label("Reconnect", systemImage: "arrow.clockwise")
                    }
                }

                Section("Privacy") {
                    Label {
                        Text("Pult works on your local Wi-Fi. It uses no account, analytics, or cloud service.")
                    } icon: {
                        Image(systemName: "hand.raised.fill")
                            .foregroundStyle(PultTheme.accent)
                    }
                }

                Section("Setup") {
                    Button {
                        dismiss()
                        model.beginDiscovery()
                    } label: {
                        Label("Choose another TV", systemImage: "tv.badge.wifi")
                    }

                    Button {
                        dismiss()
                        model.showWelcomeAgain()
                    } label: {
                        Label("Show welcome guide", systemImage: "sparkles")
                    }

                    Button(role: .destructive) {
                        dismiss()
                        model.forgetTV()
                    } label: {
                        Label("Forget this TV", systemImage: "trash")
                    }
                }

                Section {
                    HStack {
                        Text("Pult")
                        Spacer()
                        Text(versionText)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private var versionText: String {
        let version = Bundle.main.object(
            forInfoDictionaryKey: "CFBundleShortVersionString"
        ) as? String ?? "0.1.0"
        let build = Bundle.main.object(
            forInfoDictionaryKey: "CFBundleVersion"
        ) as? String ?? "1"
        return "\(version) (\(build))"
    }
}

#Preview {
    SettingsView(device: PreviewSupport.device)
        .environmentObject(PreviewSupport.appModel)
}
