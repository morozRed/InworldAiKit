import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import Testing
@testable import InworldAiKit

@Test func mapsUnauthorizedWithParsedPayload() throws {
    let payload = try JSONSerialization.data(withJSONObject: [
        "error": [
            "code": "AUTH_INVALID",
            "message": "Invalid API key"
        ]
    ])

    let response = HTTPURLResponse(
        url: URL(string: "https://api.inworld.ai")!,
        statusCode: 401,
        httpVersion: nil,
        headerFields: ["x-request-id": "req_123"]
    )!

    let mapped = InworldErrorMapper.map(response: response, data: payload, transportError: nil)

    #expect(mapped.kind == .unauthorized)
    #expect(mapped.httpStatus == 401)
    #expect(mapped.code == "AUTH_INVALID")
    #expect(mapped.message == "Invalid API key")
    #expect(mapped.requestID == "req_123")
}

@Test func mapsRateLimited() {
    let response = HTTPURLResponse(
        url: URL(string: "https://api.inworld.ai")!,
        statusCode: 429,
        httpVersion: nil,
        headerFields: nil
    )!

    let mapped = InworldErrorMapper.map(response: response, data: nil, transportError: nil)

    #expect(mapped.kind == .rateLimited)
    #expect(mapped.httpStatus == 429)
}

@Test func mapsURLErrorAsNetworkError() {
    let mapped = InworldErrorMapper.map(response: nil, data: nil, transportError: URLError(.cannotFindHost))

    #expect(mapped.kind == .network)
    #expect(mapped.httpStatus == nil)
}
