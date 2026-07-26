import SwiftUI

struct RootView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        ZStack {
            switch model.screen {
            case .welcome:
                WelcomeView()
            case .discovery:
                DiscoveryView()
            case .connecting(let device):
                ConnectingView(device: device)
            case .pairing(let device):
                PairingView(device: device)
            case .remote(let device):
                RemoteView(device: device)
            }

            if let message = model.toastMessage {
                ToastView(message: message)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(10)
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.86), value: model.screen)
        .animation(.spring(response: 0.35, dampingFraction: 0.9), value: model.toastMessage)
        .onAppear {
            model.start()
        }
    }
}

#Preview {
    RootView()
        .environmentObject(PreviewSupport.appModel)
}
