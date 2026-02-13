import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import Testing
@testable import InworldAiKit

@Test func requestBuilderBuildsURLHeadersAndBody() throws {
    let config = InworldConfiguration(
        baseURL: URL(string: "https://api.inworld.ai")!,
        authProvider: BearerAuthProvider(token: "token"),
        timeout: 12
    )
    let builder = RequestBuilder(configuration: config)
    let body = try JSONEncoder().encode(["input": "hello"])

    let request = try builder.build(
        path: "/llm/v1alpha/completions:completeChat",
        method: .post,
        queryItems: [URLQueryItem(name: "model", value: "test")],
        body: body,
        additionalHeaders: ["X-Custom": "1"]
    )

    #expect(request.url?.absoluteString == "https://api.inworld.ai/llm/v1alpha/completions:completeChat?model=test")
    #expect(request.httpMethod == "POST")
    #expect(request.timeoutInterval == 12)
    #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer token")
    #expect(request.value(forHTTPHeaderField: "Accept") == "application/json")
    #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
    #expect(request.value(forHTTPHeaderField: "X-Custom") == "1")
    #expect(request.httpBody == body)
}
