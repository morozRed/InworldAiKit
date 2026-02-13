import Foundation

public struct RetryPolicy: Sendable {
    public let maxAttempts: Int
    public let baseDelaySeconds: TimeInterval
    public let maxDelaySeconds: TimeInterval

    public init(
        maxAttempts: Int = 3,
        baseDelaySeconds: TimeInterval = 0.25,
        maxDelaySeconds: TimeInterval = 4.0
    ) {
        self.maxAttempts = max(1, maxAttempts)
        self.baseDelaySeconds = max(0, baseDelaySeconds)
        self.maxDelaySeconds = max(0, maxDelaySeconds)
    }

    public static let `default` = RetryPolicy()

    public func delayNanos(forAttempt attempt: Int) -> UInt64 {
        let exponent = max(0, attempt - 1)
        let delay = min(maxDelaySeconds, baseDelaySeconds * pow(2.0, Double(exponent)))
        return UInt64(delay * 1_000_000_000)
    }

    public func shouldRetry(request: URLRequest, response: HTTPURLResponse?, error: Error?, attempt: Int) -> Bool {
        guard attempt < maxAttempts else {
            return false
        }

        if request.httpMethod?.uppercased() == HTTPMethod.get.rawValue {
            if error != nil {
                return true
            }

            if let statusCode = response?.statusCode {
                return statusCode == 408 || statusCode == 429 || (500...599).contains(statusCode)
            }
        }

        return false
    }
}
