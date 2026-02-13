import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public enum InworldErrorMapper {
    public static func map(response: HTTPURLResponse?, data: Data?, transportError: (any Error)?) -> InworldError {
        if let decodingError = transportError as? DecodingError {
            return InworldError(
                kind: .decoding,
                httpStatus: response?.statusCode,
                code: nil,
                message: "Failed to decode response.",
                requestID: response?.value(forHTTPHeaderField: "x-request-id"),
                underlyingError: decodingError
            )
        }

        if let response {
            let statusCode = response.statusCode
            let parsed = parseErrorPayload(data)

            let kind: InworldError.Kind
            switch statusCode {
            case 401, 403:
                kind = .unauthorized
            case 429:
                kind = .rateLimited
            case 500...599:
                kind = .server
            default:
                kind = .unknown
            }

            return InworldError(
                kind: kind,
                httpStatus: statusCode,
                code: parsed.code,
                message: parsed.message ?? HTTPURLResponse.localizedString(forStatusCode: statusCode),
                requestID: response.value(forHTTPHeaderField: "x-request-id"),
                underlyingError: transportError
            )
        }

        if let urlError = transportError as? URLError {
            return InworldError(
                kind: .network,
                httpStatus: nil,
                code: nil,
                message: urlError.localizedDescription,
                requestID: nil,
                underlyingError: urlError
            )
        }

        return InworldError(
            kind: .unknown,
            httpStatus: nil,
            code: nil,
            message: transportError?.localizedDescription ?? "Unknown error.",
            requestID: nil,
            underlyingError: transportError
        )
    }

    private static func parseErrorPayload(_ data: Data?) -> (code: String?, message: String?) {
        guard
            let data,
            !data.isEmpty,
            let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else {
            return (nil, nil)
        }

        if let error = object["error"] as? [String: Any] {
            return (
                code: error["code"] as? String,
                message: error["message"] as? String
            )
        }

        return (
            code: object["code"] as? String,
            message: object["message"] as? String
        )
    }
}
