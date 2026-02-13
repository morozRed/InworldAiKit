import Foundation

public struct ChatCompletionRequest: Codable, Sendable {
    public let model: String?
    public let messages: [ChatMessage]
    public let temperature: Double?
    public let maxTokens: Int?
    public let topP: Double?

    public init(
        model: String? = nil,
        messages: [ChatMessage],
        temperature: Double? = nil,
        maxTokens: Int? = nil,
        topP: Double? = nil
    ) {
        self.model = model
        self.messages = messages
        self.temperature = temperature
        self.maxTokens = maxTokens
        self.topP = topP
    }
}

public struct ChatMessage: Codable, Sendable {
    public let role: ChatRole
    public let content: String

    public init(role: ChatRole, content: String) {
        self.role = role
        self.content = content
    }
}

public enum ChatRole: String, Codable, Sendable {
    case system
    case user
    case assistant
}

public struct ChatCompletionResponse: Codable, Sendable {
    public let text: String?
    public let choices: [ChatChoice]?
    public let usage: ChatUsage?

    public init(text: String?, choices: [ChatChoice]?, usage: ChatUsage?) {
        self.text = text
        self.choices = choices
        self.usage = usage
    }
}

public struct ChatChoice: Codable, Sendable {
    public let index: Int?
    public let message: ChatMessage?
    public let finishReason: String?

    public init(index: Int?, message: ChatMessage?, finishReason: String?) {
        self.index = index
        self.message = message
        self.finishReason = finishReason
    }
}

public struct ChatUsage: Codable, Sendable {
    public let promptTokens: Int?
    public let completionTokens: Int?
    public let totalTokens: Int?

    public init(promptTokens: Int?, completionTokens: Int?, totalTokens: Int?) {
        self.promptTokens = promptTokens
        self.completionTokens = completionTokens
        self.totalTokens = totalTokens
    }
}
