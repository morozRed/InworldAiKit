import Foundation

public struct VoiceService: Sendable {
    private let executor: InworldRequestExecutor

    init(executor: InworldRequestExecutor) {
        self.executor = executor
    }

    public func listVoices(pageSize: Int? = nil, pageToken: String? = nil) async throws -> ListVoicesResponse {
        var queryItems: [URLQueryItem] = []
        if let pageSize {
            queryItems.append(URLQueryItem(name: "pageSize", value: String(pageSize)))
        }
        if let pageToken {
            queryItems.append(URLQueryItem(name: "pageToken", value: pageToken))
        }

        return try await executor.send(
            path: "/voices/v1/voices",
            method: .get,
            queryItems: queryItems
        )
    }

    public func getVoice(id: String) async throws -> Voice {
        try await executor.send(
            path: "/voices/v1/voices/\(id)",
            method: .get
        )
    }
}
