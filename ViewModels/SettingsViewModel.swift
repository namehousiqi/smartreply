import Foundation
import Combine

@MainActor
class SettingsViewModel: ObservableObject {
    @Published var configurations: [LLMConfiguration] = []
    @Published var selectedConfigId: UUID?
    @Published var editingConfig: LLMConfiguration?
    @Published var showConfigEditor: Bool = false
    @Published var apiKeyInput: String = ""
    
    private let storage = SecureStorage.shared
    
    init() {
        loadConfigurations()
    }
    
    func loadConfigurations() {
        configurations = storage.loadConfigurations()
        selectedConfigId = storage.getSelectedConfigId() ?? configurations.first?.id
    }
    
    func selectConfig(_ config: LLMConfiguration) {
        selectedConfigId = config.id
        storage.saveSelectedConfigId(config.id)
    }
    
    func saveConfig(_ config: LLMConfiguration) {
        if let index = configurations.firstIndex(where: { $0.id == config.id }) {
            configurations[index] = config
        } else {
            configurations.append(config)
        }
        storage.saveConfigurations(configurations)
        
        if config.apiKey.isEmpty, let key = storage.getAPIKey(for: config.id) {
            var configWithKey = config
            configWithKey.apiKey = key
        }
        
        showConfigEditor = false
        editingConfig = nil
    }
    
    func deleteConfig(_ config: LLMConfiguration) {
        configurations.removeAll { $0.id == config.id }
        storage.saveConfigurations(configurations)
        storage.deleteAPIKey(for: config.id)
        
        if selectedConfigId == config.id {
            selectedConfigId = configurations.first?.id
            storage.saveSelectedConfigId(selectedConfigId)
        }
    }
    
    func updateAPIKey(for config: LLMConfiguration, key: String) {
        storage.saveAPIKey(key, for: config.id)
        
        if var updatedConfig = configurations.first(where: { $0.id == config.id }) {
            updatedConfig.apiKey = key
            if let index = configurations.firstIndex(where: { $0.id == config.id }) {
                configurations[index] = updatedConfig
            }
            storage.saveConfigurations(configurations)
        }
    }
    
    func hasAPIKey(for config: LLMConfiguration) -> Bool {
        guard let key = storage.getAPIKey(for: config.id) else { return false }
        return !key.isEmpty
    }
    
    func getAPIKey(for config: LLMConfiguration) -> String {
        return storage.getAPIKey(for: config.id) ?? ""
    }
    
    func addNewConfig() {
        editingConfig = LLMConfiguration(
            name: "新配置",
            providerType: .custom
        )
        showConfigEditor = true
    }
    
    func editConfig(_ config: LLMConfiguration) {
        editingConfig = config
        apiKeyInput = getAPIKey(for: config)
        showConfigEditor = true
    }
}
