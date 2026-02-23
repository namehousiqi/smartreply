import Foundation
import Combine
import SwiftUI

@MainActor
class ChatViewModel: ObservableObject {
    @Published var inputText: String = ""
    @Published var generatedReply: String = ""
    @Published var isGenerating: Bool = false
    @Published var errorMessage: String?
    @Published var showCopySuccess: Bool = false
    
    private let llmService = LLMService.shared
    private let pasteService = ChatPasteService.shared
    private let storage = SecureStorage.shared
    private var cancellables = Set<AnyCancellable>()
    
    var selectedConfig: LLMConfiguration? {
        guard let configId = storage.getSelectedConfigId() else {
            return storage.loadConfigurations().first
        }
        return storage.loadConfigurations().first { $0.id == configId }
    }
    
    var selectedPersona: Persona? {
        guard let personaId = storage.getSelectedPersonaId() else {
            return storage.loadPersonas().first
        }
        return storage.loadPersonas().first { $0.id == personaId }
    }
    
    init() {
        llmService.$isGenerating
            .receive(on: DispatchQueue.main)
            .assign(to: &$isGenerating)
        
        llmService.$errorMessage
            .receive(on: DispatchQueue.main)
            .assign(to: &$errorMessage)
    }
    
    func pasteFromClipboard() {
        if let content = pasteService.getClipboardContent() {
            inputText = content
        }
    }
    
    func generateReply() {
        guard let config = selectedConfig,
              let persona = selectedPersona else {
            errorMessage = "请先配置API和选择人物形象"
            return
        }
        
        guard !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "请输入聊天记录内容"
            return
        }
        
        var configWithKey = config
        configWithKey.apiKey = storage.getAPIKey(for: config.id) ?? ""
        
        Task {
            do {
                let reply = try await llmService.generateReply(
                    chatContent: inputText,
                    config: configWithKey,
                    persona: persona
                )
                generatedReply = reply
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
    
    func copyReply() {
        guard !generatedReply.isEmpty else { return }
        pasteService.copyToClipboard(generatedReply)
        showCopySuccess = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.showCopySuccess = false
        }
    }
    
    func clearInput() {
        inputText = ""
        generatedReply = ""
        errorMessage = nil
    }
    
    func swapContent() {
        let temp = inputText
        inputText = generatedReply
        generatedReply = temp
    }
}
