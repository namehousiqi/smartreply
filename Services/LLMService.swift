import Foundation
import Combine

class LLMService: ObservableObject {
    static let shared = LLMService()
    
    @Published var isGenerating: Bool = false
    @Published var currentResponse: String = ""
    @Published var errorMessage: String?
    
    private let storage = SecureStorage.shared
    private var currentTask: Task<String, Error>?
    
    private init() {}
    
    func generateReply(
        chatContent: String,
        config: LLMConfiguration,
        persona: Persona
    ) async throws -> String {
        guard !config.apiKey.isEmpty else {
            throw LLMError.configurationMissing
        }
        
        await MainActor.run {
            self.isGenerating = true
            self.errorMessage = nil
            self.currentResponse = ""
        }
        
        defer {
            Task { @MainActor in
                self.isGenerating = false
            }
        }
        
        do {
            let response = try await sendRequest(chatContent: chatContent, config: config, persona: persona)
            await MainActor.run {
                self.currentResponse = response
            }
            return response
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
            throw error
        }
    }
    
    func cancelGeneration() {
        currentTask?.cancel()
        currentTask = nil
        isGenerating = false
    }
    
    private func sendRequest(
        chatContent: String,
        config: LLMConfiguration,
        persona: Persona
    ) async throws -> String {
        
        let systemPrompt = buildSystemPrompt(persona: persona, replyLength: persona.replyLength)
        let userMessage = "请根据以下聊天记录生成合适的回复：\n\n\(chatContent)"
        
        var messages: [[String: Any]] = [
            ["role": "system", "content": systemPrompt],
            ["role": "user", "content": userMessage]
        ]
        
        var request = try buildRequest(config: config, messages: messages)
        
        if config.providerType == .anthropic {
            request.setValue(config.apiKey, forHTTPHeaderField: "x-api-key")
            request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw LLMError.invalidResponse
        }
        
        switch httpResponse.statusCode {
        case 200:
            return try parseResponse(data: data, config: config)
        case 401:
            throw LLMError.invalidAPIKey
        case 429:
            throw LLMError.rateLimitExceeded
        default:
            let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw LLMError.serverError(httpResponse.statusCode, errorMessage)
        }
    }
    
    private func buildRequest(config: LLMConfiguration, messages: [[String: Any]]) throws -> URLRequest {
        let endpoint = config.providerType == .anthropic ? "/messages" : "/chat/completions"
        guard let url = URL(string: "\(config.baseURL)\(endpoint)") else {
            throw LLMError.invalidResponse
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        switch config.providerType {
        case .openai:
            request.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "Authorization")
        case .anthropic:
            break
        case .custom:
            if config.baseURL.contains("open.bigmodel.cn") {
                request.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "Authorization")
            } else if config.baseURL.contains("dashscope") {
                request.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "Authorization")
            } else if config.baseURL.contains("deepseek") {
                request.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "Authorization")
            } else if config.baseURL.contains("moonshot") {
                request.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "Authorization")
            } else if config.baseURL.contains("minimax") {
                request.setValue(config.apiKey, forHTTPHeaderField: "Authorization")
            } else {
                request.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "Authorization")
            }
        }
        
        var body: [String: Any] = [
            "model": config.model,
            "messages": messages,
            "max_tokens": config.maxTokens,
            "temperature": config.temperature
        ]
        
        if config.providerType == .anthropic {
            body["max_tokens"] = config.maxTokens
            if let systemMsg = messages.first(where: { ($0["role"] as? String) == "system" }) {
                body["system"] = systemMsg["content"]
                body["messages"] = messages.filter { ($0["role"] as? String) != "system" }
            }
        }
        
        if config.providerType == .custom {
            if config.baseURL.contains("minimax") {
                body["model"] = config.model
            }
        }
        
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        return request
    }
    
    private func parseResponse(data: Data, config: LLMConfiguration) throws -> String {
        if config.providerType == .anthropic {
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let content = json["content"] as? [[String: Any]],
               let text = content.first(where: { ($0["type"] as? String) == "text" }) as? [String: Any],
               let textContent = text["text"] as? String {
                return textContent
            }
        }
        
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            if let choices = json["choices"] as? [[String: Any]],
               let firstChoice = choices.first,
               let message = firstChoice["message"] as? [String: Any],
               let content = message["content"] as? String {
                return content
            }
            
            if let choices = json["choices"] as? [[String: Any]],
               let firstChoice = choices.first,
               let text = firstChoice["text"] as? String {
                return text
            }
        }
        
        throw LLMError.invalidResponse
    }
    
    private func buildSystemPrompt(persona: Persona, replyLength: Persona.ReplyLength) -> String {
        var prompt = persona.prompt
        
        switch replyLength {
        case .short:
            prompt += "\n\n请用简洁的语言回复，一句话以内。"
        case .medium:
            prompt += "\n\n请适中长度回复，两到三句话。"
        case .long:
            prompt += "\n\n请详细回复，充分表达你的观点。"
        }
        
        prompt += "\n\n请直接给出回复内容，不要添加解释或其他文字。"
        
        return prompt
    }
}
