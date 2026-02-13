import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public struct URLSessionHTTPClient: HTTPClient, Sendable {
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func send(_ request: URLRequest) async throws -> HTTPResponse {
        do {
            let (data, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw InworldError(
                    kind: .invalidResponse,
                    httpStatus: nil,
                    code: nil,
                    message: "Non-HTTP response received.",
                    requestID: nil,
                    underlyingError: nil
                )
            }

            return HTTPResponse(data: data, response: httpResponse)
        } catch {
            throw InworldErrorMapper.map(response: nil, data: nil, transportError: error)
        }
    }
}
