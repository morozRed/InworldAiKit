import Foundation

public struct InworldConfiguration: Sendable {
    public let baseURL: URL
    public let authProvider: any InworldAuthProvider
    public let timeout: TimeInterval
    public let retryPolicy: RetryPolicy

    public init(
        baseURL: URL = URL(string: "https://api.inworld.ai")!,
        authProvider: any InworldAuthProvider,
        timeout: TimeInterval = 30,
        retryPolicy: RetryPolicy = .default
    ) {
        self.baseURL = baseURL
        self.authProvider = authProvider
        self.timeout = timeout
        self.retryPolicy = retryPolicy
    }
}
