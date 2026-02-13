import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
@testable import InworldAiKit

actor MockHTTPClient: HTTPClient {
    enum Outcome {
        case success(HTTPResponse)
        case failure(Error)
    }

    private var outcomes: [Outcome]
    private(set) var capturedRequests: [URLRequest] = []

    init(outcomes: [Outcome]) {
        self.outcomes = outcomes
    }

    func send(_ request: URLRequest) async throws -> HTTPResponse {
        capturedRequests.append(request)

        guard !outcomes.isEmpty else {
            throw URLError(.badServerResponse)
        }

        switch outcomes.removeFirst() {
        case .success(let response):
            return response
        case .failure(let error):
            throw error
        }
    }

    func firstRequest() -> URLRequest? {
        capturedRequests.first
    }

    func requestCount() -> Int {
        capturedRequests.count
    }
}

func makeHTTPResponse(
    statusCode: Int,
    body: Data,
    headers: [String: String] = [:]
) -> HTTPResponse {
    HTTPResponse(
        data: body,
        response: HTTPURLResponse(
            url: URL(string: "https://api.inworld.ai")!,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: headers
        )!
    )
}
