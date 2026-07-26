import Foundation

enum AppScreen: Equatable {
    case welcome
    case discovery
    case connecting(TVDevice)
    case pairing(TVDevice)
    case remote(TVDevice)
}

enum TVConnectionStatus: Equatable {
    case disconnected
    case connecting
    case pairing
    case connected

    var label: String {
        switch self {
        case .disconnected:
            return "Disconnected"
        case .connecting:
            return "Connecting"
        case .pairing:
            return "Pairing"
        case .connected:
            return "Connected"
        }
    }
}

enum DiscoveryState: Equatable {
    case idle
    case searching
    case failed(String)
}
