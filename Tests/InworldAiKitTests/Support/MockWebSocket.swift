import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
@testable import InworldAiKit

actor MockWebSocketConnection: WebSocketConnection {
    private var sentTexts: [String] = []
    private var receives: [Result<String, Error>]
    private(set) var isClosed = false

    init(receives: [Result<String, Error>] = []) {
        self.receives = receives
    }

    func send(text: String) async throws {
        sentTexts.append(text)
    }

    func receiveText() async throws -> String {
        guard !receives.isEmpty else {
            throw URLError(.cannotParseResponse)
        }

        switch receives.removeFirst() {
        case .success(let value):
            return value
        case .failure(let error):
            throw error
        }
    }

    func close() async {
        isClosed = true
    }

    func allSentTexts() -> [String] {
        sentTexts
    }

    func closed() -> Bool {
        isClosed
    }
}

actor MockWebSocketClientFactory: WebSocketClientFactory {
    private(set) var capturedRequest: URLRequest?
    private let connection: any WebSocketConnection

    init(connection: any WebSocketConnection) {
        self.connection = connection
    }

    func connect(with request: URLRequest) async throws -> any WebSocketConnection {
        capturedRequest = request
        return connection
    }

    func request() -> URLRequest? {
        capturedRequest
    }
}
