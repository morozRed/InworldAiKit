import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public struct BearerAuthProvider: InworldAuthProvider, Sendable {
    public let token: String

    public init(token: String) {
        self.token = token
    }

    public func apply(to request: inout URLRequest) {
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    }
}
