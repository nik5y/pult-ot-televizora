import Foundation

enum TVDriverEvent {
    case connecting
    case pairingStarted
    case awaitingPairingCode
    case connected(model: String?)
    case connectionFailed(String)
    case pairingFailed(String)
    case disconnected(String)
}

protocol TVDriving: AnyObject {
    var eventHandler: ((TVDriverEvent) -> Void)? { get set }

    func connect(to device: TVDevice, pairingIfNeeded: Bool)
    func submitPairingCode(_ code: String)
    func send(_ command: RemoteCommand)
    func disconnect()
}

protocol TVDiscovering: AnyObject {
    var devicesChanged: (([TVDevice]) -> Void)? { get set }
    var stateChanged: ((DiscoveryState) -> Void)? { get set }

    func start()
    func stop()
}

protocol TVStoring {
    var savedDevice: TVDevice? { get }

    func save(_ device: TVDevice)
    func clear()
}
