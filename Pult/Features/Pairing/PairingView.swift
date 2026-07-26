import SwiftUI

struct PairingView: View {
    @EnvironmentObject private var model: AppModel
    @FocusState private var codeIsFocused: Bool

    let device: TVDevice

    var body: some View {
        ZStack {
            PultBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 30) {
                    Button {
                        model.beginDiscovery()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.headline)
                            .frame(width: 42, height: 42)
                            .background(.thinMaterial)
                            .clipShape(Circle())
                    }
                    .buttonStyle(PultPressStyle())

                    VStack(alignment: .leading, spacing: 12) {
                        Text("PAIR ONCE")
                            .font(.caption.weight(.bold))
                            .tracking(2)
                            .foregroundStyle(PultTheme.accent)

                        Text("Check your TV")
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .tracking(-1.2)

                        Text("Enter the six-character code shown on \(device.name).")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }

                    PairingCodeField(
                        code: $model.pairingCode,
                        isFocused: $codeIsFocused
                    )

                    if let error = model.pairingError {
                        Label(error, systemImage: "exclamationmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(PultTheme.accent)
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(PultTheme.accent.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }

                    Button {
                        Haptics.select()
                        model.submitPairingCode()
                    } label: {
                        HStack {
                            Text("Pair TV")
                                .font(.headline)
                            Spacer()
                            Image(systemName: "link")
                        }
                        .foregroundStyle(Color(uiColor: .systemBackground))
                        .padding(.horizontal, 20)
                        .frame(height: 58)
                        .background(
                            model.pairingCode.count == 6
                                ? Color.primary
                                : Color.secondary.opacity(0.4)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                    .disabled(model.pairingCode.count != 6)
                    .buttonStyle(PultPressStyle())

                    if model.pairingError != nil {
                        Button("Start pairing again") {
                            model.retryPairing()
                        }
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                    }

                    Text("The code confirms that you can see this TV. Pult remembers the pairing on this iPhone.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineSpacing(3)
                }
                .padding(20)
            }
        }
        .onAppear {
            codeIsFocused = true
        }
    }
}

private struct PairingCodeField: View {
    @Binding var code: String
    let isFocused: FocusState<Bool>.Binding

    var body: some View {
        ZStack {
            HStack(spacing: 8) {
                ForEach(0..<6, id: \.self) { index in
                    Text(character(at: index))
                        .font(.title2.monospaced().weight(.bold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 60)
                        .background(.thinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(
                                    index == code.count
                                        ? PultTheme.accent
                                        : Color.primary.opacity(0.06),
                                    lineWidth: index == code.count ? 2 : 1
                                )
                        }
                }
            }

            TextField("", text: $code)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .keyboardType(.asciiCapable)
                .focused(isFocused)
                .opacity(0.01)
                .onChange(of: code) { _, newValue in
                    let filtered = newValue
                        .uppercased()
                        .filter { "0123456789ABCDEF".contains($0) }
                    code = String(filtered.prefix(6))
                }
                .onSubmit {
                    isFocused.wrappedValue = false
                }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            isFocused.wrappedValue = true
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Pairing code")
        .accessibilityValue(code)
    }

    private func character(at index: Int) -> String {
        guard index < code.count else {
            return ""
        }
        let codeIndex = code.index(code.startIndex, offsetBy: index)
        return String(code[codeIndex])
    }
}

#Preview {
    PairingView(device: PreviewSupport.device)
        .environmentObject(PreviewSupport.appModel)
}
