import XCTest
@testable import Pult

final class TVDeviceStoreTests: XCTestCase {
    func testRoundTripsDevice() {
        let suiteName = "TVDeviceStoreTests"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        let store = TVDeviceStore(defaults: defaults)
        let device = TVDevice(
            name: "Living Room",
            host: "192.168.1.40",
            source: .manual
        )

        store.save(device)

        XCTAssertEqual(store.savedDevice, device)
        defaults.removePersistentDomain(forName: suiteName)
    }

    func testClearRemovesDevice() {
        let suiteName = "TVDeviceStoreClearTests"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        let store = TVDeviceStore(defaults: defaults)
        let device = TVDevice(
            name: "Living Room",
            host: "192.168.1.40",
            source: .manual
        )

        store.save(device)
        store.clear()

        XCTAssertNil(store.savedDevice)
        defaults.removePersistentDomain(forName: suiteName)
    }
}
