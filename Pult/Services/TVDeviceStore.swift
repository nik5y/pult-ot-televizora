import Foundation

struct TVDeviceStore: TVStoring {
    private let defaults: UserDefaults
    private let key = "saved-tv-device"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var savedDevice: TVDevice? {
        guard let data = defaults.data(forKey: key) else {
            return nil
        }

        return try? JSONDecoder().decode(TVDevice.self, from: data)
    }

    func save(_ device: TVDevice) {
        guard let data = try? JSONEncoder().encode(device) else {
            return
        }

        defaults.set(data, forKey: key)
    }

    func clear() {
        defaults.removeObject(forKey: key)
    }
}
