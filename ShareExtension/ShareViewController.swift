import UIKit
import Social
import UniformTypeIdentifiers

class ShareViewController: UIViewController {
    
    private let storage = SecureStorage.shared
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .systemBackground
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20)
        ])
        
        // Loading indicator
        let activityIndicator = UIActivityIndicatorView(style: .large)
        activityIndicator.startAnimating()
        stackView.addArrangedSubview(activityIndicator)
        
        let label = UILabel()
        label.text = "正在生成回复..."
        label.textAlignment = .center
        stackView.addArrangedSubview(label)
        
        // Process the shared content
        processSharedContent()
    }
    
    private func processSharedContent() {
        guard let extensionItem = extensionContext?.inputItems.first as? NSExtensionItem,
              let attachments = extensionItem.attachments else {
            showError("无法获取分享内容")
            return
        }
        
        // Try to get text content
        for attachment in attachments {
            if attachment.hasItemConformingToTypeIdentifier(UTType.plainText.identifier) {
                attachment.loadItem(forTypeIdentifier: UTType.plainText.identifier) { [weak self] item, error in
                    DispatchQueue.main.async {
                        if let text = item as? String {
                            self?.generateReply(from: text)
                        } else {
                            self?.showError("无法读取文本内容")
                        }
                    }
                }
                return
            }
        }
        
        showError("不支持的内容类型")
    }
    
    private func generateReply(from content: String) {
        // Get config and persona
        let configs = storage.loadConfigurations()
        guard let selectedId = storage.getSelectedConfigId(),
              let config = configs.first(where: { $0.id == selectedId }),
              let apiKey = storage.getAPIKey(for: config.id), !apiKey.isEmpty else {
            showError("请先在主应用中配置API密钥")
            return
        }
        
        let personas = storage.loadPersonas()
        guard let personaId = storage.getSelectedPersonaId(),
              let persona = personas.first(where: { $0.id == personaId }) else {
            showError("请先在主应用中选择人物形象")
            return
        }
        
        var finalConfig = config
        finalConfig.apiKey = apiKey
        
        Task {
            do {
                let llmService = LLMService.shared
                let reply = try await llmService.generateReply(
                    chatContent: content,
                    config: finalConfig,
                    persona: persona
                )
                
                // Copy to clipboard
                UIPasteboard.general.string = reply
                
                await MainActor.run {
                    self.showSuccess(reply: reply)
                }
            } catch {
                await MainActor.run {
                    self.showError("生成失败: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func showSuccess(reply: String) {
        view.subviews.forEach { $0.removeFromSuperview() }
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20)
        ])
        
        let icon = UIImageView(image: UIImage(systemName: "checkmark.circle.fill"))
        icon.tintColor = .systemGreen
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.widthAnchor.constraint(equalToConstant: 60).isActive = true
        icon.heightAnchor.constraint(equalToConstant: 60).isActive = true
        stackView.addArrangedSubview(icon)
        
        let label = UILabel()
        label.text = "回复已生成并复制到剪贴板！"
        label.textAlignment = .center
        label.numberOfLines = 0
        stackView.addArrangedSubview(label)
        
        let replyLabel = UILabel()
        replyLabel.text = "「\(reply)」"
        replyLabel.textAlignment = .center
        replyLabel.textColor = .secondaryLabel
        replyLabel.numberOfLines = 3
        stackView.addArrangedSubview(replyLabel)
        
        let button = UIButton(type: .system)
        button.setTitle("关闭", for: .normal)
        button.addTarget(self, action: #selector(closeExtension), for: .touchUpInside)
        stackView.addArrangedSubview(button)
        
        // Auto close after 3 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            self?.closeExtension()
        }
    }
    
    private func showError(_ message: String) {
        view.subviews.forEach { $0.removeFromSuperview() }
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -20)
        ])
        
        let icon = UIImageView(image: UIImage(systemName: "exclamationmark.triangle.fill"))
        icon.tintColor = .systemOrange
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.widthAnchor.constraint(equalToConstant: 60).isActive = true
        icon.heightAnchor.constraint(equalToConstant: 60).isActive = true
        stackView.addArrangedSubview(icon)
        
        let label = UILabel()
        label.text = message
        label.textAlignment = .center
        label.numberOfLines = 0
        stackView.addArrangedSubview(label)
        
        let button = UIButton(type: .system)
        button.setTitle("关闭", for: .normal)
        button.addTarget(self, action: #selector(closeExtension), for: .touchUpInside)
        stackView.addArrangedSubview(button)
    }
    
    @objc private func closeExtension() {
        extensionContext?.completeRequest(returningItems: nil)
    }
}
