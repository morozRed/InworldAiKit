import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import Testing
@testable import InworldAiKit

@Test func websocketSessionSendsExpectedCommandPayloads() async throws {
    let connection = MockWebSocketConnection()
    let session = TTSWebSocketSession(connection: connection)

    try await session.createContext(.init(model: "inworld-tts", voice: "voice_1"), contextId: "ctx1")
    try await session.sendText("hello", contextId: "ctx1", flush: true)
    try await session.flushContext(contextId: "ctx1")
    try await session.closeContext(contextId: "ctx1")

    let sentTexts = await connection.allSentTexts()
    #expect(sentTexts.count == 4)

    let create = try #require(try JSONSerialization.jsonObject(with: Data(sentTexts[0].utf8)) as? [String: Any])
    #expect(create["context_id"] as? String == "ctx1")
    #expect(create["create"] as? [String: Any] != nil)

    let sendText = try #require(try JSONSerialization.jsonObject(with: Data(sentTexts[1].utf8)) as? [String: Any])
    let sendTextPayload = try #require(sendText["send_text"] as? [String: Any])
    #expect(sendTextPayload["text"] as? String == "hello")
    #expect(sendTextPayload["flush_context"] as? [String: Any] != nil)

    let flush = try #require(try JSONSerialization.jsonObject(with: Data(sentTexts[2].utf8)) as? [String: Any])
    #expect(flush["flush_context"] as? [String: Any] != nil)

    let close = try #require(try JSONSerialization.jsonObject(with: Data(sentTexts[3].utf8)) as? [String: Any])
    #expect(close["close_context"] as? [String: Any] != nil)
}

@Test func websocketSessionParsesIncomingEvents() async throws {
    let messages: [Result<String, Error>] = [
        .success("{\"result\":{\"context_created\":{\"context_id\":\"ctx1\"}}}"),
        .success("{\"result\":{\"context_id\":\"ctx1\",\"audio_chunk\":{\"audio_content\":\"YXVkaW8=\"}}}"),
        .success("{\"result\":{\"context_id\":\"ctx1\",\"flush_completed\":{}}}"),
        .failure(URLError(.cannotParseResponse))
    ]

    let connection = MockWebSocketConnection(receives: messages)
    let session = TTSWebSocketSession(connection: connection)

    let stream = await session.events()
    var iterator = stream.makeAsyncIterator()

    let first = try await iterator.next()
    let second = try await iterator.next()
    let third = try await iterator.next()

    #expect(first == .contextCreated(.init(contextId: "ctx1")))
    #expect(second == .audioChunk(.init(audioContent: "YXVkaW8=")))
    #expect(third == .flushCompleted(contextId: "ctx1"))
}

@Test func websocketSessionCloseClosesUnderlyingConnection() async {
    let connection = MockWebSocketConnection()
    let session = TTSWebSocketSession(connection: connection)

    await session.close()

    #expect(await connection.closed())
}
