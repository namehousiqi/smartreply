import Foundation

enum LLMProvider: String, Codable, CaseIterable, Identifiable {
    case openai = "OpenAI"
    case anthropic = "Anthropic Claude"
    case custom = "自定义"
    
    var id: String { rawValue }
    
    var baseURL: String {
        switch self {
        case .openai:
            return "https://api.openai.com/v1"
        case .anthropic:
            return "https://api.anthropic.com/v1"
        case .custom:
            return ""
        }
    }
    
    var defaultModel: String {
        switch self {
        case .openai:
            return "gpt-4o-mini"
        case .anthropic:
            return "claude-3-5-sonnet-20241022"
        case .custom:
            return ""
        }
    }
}

struct LLMConfiguration: Codable, Identifiable, Equatable {
    var id: UUID
    var name: String
    var providerType: LLMProvider
    var baseURL: String
    var apiKey: String
    var model: String
    var maxTokens: Int
    var temperature: Double
    
    init(
        id: UUID = UUID(),
        name: String,
        providerType: LLMProvider,
        baseURL: String? = nil,
        apiKey: String = "",
        model: String? = nil,
        maxTokens: Int = 2048,
        temperature: Double = 0.7
    ) {
        self.id = id
        self.name = name
        self.providerType = providerType
        self.baseURL = baseURL ?? providerType.baseURL
        self.apiKey = apiKey
        self.model = model ?? providerType.defaultModel
        self.maxTokens = maxTokens
        self.temperature = temperature
    }
    
    static let openAIDefaults = LLMConfiguration(
        name: "OpenAI",
        providerType: .openai,
        model: "gpt-4o-mini"
    )
    
    static let claudeDefaults = LLMConfiguration(
        name: "Anthropic Claude",
        providerType: .anthropic,
        model: "claude-3-5-sonnet-20241022"
    )
    
    static let zhipuDefaults = LLMConfiguration(
        name: "智谱AI",
        providerType: .custom,
        baseURL: "https://open.bigmodel.cn/api/paas/v4",
        model: "glm-4"
    )
    
    static let qwenDefaults = LLMConfiguration(
        name: "通义千问",
        providerType: .custom,
        baseURL: "https://dashscope.aliyuncs.com/compatible-mode/v1",
        model: "qwen-turbo"
    )
    
    static let deepseekDefaults = LLMConfiguration(
        name: "DeepSeek",
        providerType: .custom,
        baseURL: "https://api.deepseek.com/v1",
        model: "deepseek-chat"
    )
    
    static let moonshotDefaults = LLMConfiguration(
        name: "月之暗面 (Moonshot)",
        providerType: .custom,
        baseURL: "https://api.moonshot.cn/v1",
        model: "moonshot-v1-8k"
    )
    
    static let minimaxDefaults = LLMConfiguration(
        name: "MiniMax",
        providerType: .custom,
        baseURL: "https://api.minimax.chat/v1",
        model: "abab6.5s-chat"
    )
    
    static let defaultConfigurations: [LLMConfiguration] = [
        openAIDefaults,
        claudeDefaults,
        zhipuDefaults,
        qwenDefaults,
        deepseekDefaults,
        moonshotDefaults,
        minimaxDefaults
    ]
}
