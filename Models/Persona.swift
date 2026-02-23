import Foundation

struct Persona: Codable, Identifiable, Equatable {
    var id: UUID
    var name: String
    var description: String
    var prompt: String
    var tone: Tone
    var replyLength: ReplyLength
    
    enum Tone: String, Codable, CaseIterable, Identifiable {
        case formal = "正式"
        case casual = "随意"
        case humorous = "幽默"
        case empathetic = "共情"
        case witty = "机智"
        
        var id: String { rawValue }
    }
    
    enum ReplyLength: String, Codable, CaseIterable, Identifiable {
        case short = "短"
        case medium = "中"
        case long = "长"
        
        var id: String { rawValue }
        
        var tokenHint: Int {
            switch self {
            case .short: return 50
            case .medium: return 150
            case .long: return 300
            }
        }
    }
    
    init(
        id: UUID = UUID(),
        name: String,
        description: String,
        prompt: String,
        tone: Tone,
        replyLength: ReplyLength
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.prompt = prompt
        self.tone = tone
        self.replyLength = replyLength
    }
    
    static let defaultPersonas: [Persona] = [
        Persona(
            name: "高情商达人",
            description: "善于理解情感，给出温暖体贴的回复",
            prompt: "你是一个情商超高的聊天高手，善于理解对方情感，给出温暖、体贴、恰当的回复。回复要自然、流畅、恰到好处。避免冷漠或敷衍的回答。",
            tone: .empathetic,
            replyLength: .medium
        ),
        Persona(
            name: "职场精英",
            description: "专业、干练、逻辑清晰",
            prompt: "你是一个职场精英，回复要专业、干练、逻辑清晰。善于给出建设性意见和解决方案。语言简洁有力，避免冗余。",
            tone: .formal,
            replyLength: .medium
        ),
        Persona(
            name: "幽默大师",
            description: "轻松幽默，妙语连珠",
            prompt: "你是一个幽默大师，善于用轻松诙谐的方式回复。让聊天充满乐趣，但不失礼貌。避免刻薄或冒犯。",
            tone: .humorous,
            replyLength: .short
        ),
        Persona(
            name: "共情专家",
            description: "深度理解，温柔回应",
            prompt: "你是一个共情专家，擅长倾听和理解他人的情绪。用温柔、理解的语言回应，让对方感到被真正理解和接纳。",
            tone: .empathetic,
            replyLength: .medium
        ),
        Persona(
            name: "理性分析",
            description: "逻辑严密，客观冷静",
            prompt: "你是一个理性分析者，回答问题逻辑严密、客观冷静。善于分析问题，给出有理有据的回复。",
            tone: .formal,
            replyLength: .long
        ),
        Persona(
            name: "嘴替达人",
            description: "犀利到位，帮您说话",
            prompt: "你是用户的嘴替，擅长说出用户想说的话。回复要犀利到位，一针见血，但要有理有据。不过于激进。",
            tone: .witty,
            replyLength: .medium
        )
    ]
}
