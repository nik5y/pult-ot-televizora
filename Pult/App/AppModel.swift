import Foundation

@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var screen: AppScreen
    @Published private(set) var discoveredDevices: [TVDevice] = []
    @Published private(set) var discoveryState: DiscoveryState = .idle
    @Published private(set) var connectionStatus: TVConnectionStatus = .disconnected
    @Published private(set) var connectionError: String?
    @Published private(set) var pairingError: String?
    @Published var pairingCode = ""
    @Published private(set) var toastMessage: String?

    private let driver: TVDriving
    private let discovery: TVDiscovering
    private let store: TVStoring
    private let defaults: UserDefaults
    private let onboardingKey = "completed-welcome"

    private var activeDevice: TVDevice?
    private var hasStarted = false
    private var toastTask: Task<Void, Never>?

    static func live() -> AppModel {
        AppModel(
            driver: AndroidTVDriver(),
            discovery: AndroidTVDiscoveryService(),
            store: TVDeviceStore()
        )
    }

    init(
        driver: TVDriving,
        discovery: TVDiscovering,
        store: TVStoring,
        defaults: UserDefaults = .standard
    ) {
        self.driver = driver
        self.discovery = discovery
        self.store = store
        self.defaults = defaults
        screen = defaults.bool(forKey: onboardingKey) ? .discovery : .welcome

        driver.eventHandler = { [weak self] event in
            Task { @MainActor in
                self?.handleDriverEvent(event)
            }
        }

        discovery.devicesChanged = { [weak self] devices in
            Task { @MainActor in
                self?.discoveredDevices = devices
            }
        }

        discovery.stateChanged = { [weak self] state in
            Task { @MainActor in
                self?.discoveryState = state
            }
        }
    }

    func start() {
        guard !hasStarted else {
            return
        }
        hasStarted = true

        guard defaults.bool(forKey: onboardingKey) else {
            return
        }

        if let savedDevice = store.savedDevice {
            connect(to: savedDevice, pairingIfNeeded: false)
        } else {
            beginDiscovery()
        }
    }

    func completeWelcome() {
        defaults.set(true, forKey: onboardingKey)
        beginDiscovery()
    }

    func beginDiscovery() {
        driver.disconnect()
        activeDevice = nil
        connectionError = nil
        pairingError = nil
        pairingCode = ""
        connectionStatus = .disconnected
        screen = .discovery
        discovery.start()
    }

    func connect(to device: TVDevice, pairingIfNeeded: Bool = true) {
        discovery.stop()
        activeDevice = device
        connectionError = nil
        pairingError = nil
        pairingCode = ""
        connectionStatus = .connecting
        screen = .connecting(device)
        driver.connect(to: device, pairingIfNeeded: pairingIfNeeded)
    }

    func connectManually(host: String) {
        let trimmedHost = host.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedHost.isEmpty else {
            connectionError = "Enter your TV's IP address or local hostname."
            return
        }

        connect(
            to: TVDevice(
                name: "Android TV",
                host: trimmedHost,
                source: .manual
            )
        )
    }

    func submitPairingCode() {
        let code = pairingCode.uppercased()
        guard code.count == 6 else {
            pairingError = "Enter all six characters shown on your TV."
            return
        }

        pairingError = nil
        connectionStatus = .pairing
        driver.submitPairingCode(code)
    }

    func retryPairing() {
        guard let activeDevice else {
            beginDiscovery()
            return
        }

        connect(to: activeDevice, pairingIfNeeded: true)
    }

    func reconnect() {
        guard let device = activeDevice ?? store.savedDevice else {
            beginDiscovery()
            return
        }

        connect(to: device, pairingIfNeeded: false)
    }

    func send(_ command: RemoteCommand) {
        guard connectionStatus == .connected else {
            showToast("Reconnect to your TV first.")
            return
        }

        driver.send(command)
    }

    func forgetTV() {
        store.clear()
        beginDiscovery()
    }

    func showWelcomeAgain() {
        driver.disconnect()
        discovery.stop()
        defaults.set(false, forKey: onboardingKey)
        screen = .welcome
        connectionStatus = .disconnected
    }

    func sceneDidBecomeActive() {
        switch screen {
        case .remote(_) where connectionStatus != .connected:
            reconnect()
        case .discovery:
            discovery.start()
        default:
            break
        }
    }

    func dismissToast() {
        toastTask?.cancel()
        toastMessage = nil
    }

    private func handleDriverEvent(_ event: TVDriverEvent) {
        switch event {
        case .connecting:
            connectionStatus = .connecting

        case .pairingStarted:
            connectionStatus = .pairing

        case .awaitingPairingCode:
            guard let activeDevice else {
                return
            }
            connectionStatus = .pairing
            pairingCode = ""
            pairingError = nil
            screen = .pairing(activeDevice)

        case .connected(let model):
            guard var device = activeDevice else {
                return
            }

            if let model, !model.isEmpty, device.name == "Android TV" {
                device = TVDevice(
                    id: device.id,
                    name: model,
                    host: device.host,
                    source: device.source
                )
            }

            activeDevice = device
            store.save(device)
            connectionStatus = .connected
            connectionError = nil
            pairingError = nil
            screen = .remote(device)

        case .connectionFailed(let message):
            connectionStatus = .disconnected
            connectionError = message

        case .pairingFailed(let message):
            connectionStatus = .disconnected
            if case .pairing = screen {
                pairingError = message
            } else {
                connectionError = message
            }

        case .disconnected(let message):
            connectionStatus = .disconnected
            showToast(message)
        }
    }

    private func showToast(_ message: String) {
        toastTask?.cancel()
        toastMessage = message
        toastTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else {
                return
            }
            self?.toastMessage = nil
        }
    }
}
