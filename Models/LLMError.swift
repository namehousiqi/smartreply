import Foundation

enum LLMError: LocalizedError {
    case invalidAPIKey
    case networkError(Error)
    case invalidResponse
    case rateLimitExceeded
    case serverError(Int, String)
    case decodingError(Error)
    case emptyResponse
    case configurationMissing
    
    var errorDescription: String? {
        switch self {
        case .invalidAPIKey:
            return "API密钥无效，请检查配置"
        case .networkError(let error):
            return "网络错误: \(error.localizedDescription)"
        case .invalidResponse:
            return "API响应格式错误"
        case .rateLimitExceeded:
            return "请求频率超限，请稍后重试"
        case .serverError(let code, let message):
            return "服务器错误 (\(code)): \(message)"
        case .decodingError:
            return "响应解析失败"
        case .emptyResponse:
            return "API返回空响应"
        case .configurationMissing:
            return "请先配置API密钥"
        }
    }
}
