import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public actor TTSWebSocketSession {
    private let connection: any WebSocketConnection
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(connection: any WebSocketConnection) {
        self.connection = connection

        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        self.encoder = encoder

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        self.decoder = decoder
    }

    public func createContext(_ request: TTSStreamCreateContextRequest, contextId: String? = nil) async throws {
        let message = TTSWebSocketOutboundMessage(
            create: request,
            sendText: nil,
            flushContext: nil,
            closeContext: nil,
            contextId: contextId
        )
        try await send(message)
    }

    public func sendText(_ text: String, contextId: String? = nil, flush: Bool = false) async throws {
        let sendText = TTSWebSocketSendText(text: text, flushContext: flush ? EmptyObject() : nil)
        let message = TTSWebSocketOutboundMessage(
            create: nil,
            sendText: sendText,
            flushContext: nil,
            closeContext: nil,
            contextId: contextId
        )
        try await send(message)
    }

    public func flushContext(contextId: String? = nil) async throws {
        let message = TTSWebSocketOutboundMessage(
            create: nil,
            sendText: nil,
            flushContext: EmptyObject(),
            closeContext: nil,
            contextId: contextId
        )
        try await send(message)
    }

    public func closeContext(contextId: String? = nil) async throws {
        let message = TTSWebSocketOutboundMessage(
            create: nil,
            sendText: nil,
            flushContext: nil,
            closeContext: EmptyObject(),
            contextId: contextId
        )
        try await send(message)
    }

    public func events() -> AsyncThrowingStream<TTSWebSocketEvent, Error> {
        AsyncThrowingStream { continuation in
            Task {
                do {
                    while true {
                        let rawText = try await connection.receiveText()
                        let event = try decodeEvent(from: rawText)
                        continuation.yield(event)
                    }
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }

    public func close() async {
        await connection.close()
    }

    private func send(_ message: TTSWebSocketOutboundMessage) async throws {
        let data = try encoder.encode(message)
        guard let text = String(data: data, encoding: .utf8) else {
            throw InworldError(
                kind: .requestBuildFailed,
                httpStatus: nil,
                code: nil,
                message: "Failed to encode WebSocket message.",
                requestID: nil,
                underlyingError: nil
            )
        }

        try await connection.send(text: text)
    }

    private func decodeEvent(from rawText: String) throws -> TTSWebSocketEvent {
        guard let data = rawText.data(using: .utf8) else {
            return .unknown(rawText: rawText)
        }

        guard let envelope = try? decoder.decode(TTSWebSocketInboundEnvelope.self, from: data) else {
            return .unknown(rawText: rawText)
        }

        if let contextCreated = envelope.result.contextCreated {
            return .contextCreated(contextCreated)
        }

        if let audioChunk = envelope.result.audioChunk {
            return .audioChunk(audioChunk)
        }

        if envelope.result.contextClosed != nil {
            return .contextClosed(contextId: envelope.result.contextId)
        }

        if envelope.result.flushCompleted != nil {
            return .flushCompleted(contextId: envelope.result.contextId)
        }

        if let status = envelope.result.status {
            return .status(status)
        }

        return .unknown(rawText: rawText)
    }
}

private struct EmptyObject: Codable, Sendable {}

private struct TTSWebSocketSendText: Codable, Sendable {
    let text: String
    let flushContext: EmptyObject?
}

private struct TTSWebSocketOutboundMessage: Codable, Sendable {
    let create: TTSStreamCreateContextRequest?
    let sendText: TTSWebSocketSendText?
    let flushContext: EmptyObject?
    let closeContext: EmptyObject?
    let contextId: String?

    enum CodingKeys: String, CodingKey {
        case create
        case sendText = "send_text"
        case flushContext = "flush_context"
        case closeContext = "close_context"
        case contextId = "context_id"
    }
}

private struct TTSWebSocketInboundEnvelope: Codable, Sendable {
    let result: TTSWebSocketInboundResult
}

private struct TTSWebSocketInboundResult: Codable, Sendable {
    let contextId: String?
    let contextCreated: TTSStreamContextCreated?
    let audioChunk: TTSSynthesizeSpeechResponse?
    let contextClosed: EmptyObject?
    let flushCompleted: EmptyObject?
    let status: TTSStreamStatus?
}
