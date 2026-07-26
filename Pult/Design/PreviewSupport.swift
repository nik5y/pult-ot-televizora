import Foundation

@MainActor
enum PreviewSupport {
    static let device = TVDevice(
        name: "Living Room TV",
        host: "living-room.local.",
        source: .discovered
    )

    static var appModel: AppModel {
        let defaults = UserDefaults(suiteName: "PultPreview")!
        defaults.removePersistentDomain(forName: "PultPreview")
        defaults.set(true, forKey: "completed-welcome")

        return AppModel(
            driver: PreviewTVDriver(),
            discovery: PreviewDiscoveryService(),
            store: PreviewTVStore(),
            defaults: defaults
        )
    }
}

private final class PreviewTVDriver: TVDriving {
    var eventHandler: ((TVDriverEvent) -> Void)?

    func connect(to device: TVDevice, pairingIfNeeded: Bool) {
        eventHandler?(.connected(model: device.name))
    }

    func submitPairingCode(_ code: String) {}
    func send(_ command: RemoteCommand) {}
    func disconnect() {}
}

private final class PreviewDiscoveryService: TVDiscovering {
    var devicesChanged: (([TVDevice]) -> Void)?
    var stateChanged: ((DiscoveryState) -> Void)?

    func start() {
        stateChanged?(.searching)
        devicesChanged?([PreviewSupport.device])
    }

    func stop() {}
}

private struct PreviewTVStore: TVStoring {
    var savedDevice: TVDevice? {
        PreviewSupport.device
    }

    func save(_ device: TVDevice) {}
    func clear() {}
}
