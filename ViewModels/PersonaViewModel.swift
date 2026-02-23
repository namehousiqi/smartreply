import Foundation
import Combine

@MainActor
class PersonaViewModel: ObservableObject {
    @Published var personas: [Persona] = []
    @Published var selectedPersonaId: UUID?
    @Published var editingPersona: Persona?
    @Published var showPersonaEditor: Bool = false
    
    private let storage = SecureStorage.shared
    
    init() {
        loadPersonas()
    }
    
    func loadPersonas() {
        personas = storage.loadPersonas()
        selectedPersonaId = storage.getSelectedPersonaId() ?? personas.first?.id
    }
    
    func selectPersona(_ persona: Persona) {
        selectedPersonaId = persona.id
        storage.saveSelectedPersonaId(persona.id)
    }
    
    func savePersona(_ persona: Persona) {
        if let index = personas.firstIndex(where: { $0.id == persona.id }) {
            personas[index] = persona
        } else {
            personas.append(persona)
        }
        storage.savePersonas(personas)
        showPersonaEditor = false
        editingPersona = nil
    }
    
    func deletePersona(_ persona: Persona) {
        guard personas.count > 1 else { return }
        
        personas.removeAll { $0.id == persona.id }
        storage.savePersonas(personas)
        
        if selectedPersonaId == persona.id {
            selectedPersonaId = personas.first?.id
            storage.saveSelectedPersonaId(selectedPersonaId)
        }
    }
    
    func addNewPersona() {
        editingPersona = Persona(
            name: "新人物",
            description: "",
            prompt: "",
            tone: .casual,
            replyLength: .medium
        )
        showPersonaEditor = true
    }
    
    func editPersona(_ persona: Persona) {
        editingPersona = persona
        showPersonaEditor = true
    }
    
    func getSelectedPersona() -> Persona? {
        guard let id = selectedPersonaId else { return personas.first }
        return personas.first { $0.id == id }
    }
    
    func isSelected(_ persona: Persona) -> Bool {
        return persona.id == selectedPersonaId
    }
}
