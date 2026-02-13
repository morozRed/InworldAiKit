import Foundation

public struct ListVoicesResponse: Codable, Sendable {
    public let voices: [Voice]
    public let nextPageToken: String?

    public init(voices: [Voice], nextPageToken: String?) {
        self.voices = voices
        self.nextPageToken = nextPageToken
    }
}

public struct Voice: Codable, Sendable {
    public let id: String
    public let name: String
    public let languageCode: String?
    public let labels: [String: String]?

    public init(
        id: String,
        name: String,
        languageCode: String? = nil,
        labels: [String: String]? = nil
    ) {
        self.id = id
        self.name = name
        self.languageCode = languageCode
        self.labels = labels
    }
}
