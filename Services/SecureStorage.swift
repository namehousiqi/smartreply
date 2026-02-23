import Foundation

class SecureStorage {
    static let shared = SecureStorage()
    
    private let appGroupIdentifier = "group.com.smartreply.app"
    private let defaults: UserDefaults
    private let apiKeyPrefix = "apiKey_"
    private let configKey = "llm_configurations"
    private let selectedConfigKey = "selected_config_id"
    private let personaKey = "personas"
    private let selectedPersonaKey = "selected_persona_id"
    
    private init() {
        // Use App Group for data sharing between main app and extensions
        if let groupDefaults = UserDefaults(suiteName: appGroupIdentifier) {
            self.defaults = groupDefaults
        } else {
            self.defaults = UserDefaults.standard
        }
    }
    
    // MARK: - API Key Storage
    
    func saveAPIKey(_ key: String, for configId: UUID) {
        defaults.set(key, forKey: apiKeyPrefix + configId.uuidString)
    }
    
    func getAPIKey(for configId: UUID) -> String? {
        defaults.string(forKey: apiKeyPrefix + configId.uuidString)
    }
    
    func deleteAPIKey(for configId: UUID) {
        defaults.removeObject(forKey: apiKeyPrefix + configId.uuidString)
    }
    
    // MARK: - LLM Configuration Storage
    
    func saveConfigurations(_ configurations: [LLMConfiguration]) {
        if let data = try? JSONEncoder().encode(configurations) {
            defaults.set(data, forKey: configKey)
        }
    }
    
    func loadConfigurations() -> [LLMConfiguration] {
        guard let data = defaults.data(forKey: configKey),
              let configs = try? JSONDecoder().decode([LLMConfiguration].self, from: data) else {
            return LLMConfiguration.defaultConfigurations
        }
        return configs
    }
    
    func saveSelectedConfigId(_ id: UUID?) {
        if let id = id {
            defaults.set(id.uuidString, forKey: selectedConfigKey)
        } else {
            defaults.removeObject(forKey: selectedConfigKey)
        }
    }
    
    func getSelectedConfigId() -> UUID? {
        guard let idString = defaults.string(forKey: selectedConfigKey) else {
            return nil
        }
        return UUID(uuidString: idString)
    }
    
    // MARK: - Persona Storage
    
    func savePersonas(_ personas: [Persona]) {
        if let data = try? JSONEncoder().encode(personas) {
            defaults.set(data, forKey: personaKey)
        }
    }
    
    func loadPersonas() -> [Persona] {
        guard let data = defaults.data(forKey: personaKey),
              let personas = try? JSONDecoder().decode([Persona].self, from: data) else {
            return Persona.defaultPersonas
        }
        return personas
    }
    
    func saveSelectedPersonaId(_ id: UUID?) {
        if let id = id {
            defaults.set(id.uuidString, forKey: selectedPersonaKey)
        } else {
            defaults.removeObject(forKey: selectedPersonaKey)
        }
    }
    
    func getSelectedPersonaId() -> UUID? {
        guard let idString = defaults.string(forKey: selectedPersonaKey) else {
            return Persona.defaultPersonas.first?.id
        }
        return UUID(uuidString: idString)
    }
    
    // MARK: - Clear All
    
    func clearAll() {
        let domain = Bundle.main.bundleIdentifier ?? "com.smartreply.app"
        defaults.removePersistentDomain(forName: domain)
    }
}
