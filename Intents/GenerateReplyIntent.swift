import AppIntents
import Foundation

struct GenerateReplyIntent: AppIntent {
    static var title: LocalizedStringResource = "生成智能回复"
    static var description = IntentDescription("根据聊天记录生成高情商回复")
    
    @Parameter(title: "聊天内容")
    var chatContent: String?
    
    static var parameterSummary: some ParameterSummary {
        Summary("生成回复") {
            \.$chatContent
        }
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let storage = SecureStorage.shared
        
        // 获取配置和人物
        let configs = storage.loadConfigurations()
        guard let selectedId = storage.getSelectedConfigId(),
              let config = configs.first(where: { $0.id == selectedId }),
              let apiKey = storage.getAPIKey(for: config.id), !apiKey.isEmpty else {
            return .result(dialog: "请先在主应用中配置API密钥")
        }
        
        let personas = storage.loadPersonas()
        guard let personaId = storage.getSelectedPersonaId(),
              let persona = personas.first(where: { $0.id == personaId }) else {
            return .result(dialog: "请先在主应用中选择人物形象")
        }
        
        // 使用剪贴板内容或传入的内容
        let content = chatContent ?? getClipboardContent() ?? ""
        
        guard !content.isEmpty else {
            return .result(dialog: "请提供聊天记录内容，或复制到剪贴板后重试")
        }
        
        // 生成回复
        var finalConfig = config
        finalConfig.apiKey = apiKey
        
        let llmService = LLMService.shared
        
        do {
            let reply = try await llmService.generateReply(
                chatContent: content,
                config: finalConfig,
                persona: persona
            )
            
            // 复制到剪贴板
            copyToClipboard(reply)
            
            return .result(dialog: IntentDialog(stringLiteral: reply))
        } catch {
            return .result(dialog: "生成失败: \(error.localizedDescription)")
        }
    }
    
    private func getClipboardContent() -> String? {
        return UIPasteboard.general.string
    }
    
    private func copyToClipboard(_ text: String) {
        UIPasteboard.general.string = text
    }
}

struct ReplyProvider: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: GenerateReplyIntent(),
            phrases: [
                "生成回复 using \(.applicationName)",
                "智能回复 using \(.applicationName)",
                "帮我回复 using \(.applicationName)"
            ],
            shortTitle: "生成回复",
            systemImageName: "wand.and.stars"
        )
    }
}

struct ReplyEntry: TimelineEntry {
    let date: Date
    let reply: String?
    let isLoading: Bool
}
