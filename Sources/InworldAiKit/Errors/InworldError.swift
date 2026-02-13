import Foundation

public struct InworldError: Error, Sendable {
    public enum Kind: Sendable, Equatable {
        case network
        case unauthorized
        case rateLimited
        case server
        case decoding
        case invalidResponse
        case requestBuildFailed
        case unknown
    }

    public let kind: Kind
    public let httpStatus: Int?
    public let code: String?
    public let message: String
    public let requestID: String?
    public let underlyingError: (any Error)?

    public init(
        kind: Kind,
        httpStatus: Int?,
        code: String?,
        message: String,
        requestID: String?,
        underlyingError: (any Error)?
    ) {
        self.kind = kind
        self.httpStatus = httpStatus
        self.code = code
        self.message = message
        self.requestID = requestID
        self.underlyingError = underlyingError
    }
}
