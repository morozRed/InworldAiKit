import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import Testing
@testable import InworldAiKit

@Test func completeChatSendsExpectedRequestAndDecodesResponse() async throws {
    let responseBody = try JSONSerialization.data(withJSONObject: [
        "text": "Hello from model",
        "choices": [
            [
                "index": 0,
                "message": [
                    "role": "assistant",
                    "content": "Hello from model"
                ],
                "finish_reason": "stop"
            ]
        ],
        "usage": [
            "prompt_tokens": 5,
            "completion_tokens": 4,
            "total_tokens": 9
        ]
    ])

    let mockHTTPClient = MockHTTPClient(outcomes: [
        .success(makeHTTPResponse(statusCode: 200, body: responseBody))
    ])

    let config = InworldConfiguration(
        authProvider: BearerAuthProvider(token: "jwt-token")
    )
    let client = InworldClient(configuration: config, httpClient: mockHTTPClient)

    let request = ChatCompletionRequest(
        model: "inworld-model",
        messages: [.init(role: .user, content: "Say hi")],
        temperature: 0.2,
        maxTokens: 64,
        topP: 0.9
    )

    let response = try await client.llm.completeChat(request)

    #expect(response.text == "Hello from model")
    #expect(response.choices?.count == 1)
    #expect(response.choices?.first?.message?.role == .assistant)
    #expect(response.usage?.totalTokens == 9)

    let capturedRequest = try #require(await mockHTTPClient.firstRequest())
    #expect(await mockHTTPClient.requestCount() == 1)
    #expect(capturedRequest.url?.path == "/llm/v1alpha/completions:completeChat")
    #expect(capturedRequest.httpMethod == "POST")
    #expect(capturedRequest.value(forHTTPHeaderField: "Authorization") == "Bearer jwt-token")
    #expect(capturedRequest.value(forHTTPHeaderField: "Accept") == "application/json")
    #expect(capturedRequest.value(forHTTPHeaderField: "Content-Type") == "application/json")

    let body = try #require(capturedRequest.httpBody)
    let bodyObject = try #require(try JSONSerialization.jsonObject(with: body) as? [String: Any])
    #expect(bodyObject["model"] as? String == "inworld-model")
    #expect(bodyObject["temperature"] as? Double == 0.2)
    #expect(bodyObject["max_tokens"] as? Int == 64)
    #expect(bodyObject["top_p"] as? Double == 0.9)
}

@Test func completeChatMapsNon2xxAsInworldError() async throws {
    let errorBody = try JSONSerialization.data(withJSONObject: [
        "error": [
            "code": "MODEL_ERROR",
            "message": "Model is unavailable"
        ]
    ])

    let mockHTTPClient = MockHTTPClient(outcomes: [
        .success(makeHTTPResponse(statusCode: 503, body: errorBody, headers: ["x-request-id": "req_llm_1"]))
    ])

    let client = InworldClient(
        configuration: InworldConfiguration(authProvider: BearerAuthProvider(token: "jwt")),
        httpClient: mockHTTPClient
    )

    do {
        _ = try await client.llm.completeChat(
            .init(messages: [.init(role: .user, content: "Hi")])
        )
        Issue.record("Expected request to fail")
    } catch let error as InworldError {
        #expect(error.kind == .server)
        #expect(error.httpStatus == 503)
        #expect(error.code == "MODEL_ERROR")
        #expect(error.requestID == "req_llm_1")
    }
}
