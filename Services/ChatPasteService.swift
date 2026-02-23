import Foundation
import UIKit

class ChatPasteService {
    static let shared = ChatPasteService()
    
    private init() {}
    
    func getClipboardContent() -> String? {
        let pasteboard = UIPasteboard.general
        return pasteboard.string
    }
    
    func hasClipboardContent() -> Bool {
        return UIPasteboard.general.hasStrings
    }
    
    func copyToClipboard(_ text: String) {
        UIPasteboard.general.string = text
    }
    
    func clearClipboard() {
        UIPasteboard.general.string = ""
    }
}
