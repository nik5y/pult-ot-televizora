import Foundation

struct TVDevice: Codable, Hashable, Identifiable {
    enum Source: String, Codable {
        case discovered
        case manual
    }

    let id: String
    let name: String
    let host: String
    let source: Source

    init(
        id: String? = nil,
        name: String,
        host: String,
        source: Source
    ) {
        self.id = id ?? "\(name)|\(host)"
        self.name = name
        self.host = host
        self.source = source
    }
}
