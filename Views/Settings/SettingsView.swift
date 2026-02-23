import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        List {
            Section {
                ForEach(viewModel.configurations) { config in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(config.name)
                                    .font(.headline)
                                if config.id == viewModel.selectedConfigId {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.blue)
                                        .font(.caption)
                                }
                            }
                            
                            Text(config.providerType.rawValue)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        if viewModel.hasAPIKey(for: config) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                        } else {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.orange)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        viewModel.selectConfig(config)
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            viewModel.deleteConfig(config)
                        } label: {
                            Label("删除", systemImage: "trash")
                        }
                    }
                    .swipeActions(edge: .leading) {
                        Button {
                            viewModel.editConfig(config)
                        } label: {
                            Label("编辑", systemImage: "pencil")
                        }
                        .tint(.blue)
                    }
                }
            } header: {
                Text("API 配置")
            } footer: {
                Text("点击选择当前使用的配置，向左滑动编辑，向右滑动删除")
            }
            
            Section {
                Button(action: {
                    viewModel.addNewConfig()
                }) {
                    Label("添加新配置", systemImage: "plus.circle")
                }
            }
        }
        .navigationTitle("设置")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("完成") {
                    dismiss()
                }
            }
        }
        .sheet(isPresented: $viewModel.showConfigEditor) {
            if let config = viewModel.editingConfig {
                NavigationStack {
                    LLMConfigView(
                        config: config,
                        apiKey: viewModel.apiKeyInput,
                        onSave: { updatedConfig, apiKey in
                            var configToSave = updatedConfig
                            if !apiKey.isEmpty {
                                viewModel.updateAPIKey(for: configToSave, key: apiKey)
                            }
                            viewModel.saveConfig(configToSave)
                        },
                        onCancel: {
                            viewModel.showConfigEditor = false
                            viewModel.editingConfig = nil
                            viewModel.apiKeyInput = ""
                        }
                    )
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView(viewModel: SettingsViewModel())
    }
}
