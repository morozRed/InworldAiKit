import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public struct RequestBuilder: Sendable {
    private let configuration: InworldConfiguration
    var baseURL: URL { configuration.baseURL }

    public init(configuration: InworldConfiguration) {
        self.configuration = configuration
    }

    public func build(
        path: String,
        method: HTTPMethod,
        queryItems: [URLQueryItem] = [],
        body: Data? = nil,
        additionalHeaders: [String: String] = [:]
    ) throws -> URLRequest {
        let normalizedPath = path.hasPrefix("/") ? path : "/\(path)"
        guard
            let endpointURL = URL(string: normalizedPath, relativeTo: configuration.baseURL)?.absoluteURL,
            var components = URLComponents(url: endpointURL, resolvingAgainstBaseURL: false)
        else {
            throw InworldError(kind: .requestBuildFailed, httpStatus: nil, code: nil, message: "Could not create URL components.", requestID: nil, underlyingError: nil)
        }

        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }

        guard let url = components.url else {
            throw InworldError(kind: .requestBuildFailed, httpStatus: nil, code: nil, message: "Could not build URL.", requestID: nil, underlyingError: nil)
        }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.timeoutInterval = configuration.timeout
        request.httpBody = body

        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if body != nil {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        for (header, value) in additionalHeaders {
            request.setValue(value, forHTTPHeaderField: header)
        }

        configuration.authProvider.apply(to: &request)

        return request
    }
}
