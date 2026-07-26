import Foundation

final class AndroidTVDiscoveryService: NSObject, TVDiscovering {
    var devicesChanged: (([TVDevice]) -> Void)?
    var stateChanged: ((DiscoveryState) -> Void)?

    private var browser: NetServiceBrowser?
    private var services: [String: NetService] = [:]
    private var devices: [String: TVDevice] = [:]

    func start() {
        stop()
        devices.removeAll()
        devicesChanged?([])
        stateChanged?(.searching)

        let browser = NetServiceBrowser()
        browser.delegate = self
        self.browser = browser
        browser.searchForServices(
            ofType: "_androidtvremote2._tcp.",
            inDomain: "local."
        )
    }

    func stop() {
        browser?.stop()
        browser?.delegate = nil
        browser = nil

        services.values.forEach {
            $0.stop()
            $0.delegate = nil
        }
        services.removeAll()
    }

    private func key(for service: NetService) -> String {
        "\(service.name)|\(service.type)|\(service.domain)"
    }

    private func publishDevices() {
        let sortedDevices = devices.values.sorted {
            $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
        devicesChanged?(sortedDevices)
    }
}

extension AndroidTVDiscoveryService: NetServiceBrowserDelegate {
    func netServiceBrowser(
        _ browser: NetServiceBrowser,
        didFind service: NetService,
        moreComing: Bool
    ) {
        let serviceKey = key(for: service)
        services[serviceKey] = service
        service.delegate = self
        service.resolve(withTimeout: 8)
    }

    func netServiceBrowser(
        _ browser: NetServiceBrowser,
        didRemove service: NetService,
        moreComing: Bool
    ) {
        let serviceKey = key(for: service)
        services.removeValue(forKey: serviceKey)
        devices.removeValue(forKey: serviceKey)

        if !moreComing {
            publishDevices()
        }
    }

    func netServiceBrowser(
        _ browser: NetServiceBrowser,
        didNotSearch errorDict: [String: NSNumber]
    ) {
        stateChanged?(
            .failed("Pult could not browse your local network. Check Local Network access in Settings.")
        )
    }
}

extension AndroidTVDiscoveryService: NetServiceDelegate {
    func netServiceDidResolveAddress(_ sender: NetService) {
        let serviceKey = key(for: sender)
        guard let host = sender.hostName, !host.isEmpty else {
            return
        }

        devices[serviceKey] = TVDevice(
            id: serviceKey,
            name: sender.name,
            host: host,
            source: .discovered
        )
        publishDevices()
    }

    func netService(
        _ sender: NetService,
        didNotResolve errorDict: [String: NSNumber]
    ) {
        services.removeValue(forKey: key(for: sender))
    }
}
