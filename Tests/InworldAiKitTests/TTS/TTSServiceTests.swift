import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import Testing
@testable import InworldAiKit

@Test func synthesizeSpeechSendsExpectedRequestAndDecodesResponse() async throws {
    let payload = try JSONSerialization.data(withJSONObject: [
        "audio_content": Data("audio".utf8).base64EncodedString()
    ])

    let mockHTTPClient = MockHTTPClient(outcomes: [
        .success(makeHTTPResponse(statusCode: 200, body: payload))
    ])

    let client = InworldClient(
        configuration: InworldConfiguration(authProvider: BearerAuthProvider(token: "jwt")),
        httpClient: mockHTTPClient
    )

    let response = try await client.tts.synthesizeSpeech(
        TTSSynthesizeSpeechRequest(
            text: "hello",
            voiceID: "voice_123",
            model: "inworld-tts",
            audioConfig: TTSAudioConfig(audioEncoding: "MP3", sampleRateHertz: 44100, speakingRate: 1.0)
        )
    )

    #expect(response.decodedAudioData == Data("audio".utf8))

    let request = try #require(await mockHTTPClient.firstRequest())
    #expect(request.url?.path == "/tts/v1/voice")
    #expect(request.httpMethod == "POST")
    #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer jwt")

    let body = try #require(request.httpBody)
    let object = try #require(try JSONSerialization.jsonObject(with: body) as? [String: Any])
    #expect(object["text"] as? String == "hello")
    #expect(object["voice_id"] as? String == "voice_123")
    #expect(object["model"] as? String == "inworld-tts")

    let audioConfig = try #require(object["audio_config"] as? [String: Any])
    #expect(audioConfig["audio_encoding"] as? String == "MP3")
    #expect(audioConfig["sample_rate_hertz"] as? Int == 44100)
}

@Test func openWebSocketSessionBuildsWSSRequestWithAuthHeader() async throws {
    let connection = MockWebSocketConnection()
    let wsFactory = MockWebSocketClientFactory(connection: connection)

    let client = InworldClient(
        configuration: InworldConfiguration(authProvider: BasicAuthProvider(base64Credentials: "abc123")),
        httpClient: MockHTTPClient(outcomes: []),
        webSocketClientFactory: wsFactory
    )

    _ = try await client.tts.openWebSocketSession()

    let request = try #require(await wsFactory.request())
    #expect(request.url?.absoluteString == "wss://api.inworld.ai/tts/v1/voice:streamBidirectional")
    #expect(request.value(forHTTPHeaderField: "Authorization") == "Basic abc123")
    #expect(request.httpMethod == "GET")
}
