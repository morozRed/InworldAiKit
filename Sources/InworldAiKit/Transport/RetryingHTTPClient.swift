import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public struct RetryingHTTPClient: HTTPClient, Sendable {
    public typealias Sleep = @Sendable (UInt64) async throws -> Void

    private let wrapped: any HTTPClient
    private let retryPolicy: RetryPolicy
    private let sleep: Sleep

    public init(
        wrapped: any HTTPClient,
        retryPolicy: RetryPolicy,
        sleep: @escaping Sleep = { try await Task.sleep(nanoseconds: $0) }
    ) {
        self.wrapped = wrapped
        self.retryPolicy = retryPolicy
        self.sleep = sleep
    }

    public func send(_ request: URLRequest) async throws -> HTTPResponse {
        var attempt = 1
        var lastError: Error?

        while true {
            do {
                let result = try await wrapped.send(request)
                if retryPolicy.shouldRetry(request: request, response: result.response, error: nil, attempt: attempt) {
                    try await sleep(retryPolicy.delayNanos(forAttempt: attempt))
                    attempt += 1
                    continue
                }

                return result
            } catch {
                lastError = error
                if retryPolicy.shouldRetry(request: request, response: nil, error: error, attempt: attempt) {
                    try await sleep(retryPolicy.delayNanos(forAttempt: attempt))
                    attempt += 1
                    continue
                }

                throw error
            }
        }

        throw lastError ?? URLError(.unknown)
    }
}
