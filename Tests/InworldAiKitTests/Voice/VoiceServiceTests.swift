import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import Testing
@testable import InworldAiKit

@Test func listVoicesSendsExpectedQueryAndDecodesResponse() async throws {
    let payload = try JSONSerialization.data(withJSONObject: [
        "voices": [
            [
                "id": "voice_1",
                "name": "Agent Voice",
                "language_code": "en-US",
                "labels": ["gender": "female"]
            ]
        ],
        "next_page_token": "token_2"
    ])

    let mockHTTPClient = MockHTTPClient(outcomes: [
        .success(makeHTTPResponse(statusCode: 200, body: payload))
    ])

    let client = InworldClient(
        configuration: InworldConfiguration(authProvider: BasicAuthProvider(base64Credentials: "abc123")),
        httpClient: mockHTTPClient
    )

    let response = try await client.voice.listVoices(pageSize: 25, pageToken: "start")

    #expect(response.voices.count == 1)
    #expect(response.voices.first?.id == "voice_1")
    #expect(response.voices.first?.languageCode == "en-US")
    #expect(response.nextPageToken == "token_2")

    let capturedRequest = try #require(await mockHTTPClient.firstRequest())
    #expect(capturedRequest.httpMethod == "GET")
    #expect(capturedRequest.value(forHTTPHeaderField: "Authorization") == "Basic abc123")
    #expect(capturedRequest.url?.path == "/voices/v1/voices")

    let queryItems = URLComponents(url: try #require(capturedRequest.url), resolvingAgainstBaseURL: false)?.queryItems ?? []
    #expect(queryItems.contains(where: { $0.name == "pageSize" && $0.value == "25" }))
    #expect(queryItems.contains(where: { $0.name == "pageToken" && $0.value == "start" }))
}

@Test func getVoiceSendsExpectedPathAndDecodesResponse() async throws {
    let payload = try JSONSerialization.data(withJSONObject: [
        "id": "voice_123",
        "name": "Narrator",
        "language_code": "en-US"
    ])

    let mockHTTPClient = MockHTTPClient(outcomes: [
        .success(makeHTTPResponse(statusCode: 200, body: payload))
    ])

    let client = InworldClient(
        configuration: InworldConfiguration(authProvider: BearerAuthProvider(token: "jwt")),
        httpClient: mockHTTPClient
    )

    let voice = try await client.voice.getVoice(id: "voice_123")

    #expect(voice.id == "voice_123")
    #expect(voice.name == "Narrator")
    #expect(voice.languageCode == "en-US")

    let capturedRequest = try #require(await mockHTTPClient.firstRequest())
    #expect(capturedRequest.url?.path == "/voices/v1/voices/voice_123")
    #expect(capturedRequest.httpMethod == "GET")
}
