import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public protocol WebSocketConnection: Sendable {
    func send(text: String) async throws
    func receiveText() async throws -> String
    func close() async
}

public protocol WebSocketClientFactory: Sendable {
    func connect(with request: URLRequest) async throws -> any WebSocketConnection
}

public struct URLSessionWebSocketClientFactory: WebSocketClientFactory, Sendable {
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func connect(with request: URLRequest) async throws -> any WebSocketConnection {
        let task = session.webSocketTask(with: request)
        task.resume()
        return URLSessionWebSocketConnection(task: task)
    }
}

private actor URLSessionWebSocketConnection: WebSocketConnection {
    private let task: URLSessionWebSocketTask

    init(task: URLSessionWebSocketTask) {
        self.task = task
    }

    func send(text: String) async throws {
        try await task.send(.string(text))
    }

    func receiveText() async throws -> String {
        let message = try await task.receive()
        switch message {
        case .string(let text):
            return text
        case .data:
            throw InworldError(
                kind: .invalidResponse,
                httpStatus: nil,
                code: nil,
                message: "Received binary frame when text frame was expected.",
                requestID: nil,
                underlyingError: nil
            )
        @unknown default:
            throw InworldError(
                kind: .invalidResponse,
                httpStatus: nil,
                code: nil,
                message: "Received unknown WebSocket frame type.",
                requestID: nil,
                underlyingError: nil
            )
        }
    }

    func close() async {
        task.cancel(with: .goingAway, reason: nil)
    }
}
