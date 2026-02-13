import Foundation

public struct InworldClient: Sendable {
    public let configuration: InworldConfiguration
    public let httpClient: any HTTPClient
    public let requestBuilder: RequestBuilder
    public let webSocketClientFactory: any WebSocketClientFactory
    private let requestExecutor: InworldRequestExecutor

    public init(
        configuration: InworldConfiguration,
        httpClient: (any HTTPClient)? = nil,
        webSocketClientFactory: (any WebSocketClientFactory)? = nil
    ) {
        self.configuration = configuration
        self.requestBuilder = RequestBuilder(configuration: configuration)
        self.webSocketClientFactory = webSocketClientFactory ?? URLSessionWebSocketClientFactory()

        if let httpClient {
            self.httpClient = httpClient
        } else {
            self.httpClient = RetryingHTTPClient(
                wrapped: URLSessionHTTPClient(),
                retryPolicy: configuration.retryPolicy
            )
        }

        self.requestExecutor = InworldRequestExecutor(
            requestBuilder: self.requestBuilder,
            httpClient: self.httpClient
        )
    }

    public var llm: LLMService {
        LLMService(executor: requestExecutor)
    }

    public var voice: VoiceService {
        VoiceService(executor: requestExecutor)
    }

    public var tts: TTSService {
        TTSService(
            executor: requestExecutor,
            requestBuilder: requestBuilder,
            webSocketClientFactory: webSocketClientFactory
        )
    }
}
