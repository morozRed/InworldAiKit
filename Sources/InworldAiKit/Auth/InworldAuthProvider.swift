import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public protocol InworldAuthProvider: Sendable {
    func apply(to request: inout URLRequest)
}
