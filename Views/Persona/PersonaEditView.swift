import SwiftUI

struct PersonaEditView: View {
    @State var persona: Persona
    let isNew: Bool
    let onSave: (Persona) -> Void
    let onCancel: () -> Void
    
    var body: some View {
        Form {
            Section {
                TextField("人物名称", text: $persona.name)
                
                TextField("描述", text: $persona.description)
            } header: {
                Text("基本信息")
            }
            
            Section {
                Picker("语气风格", selection: $persona.tone) {
                    ForEach(Persona.Tone.allCases) { tone in
                        HStack {
                            Text(tone.rawValue)
                        }
                        .tag(tone)
                    }
                }
                
                Picker("回复长度", selection: $persona.replyLength) {
                    ForEach(Persona.ReplyLength.allCases) { length in
                        Text(length.rawValue).tag(length)
                    }
                }
            } header: {
                Text("回复偏好")
            }
            
            Section {
                TextEditor(text: $persona.prompt)
                    .frame(minHeight: 150)
            } header: {
                Text("系统提示词")
            } footer: {
                Text("描述这个人物的性格、说话风格和回复特点。这将影响生成的回复内容。")
            }
            
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    Text("预览")
                        .font(.headline)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("语气: \(persona.tone.rawValue)")
                        Text("长度: \(persona.replyLength.rawValue)")
                        Text("描述: \(persona.description.isEmpty ? "无" : persona.description)")
                    }
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                }
            }
        }
        .navigationTitle(isNew ? "新建人物" : "编辑人物")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("取消") {
                    onCancel()
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("保存") {
                    onSave(persona)
                }
                .disabled(persona.name.isEmpty || persona.prompt.isEmpty)
            }
        }
    }
}

#Preview {
    NavigationStack {
        PersonaEditView(
            persona: Persona.defaultPersonas[0],
            isNew: false,
            onSave: { _ in },
            onCancel: {}
        )
    }
}
