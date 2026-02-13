import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public struct BasicAuthProvider: InworldAuthProvider, Sendable {
    public let base64Credentials: String

    public init(base64Credentials: String) {
        self.base64Credentials = base64Credentials
    }

    public func apply(to request: inout URLRequest) {
        request.setValue("Basic \(base64Credentials)", forHTTPHeaderField: "Authorization")
    }
}
