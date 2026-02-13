import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public struct TTSService: Sendable {
    private let executor: InworldRequestExecutor
    private let requestBuilder: RequestBuilder
    private let webSocketClientFactory: any WebSocketClientFactory

    init(
        executor: InworldRequestExecutor,
        requestBuilder: RequestBuilder,
        webSocketClientFactory: any WebSocketClientFactory
    ) {
        self.executor = executor
        self.requestBuilder = requestBuilder
        self.webSocketClientFactory = webSocketClientFactory
    }

    public func synthesizeSpeech(_ request: TTSSynthesizeSpeechRequest) async throws -> TTSSynthesizeSpeechResponse {
        try await executor.send(
            path: "/tts/v1/voice",
            method: .post,
            body: request
        )
    }

    public func openWebSocketSession(path: String = "/tts/v1/voice:streamBidirectional") async throws -> TTSWebSocketSession {
        let webSocketURL = try makeWebSocketURL(path: path)
        var request = try requestBuilder.build(path: path, method: .get)
        request.url = webSocketURL
        request.httpMethod = "GET"

        let connection = try await webSocketClientFactory.connect(with: request)
        return TTSWebSocketSession(connection: connection)
    }

    private func makeWebSocketURL(path: String) throws -> URL {
        let normalizedPath = path.hasPrefix("/") ? path : "/\(path)"
        guard
            var components = URLComponents(url: requestBuilder.baseURL, resolvingAgainstBaseURL: false)
        else {
            throw InworldError(
                kind: .requestBuildFailed,
                httpStatus: nil,
                code: nil,
                message: "Failed to create WebSocket URL components.",
                requestID: nil,
                underlyingError: nil
            )
        }

        components.scheme = (components.scheme == "http") ? "ws" : "wss"
        components.path = normalizedPath

        guard let url = components.url else {
            throw InworldError(
                kind: .requestBuildFailed,
                httpStatus: nil,
                code: nil,
                message: "Failed to build WebSocket URL.",
                requestID: nil,
                underlyingError: nil
            )
        }

        return url
    }
}
