import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

struct InworldRequestExecutor: Sendable {
    let requestBuilder: RequestBuilder
    let httpClient: any HTTPClient
    let decoder: JSONDecoder
    let encoder: JSONEncoder

    init(
        requestBuilder: RequestBuilder,
        httpClient: any HTTPClient,
        decoder: JSONDecoder = InworldRequestExecutor.defaultDecoder(),
        encoder: JSONEncoder = InworldRequestExecutor.defaultEncoder()
    ) {
        self.requestBuilder = requestBuilder
        self.httpClient = httpClient
        self.decoder = decoder
        self.encoder = encoder
    }

    func send<Response: Decodable>(
        path: String,
        method: HTTPMethod,
        queryItems: [URLQueryItem] = [],
        body: (any Encodable)? = nil,
        additionalHeaders: [String: String] = [:]
    ) async throws -> Response {
        let requestBody = try encode(body: body)
        let request = try requestBuilder.build(
            path: path,
            method: method,
            queryItems: queryItems,
            body: requestBody,
            additionalHeaders: additionalHeaders
        )

        let response = try await httpClient.send(request)

        guard (200...299).contains(response.response.statusCode) else {
            throw InworldErrorMapper.map(response: response.response, data: response.data, transportError: nil)
        }

        do {
            return try decoder.decode(Response.self, from: response.data)
        } catch {
            throw InworldErrorMapper.map(response: response.response, data: response.data, transportError: error)
        }
    }

    private func encode(body: (any Encodable)?) throws -> Data? {
        guard let body else {
            return nil
        }

        do {
            return try encoder.encode(AnyEncodable(body))
        } catch {
            throw InworldError(
                kind: .requestBuildFailed,
                httpStatus: nil,
                code: nil,
                message: "Failed to encode request body.",
                requestID: nil,
                underlyingError: error
            )
        }
    }

    private static func defaultDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }

    private static func defaultEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        return encoder
    }
}

private struct AnyEncodable: Encodable {
    private let encodeImpl: (Encoder) throws -> Void

    init(_ base: any Encodable) {
        self.encodeImpl = base.encode
    }

    func encode(to encoder: Encoder) throws {
        try encodeImpl(encoder)
    }
}
