import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import Testing
@testable import InworldAiKit

private actor RetryMockHTTPClient: HTTPClient {
    enum Outcome {
        case success(HTTPResponse)
        case failure(Error)
    }

    private var outcomes: [Outcome]
    private(set) var sendCalls = 0

    init(outcomes: [Outcome]) {
        self.outcomes = outcomes
    }

    func send(_ request: URLRequest) async throws -> HTTPResponse {
        sendCalls += 1
        let outcome = outcomes.removeFirst()

        switch outcome {
        case .success(let response):
            return response
        case .failure(let error):
            throw error
        }
    }

    func callCount() -> Int {
        sendCalls
    }
}

private struct MockError: Error {}
private actor SleepRecorder {
    private var values: [UInt64] = []

    func append(_ value: UInt64) {
        values.append(value)
    }

    func count() -> Int {
        values.count
    }
}

private func response(statusCode: Int) -> HTTPResponse {
    HTTPResponse(
        data: Data(),
        response: HTTPURLResponse(
            url: URL(string: "https://api.inworld.ai")!,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: nil
        )!
    )
}

@Test func retriesGetRequestOnTransientErrorThenSucceeds() async throws {
    let mock = RetryMockHTTPClient(outcomes: [
        .failure(URLError(.timedOut)),
        .success(response(statusCode: 200))
    ])

    let sleepRecorder = SleepRecorder()
    let retrying = RetryingHTTPClient(
        wrapped: mock,
        retryPolicy: RetryPolicy(maxAttempts: 3, baseDelaySeconds: 0.01, maxDelaySeconds: 0.1),
        sleep: { delay in
            await sleepRecorder.append(delay)
        }
    )

    var request = URLRequest(url: URL(string: "https://api.inworld.ai")!)
    request.httpMethod = "GET"

    let result = try await retrying.send(request)

    #expect(result.response.statusCode == 200)
    #expect(await mock.callCount() == 2)
    #expect(await sleepRecorder.count() == 1)
}

@Test func doesNotRetryPostRequestByDefault() async {
    let mock = RetryMockHTTPClient(outcomes: [
        .failure(MockError())
    ])

    let retrying = RetryingHTTPClient(
        wrapped: mock,
        retryPolicy: RetryPolicy(maxAttempts: 3)
    )

    var request = URLRequest(url: URL(string: "https://api.inworld.ai")!)
    request.httpMethod = "POST"

    do {
        _ = try await retrying.send(request)
        Issue.record("Expected request to fail")
    } catch {
        #expect(await mock.callCount() == 1)
    }
}
