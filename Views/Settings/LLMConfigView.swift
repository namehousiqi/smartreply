import SwiftUI

struct LLMConfigView: View {
    @State var config: LLMConfiguration
    @State var apiKey: String
    let onSave: (LLMConfiguration, String) -> Void
    let onCancel: Void
    
    init(config: LLMConfiguration, apiKey: String, onSave: @escaping (LLMConfiguration, String) -> Void, onCancel: @escaping () -> Void) {
        self._config = State(initialValue: config)
        self._apiKey = State(initialValue: apiKey)
        self.onSave = onSave
        self.onCancel = onCancel
    }
    
    var body: some View {
        Form {
            Section {
                TextField("配置名称", text: $config.name)
                
                Picker("服务商", selection: $config.providerType) {
                    ForEach(LLMProvider.allCases) { provider in
                        Text(provider.rawValue).tag(provider)
                    }
                }
            } header: {
                Text("基本信息")
            }
            
            Section {
                TextField("API 地址", text: $config.baseURL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                
                TextField("模型名称", text: $config.model)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            } header: {
                Text("API 配置")
            } footer: {
                Text("根据不同服务商填写对应的模型名称，如 gpt-4o-mini、glm-4 等")
            }
            
            Section {
                SecureField("API Key", text: $apiKey)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            } header: {
                Text("认证")
            } footer: {
                Text("API Key 将安全存储在本地设备上")
            }
            
            Section {
                Stepper("Max Tokens: \(config.maxTokens)", value: $config.maxTokens, in: 100...4096, step: 100)
                
                VStack(alignment: .leading) {
                    Text("Temperature: \(config.temperature, specifier: "%.1f")")
                    Slider(value: $config.temperature, in: 0...2, step: 0.1)
                }
            } header: {
                Text("模型参数")
            } footer: {
                Text("Temperature 控制输出的随机性，值越高越有创意，值越低越确定性")
            }
        }
        .navigationTitle("配置详情")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("取消") {
                    onCancel()
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("保存") {
                    onSave(config, apiKey)
                }
                .disabled(config.name.isEmpty || config.baseURL.isEmpty)
            }
        }
    }
}

#Preview {
    NavigationStack {
        LLMConfigView(
            config: LLMConfiguration.zhipuDefaults,
            apiKey: "",
            onSave: { _, _ in },
            onCancel: {}
        )
    }
}
