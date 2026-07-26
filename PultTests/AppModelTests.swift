import XCTest
@testable import Pult

final class AppModelTests: XCTestCase {
    private var defaults: UserDefaults!
    private var driver: DriverSpy!
    private var discovery: DiscoverySpy!
    private var store: StoreSpy!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: "AppModelTests")
        defaults.removePersistentDomain(forName: "AppModelTests")
        driver = DriverSpy()
        discovery = DiscoverySpy()
        store = StoreSpy()
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: "AppModelTests")
        defaults = nil
        driver = nil
        discovery = nil
        store = nil
        super.tearDown()
    }

    @MainActor
    func testCompletingWelcomeStartsDiscovery() {
        let model = makeModel()

        XCTAssertEqual(model.screen, .welcome)

        model.completeWelcome()

        XCTAssertEqual(model.screen, .discovery)
        XCTAssertEqual(discovery.startCount, 1)
        XCTAssertTrue(defaults.bool(forKey: "completed-welcome"))
    }

    @MainActor
    func testSelectingDeviceStartsPairingCapableConnection() {
        let model = makeModel()
        let device = TVDevice(
            name: "TCL TV",
            host: "tcl-tv.local.",
            source: .discovered
        )

        model.connect(to: device)

        XCTAssertEqual(model.screen, .connecting(device))
        XCTAssertEqual(model.connectionStatus, .connecting)
        XCTAssertEqual(driver.connectedDevice, device)
        XCTAssertEqual(driver.pairingIfNeeded, true)
    }

    @MainActor
    func testPairingEventShowsCodeScreen() async {
        let model = makeModel()
        let device = TVDevice(
            name: "TCL TV",
            host: "tcl-tv.local.",
            source: .discovered
        )
        model.connect(to: device)

        driver.eventHandler?(.awaitingPairingCode)
        await Task.yield()

        XCTAssertEqual(model.screen, .pairing(device))
        XCTAssertEqual(model.connectionStatus, .pairing)
    }

    @MainActor
    func testConnectedDeviceIsSavedAndShowsRemote() async {
        let model = makeModel()
        let device = TVDevice(
            name: "TCL TV",
            host: "tcl-tv.local.",
            source: .discovered
        )
        model.connect(to: device)

        driver.eventHandler?(.connected(model: "TCL TV"))
        await Task.yield()

        XCTAssertEqual(model.screen, .remote(device))
        XCTAssertEqual(model.connectionStatus, .connected)
        XCTAssertEqual(store.savedDevice, device)
    }

    @MainActor
    private func makeModel() -> AppModel {
        AppModel(
            driver: driver,
            discovery: discovery,
            store: store,
            defaults: defaults
        )
    }
}

private final class DriverSpy: TVDriving {
    var eventHandler: ((TVDriverEvent) -> Void)?
    var connectedDevice: TVDevice?
    var pairingIfNeeded: Bool?
    var sentCommands: [RemoteCommand] = []

    func connect(to device: TVDevice, pairingIfNeeded: Bool) {
        connectedDevice = device
        self.pairingIfNeeded = pairingIfNeeded
    }

    func submitPairingCode(_ code: String) {}

    func send(_ command: RemoteCommand) {
        sentCommands.append(command)
    }

    func disconnect() {}
}

private final class DiscoverySpy: TVDiscovering {
    var devicesChanged: (([TVDevice]) -> Void)?
    var stateChanged: ((DiscoveryState) -> Void)?
    var startCount = 0

    func start() {
        startCount += 1
    }

    func stop() {}
}

private final class StoreSpy: TVStoring {
    var savedDevice: TVDevice?

    func save(_ device: TVDevice) {
        savedDevice = device
    }

    func clear() {
        savedDevice = nil
    }
}
