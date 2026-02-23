import SwiftUI

@main
struct SmartReplyIntent: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            intent: GenerateReplyIntent.self,
            provider: ReplyProvider()
        ) { entry in
            SmartReplyIntentView(entry: entry)
        }
        .configurationDisplayName("生成回复")
        .description("根据聊天记录生成智能回复")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct SmartReplyIntentView: View {
    var entry: ReplyProvider.Entry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "wand.and.stars")
                    .foregroundColor(.purple)
                Text("智能回复")
                    .font(.headline)
            }
            
            if let reply = entry.reply, !reply.isEmpty {
                Text(reply)
                    .font(.subheadline)
                    .lineLimit(3)
                    .foregroundColor(.secondary)
            } else if entry.isLoading {
                HStack {
                    ProgressView()
                    Text("生成中...")
                        .font(.caption)
                }
            } else {
                Text("点击运行快捷指令")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
    }
}

@available(iOS 17.0, *)
#Preview(as: .systemSmall) {
    SmartReplyIntent()
} timeline: {
    ReplyEntry(date: Date(), reply: "好的，没问题！", isLoading: false)
    ReplyEntry(date: Date(), reply: nil, isLoading: true)
}
