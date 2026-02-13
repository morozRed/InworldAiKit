import Foundation

public struct TTSSynthesizeSpeechRequest: Codable, Sendable {
    public let text: String
    public let voiceID: String
    public let model: String?
    public let audioConfig: TTSAudioConfig?

    public init(
        text: String,
        voiceID: String,
        model: String? = nil,
        audioConfig: TTSAudioConfig? = nil
    ) {
        self.text = text
        self.voiceID = voiceID
        self.model = model
        self.audioConfig = audioConfig
    }
}

public struct TTSAudioConfig: Codable, Sendable {
    public let audioEncoding: String?
    public let sampleRateHertz: Int?
    public let speakingRate: Double?

    public init(audioEncoding: String? = nil, sampleRateHertz: Int? = nil, speakingRate: Double? = nil) {
        self.audioEncoding = audioEncoding
        self.sampleRateHertz = sampleRateHertz
        self.speakingRate = speakingRate
    }
}

public struct TTSSynthesizeSpeechResponse: Codable, Sendable, Equatable {
    public let audioContent: String

    public init(audioContent: String) {
        self.audioContent = audioContent
    }

    public var decodedAudioData: Data? {
        Data(base64Encoded: audioContent)
    }
}

public struct TTSStreamCreateContextRequest: Codable, Sendable {
    public let model: String?
    public let voice: String?
    public let audioConfig: TTSAudioConfig?

    public init(model: String? = nil, voice: String? = nil, audioConfig: TTSAudioConfig? = nil) {
        self.model = model
        self.voice = voice
        self.audioConfig = audioConfig
    }
}

public struct TTSStreamContextCreated: Codable, Sendable, Equatable {
    public let contextId: String?

    public init(contextId: String?) {
        self.contextId = contextId
    }
}

public struct TTSStreamStatus: Codable, Sendable, Equatable {
    public let code: Int?
    public let message: String?

    public init(code: Int?, message: String?) {
        self.code = code
        self.message = message
    }
}

public enum TTSWebSocketEvent: Sendable, Equatable {
    case contextCreated(TTSStreamContextCreated)
    case audioChunk(TTSSynthesizeSpeechResponse)
    case contextClosed(contextId: String?)
    case flushCompleted(contextId: String?)
    case status(TTSStreamStatus)
    case unknown(rawText: String)
}
