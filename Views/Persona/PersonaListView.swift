import SwiftUI

struct PersonaListView: View {
    @ObservedObject var viewModel: PersonaViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        List {
            Section {
                ForEach(viewModel.personas) { persona in
                    PersonaRowView(
                        persona: persona,
                        isSelected: viewModel.isSelected(persona)
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        viewModel.selectPersona(persona)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        if viewModel.personas.count > 1 {
                            Button(role: .destructive) {
                                viewModel.deletePersona(persona)
                            } label: {
                                Label("删除", systemImage: "trash")
                            }
                        }
                    }
                    .swipeActions(edge: .leading) {
                        Button {
                            viewModel.editPersona(persona)
                        } label: {
                            Label("编辑", systemImage: "pencil")
                        }
                        .tint(.blue)
                    }
                }
            } header: {
                Text("人物形象")
            } footer: {
                Text("选择不同的人物形象会生成不同风格的回复")
            }
            
            Section {
                Button(action: {
                    viewModel.addNewPersona()
                }) {
                    Label("添加人物形象", systemImage: "plus.circle")
                }
            }
        }
        .navigationTitle("选择人物")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("完成") {
                    dismiss()
                }
            }
        }
        .sheet(isPresented: $viewModel.showPersonaEditor) {
            if let persona = viewModel.editingPersona {
                NavigationStack {
                    PersonaEditView(
                        persona: persona,
                        isNew: !viewModel.personas.contains(where: { $0.id == persona.id }),
                        onSave: { updatedPersona in
                            viewModel.savePersona(updatedPersona)
                        },
                        onCancel: {
                            viewModel.showPersonaEditor = false
                            viewModel.editingPersona = nil
                        }
                    )
                }
            }
        }
    }
}

struct PersonaRowView: View {
    let persona: Persona
    let isSelected: Bool
    
    var toneIcon: String {
        switch persona.tone {
        case .formal: return "briefcase"
        case .casual: return "face.smiling"
        case .humorous: return "theatermasks"
        case .empathetic: return "heart"
        case .witty: return "lightbulb"
        }
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Image(systemName: toneIcon)
                        .foregroundColor(iconColor)
                    Text(persona.name)
                        .font(.headline)
                }
                
                Text(persona.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                HStack(spacing: 8) {
                    Label(persona.tone.rawValue, systemImage: "text.bubble")
                    Label(persona.replyLength.rawValue, systemImage: "text.alignleft")
                }
                .font(.caption2)
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.blue)
            }
        }
        .padding(.vertical, 4)
    }
    
    var iconColor: Color {
        switch persona.tone {
        case .formal: return .blue
        case .casual: return .green
        case .humorous: return .orange
        case .empathetic: return .pink
        case .witty: return .purple
        }
    }
}

#Preview {
    NavigationStack {
        PersonaListView(viewModel: PersonaViewModel())
    }
}
