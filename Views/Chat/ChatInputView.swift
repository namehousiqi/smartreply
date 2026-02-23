import SwiftUI

struct ChatInputView: View {
    @StateObject private var viewModel = ChatViewModel()
    @StateObject private var settingsVM = SettingsViewModel()
    @StateObject private var personaVM = PersonaViewModel()
    @State private var showingSettings = false
    @State private var showingPersonaPicker = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                currentConfigView
                
                Divider()
                
                inputSection
                
                Divider()
                
                outputSection
            }
            .navigationTitle("智能回复")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: { showingPersonaPicker = true }) {
                            Label("选择人物形象", systemImage: "person.fill")
                        }
                        Button(action: { showingSettings = true }) {
                            Label("API 配置", systemImage: "gear")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                NavigationStack {
                    SettingsView(viewModel: settingsVM)
                }
            }
            .sheet(isPresented: $showingPersonaPicker) {
                NavigationStack {
                    PersonaListView(viewModel: personaVM)
                }
            }
            .alert("错误", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("确定") {
                    viewModel.errorMessage = nil
                }
            } message: {
                if let error = viewModel.errorMessage {
                    Text(error)
                }
            }
        }
    }
    
    private var currentConfigView: some View {
        HStack {
            if let config = settingsVM.configurations.first(where: { $0.id == settingsVM.selectedConfigId }) {
                HStack(spacing: 6) {
                    Image(systemName: "brain")
                        .foregroundColor(.blue)
                    Text(config.name)
                        .font(.subheadline)
                        .foregroundColor(.primary)
                    
                    if !settingsVM.hasAPIKey(for: config) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                            .font(.caption)
                    }
                }
            } else {
                Text("请选择配置")
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if let persona = personaVM.getSelectedPersona() {
                HStack(spacing: 6) {
                    Text(persona.name)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Image(systemName: persona.tone.rawValue == "幽默" ? "face.smiling" : "person.fill")
                        .foregroundColor(.purple)
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color(.systemGray6))
    }
    
    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("聊天记录")
                    .font(.headline)
                Spacer()
                Button(action: viewModel.pasteFromClipboard) {
                    Label("粘贴", systemImage: "doc.on.clipboard")
                        .font(.subheadline)
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            
            TextEditor(text: $viewModel.inputText)
                .frame(minHeight: 100)
                .padding(8)
                .background(Color(.systemGray6))
                .cornerRadius(8)
                .padding(.horizontal)
            
            HStack {
                Button(action: viewModel.clearInput) {
                    Label("清空", systemImage: "trash")
                        .foregroundColor(.red)
                }
                
                Spacer()
                
                Button(action: viewModel.generateReply) {
                    HStack {
                        if viewModel.isGenerating {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle())
                        } else {
                            Image(systemName: "wand.and.stars")
                        }
                        Text("生成回复")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.isGenerating || viewModel.inputText.isEmpty)
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
    }
    
    private var outputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("生成的回复")
                    .font(.headline)
                Spacer()
                if viewModel.showCopySuccess {
                    Text("已复制!")
                        .font(.caption)
                        .foregroundColor(.green)
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            
            ScrollView {
                Text(viewModel.generatedReply.isEmpty ? "生成的回复将显示在这里" : viewModel.generatedReply)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(viewModel.generatedReply.isEmpty ? Color(.systemGray6) : Color(.systemBackground))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color(.systemGray4), lineWidth: viewModel.generatedReply.isEmpty ? 0 : 1)
                            )
                    )
                    .foregroundColor(viewModel.generatedReply.isEmpty ? .secondary : .primary)
            }
            .frame(minHeight: 80)
            .padding(.horizontal)
            
            HStack {
                Button(action: viewModel.swapContent) {
                    Label("交换", systemImage: "arrow.up.arrow.down")
                }
                .disabled(viewModel.generatedReply.isEmpty)
                
                Spacer()
                
                Button(action: viewModel.copyReply) {
                    HStack {
                        Image(systemName: "doc.on.doc")
                        Text("复制回复")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(viewModel.generatedReply.isEmpty)
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
    }
}

#Preview {
    ChatInputView()
}
