import Foundation

public struct LLMService: Sendable {
    private let executor: InworldRequestExecutor

    init(executor: InworldRequestExecutor) {
        self.executor = executor
    }

    public func completeChat(_ request: ChatCompletionRequest) async throws -> ChatCompletionResponse {
        try await executor.send(
            path: "/llm/v1alpha/completions:completeChat",
            method: .post,
            body: request
        )
    }
}
