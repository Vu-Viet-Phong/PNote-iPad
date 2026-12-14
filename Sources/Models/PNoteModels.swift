import SwiftUI
import PencilKit

// MARK: - Paper Templates & Colors

enum PaperTemplate: String, CaseIterable, Codable, Identifiable {
    case blank, lined, wideLined, grid, dot
    case cornell, twoColumn, threeColumn, vocabSheet, flashcardGrid, errorLog
    case dailyPlanner, weeklyPlanner, eisenhower, kanban
    case coordinate, hexGrid, music

    var id: String { rawValue }

    var title: String {
        switch self {
        case .blank: return "Giấy trơn"
        case .lined: return "Kẻ ngang"
        case .wideLined: return "Kẻ thoáng"
        case .grid: return "Ô ly vuông"
        case .dot: return "Chấm bi"
        case .cornell: return "Cornell Notes"
        case .twoColumn: return "Chia 2 cột"
        case .threeColumn: return "Chia 3 cột"
        case .vocabSheet: return "Bảng Từ vựng"
        case .flashcardGrid: return "8 Flashcard"
        case .errorLog: return "Chữa lỗi sai"
        case .dailyPlanner: return "Lịch ngày"
        case .weeklyPlanner: return "Lịch tuần"
        case .eisenhower: return "Ma trận 4 ô"
        case .kanban: return "Kanban 3 cột"
        case .coordinate: return "Trục Oxy"
        case .hexGrid: return "Lục giác Hóa"
        case .music: return "Khuông nhạc"
        }
    }

    var category: String {
        switch self {
        case .blank, .lined, .wideLined, .grid, .dot: return "Cơ bản"
        case .cornell, .twoColumn, .threeColumn, .vocabSheet, .flashcardGrid, .errorLog: return "Học tập"
        case .dailyPlanner, .weeklyPlanner, .eisenhower, .kanban: return "Kế hoạch"
        case .coordinate, .hexGrid, .music: return "Chuyên dụng"
        }
    }
}

enum PaperColor: String, CaseIterable, Codable, Identifiable {
    case white, cream, vintage, softPink, peach, mint, lavender, sky, darkSlate, oledBlack

    var id: String { rawValue }

    var title: String {
        switch self {
        case .white: return "Trắng"
        case .cream: return "Vàng kem"
        case .vintage: return "Vintage"
        case .softPink: return "Hồng phấn"
        case .peach: return "Cam đào"
        case .mint: return "Xanh Mint"
        case .lavender: return "Tím phấn"
        case .sky: return "Xanh trời"
        case .darkSlate: return "Giấy tối"
        case .oledBlack: return "Đen OLED"
        }
    }

    var backgroundColor: Color {
        switch self {
        case .white: return Color(hex: "#FFFFFF")
        case .cream: return Color(hex: "#FDFBF3")
        case .vintage: return Color(hex: "#F4ECD8")
        case .softPink: return Color(hex: "#FFF5F7")
        case .peach: return Color(hex: "#FFF7ED")
        case .mint: return Color(hex: "#F2FCF6")
        case .lavender: return Color(hex: "#F8F5FF")
        case .sky: return Color(hex: "#F2F9FF")
        case .darkSlate: return Color(hex: "#1E2430")
        case .oledBlack: return Color(hex: "#09090B")
        }
    }

    var lineColor: Color {
        switch self {
        case .white: return Color(hex: "#CBD5E1")
        case .cream: return Color(hex: "#DDD3BE")
        case .vintage: return Color(hex: "#CEBEA0")
        case .softPink: return Color(hex: "#FBCFE8")
        case .peach: return Color(hex: "#FED7AA")
        case .mint: return Color(hex: "#BBF7D0")
        case .lavender: return Color(hex: "#DDD6FE")
        case .sky: return Color(hex: "#BAE6FD")
        case .darkSlate: return Color(hex: "#374151")
        case .oledBlack: return Color(hex: "#27272A")
        }
    }

    var accentColor: Color {
        switch self {
        case .white: return Color(hex: "#F87171")
        case .cream: return Color(hex: "#E07A5F")
        case .vintage: return Color(hex: "#B45309")
        case .softPink: return Color(hex: "#F472B6")
        case .peach: return Color(hex: "#FB923C")
        case .mint: return Color(hex: "#34D399")
        case .lavender: return Color(hex: "#A78BFA")
        case .sky: return Color(hex: "#38BDF8")
        case .darkSlate: return Color(hex: "#60A5FA")
        case .oledBlack: return Color(hex: "#A78BFA")
        }
    }

    var isDark: Bool {
        self == .darkSlate || self == .oledBlack
    }
}

enum PageOrientation: String, Codable, CaseIterable {
    case portrait, landscape

    var size: CGSize {
        switch self {
        case .portrait: return CGSize(width: 794, height: 1123)
        case .landscape: return CGSize(width: 1123, height: 794)
        }
    }
}

// MARK: - Cover Styles

struct CoverStyle: Identifiable {
    let id: String
    let name: String
    let badge: String
    let colors: [Color]

    static let presets: [CoverStyle] = [
        CoverStyle(id: "ocean", name: "Ocean Breeze", badge: "STUDY", colors: [Color(hex: "#2563EB"), Color(hex: "#38BDF8")]),
        CoverStyle(id: "sakura", name: "Sakura Pastel", badge: "NOTES", colors: [Color(hex: "#F9A8D4"), Color(hex: "#F472B6")]),
        CoverStyle(id: "matcha", name: "Matcha Cream", badge: "JOURNAL", colors: [Color(hex: "#86EFAC"), Color(hex: "#10B981")]),
        CoverStyle(id: "lavender", name: "Lavender Mist", badge: "CREATIVE", colors: [Color(hex: "#C4B5FD"), Color(hex: "#7C3AED")]),
        CoverStyle(id: "sunset", name: "Sunset Peach", badge: "PLANNER", colors: [Color(hex: "#FDBA74"), Color(hex: "#FB7185")]),
        CoverStyle(id: "navy", name: "Oxford Navy", badge: "MATH & SCI", colors: [Color(hex: "#0F172A"), Color(hex: "#1D4ED8")]),
        CoverStyle(id: "kraft", name: "Vintage Kraft", badge: "CLASSIC", colors: [Color(hex: "#D6B98C"), Color(hex: "#8D6E4C")]),
        CoverStyle(id: "forest", name: "Forest Deep", badge: "RESEARCH", colors: [Color(hex: "#064E3B"), Color(hex: "#10B981")]),
        CoverStyle(id: "violet", name: "Midnight Pro", badge: "PRO", colors: [Color(hex: "#1E1B4B"), Color(hex: "#7C3AED")]),
        CoverStyle(id: "coral", name: "Coral Studio", badge: "DESIGN", colors: [Color(hex: "#FB7185"), Color(hex: "#BE123C")]),
    ]
}

// MARK: - Rich Overlay Elements (Beyond GoodNotes!)

enum ElementKind: String, Codable {
    case text, math, callout, sticky, table, image
}

enum CalloutVariant: String, CaseIterable, Codable, Identifiable {
    case info, formula, tip, warning, important, vocab, quote
    var id: String { rawValue }

    var label: String {
        switch self {
        case .info: return "Định nghĩa"
        case .formula: return "Công thức"
        case .tip: return "Mẹo hay"
        case .warning: return "Lưu ý dễ sai"
        case .important: return "Trọng tâm thi"
        case .vocab: return "Từ vựng"
        case .quote: return "Trích dẫn"
        }
    }

    var icon: String {
        switch self {
        case .info: return "📘"
        case .formula: return "📐"
        case .tip: return "💡"
        case .warning: return "⚠️"
        case .important: return "🔥"
        case .vocab: return "✨"
        case .quote: return "❝"
        }
    }

    var bgHex: String {
        switch self {
        case .info: return "#EFF6FF"
        case .formula: return "#F5F3FF"
        case .tip: return "#ECFDF5"
        case .warning: return "#FFFBEB"
        case .important: return "#FFF1F2"
        case .vocab: return "#ECFEFF"
        case .quote: return "#F8FAFC"
        }
    }

    var accentHex: String {
        switch self {
        case .info: return "#3B82F6"
        case .formula: return "#8B5CF6"
        case .tip: return "#10B981"
        case .warning: return "#F59E0B"
        case .important: return "#F43F5E"
        case .vocab: return "#06B6D4"
        case .quote: return "#64748B"
        }
    }
}

enum CalloutBorderKind: String, CaseIterable, Codable, Identifiable {
    case leftBar, solid, dashed, ribbonTop, glow
    var id: String { rawValue }

    var title: String {
        switch self {
        case .leftBar: return "Viền trái đậm"
        case .solid: return "Viền kín"
        case .dashed: return "Nét đứt"
        case .ribbonTop: return "Thanh trên đỉnh"
        case .glow: return "Nổi khối sáng"
        }
    }
}

struct PageElement: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var kind: ElementKind
    var x: Double
    var y: Double
    var width: Double
    var height: Double

    // Text / Callout / Sticky / Math fields
    var title: String = ""
    var content: String = ""
    var fontSize: Double = 16
    var isBold: Bool = false
    var isItalic: Bool = false
    var textColorHex: String = "#1E293B"
    var bgColorHex: String = "#FFFFFF"
    var accentHex: String = "#3B82F6"
    var cornerRadius: Double = 14
    var highlighted: Bool = false

    // Callout specific
    var calloutVariant: CalloutVariant = .info
    var borderKind: CalloutBorderKind = .leftBar

    // Table specific
    var tableRows: [[String]] = []
    var tableHeaderHex: String = "#DBEAFE"
    var tableBorderHex: String = "#93C5FD"

    // Image specific (JPEG/PNG data)
    var imageData: Data? = nil
    var isPolaroid: Bool = true
}

// MARK: - Page & Notebook

struct NotePage: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String = "Trang mới"
    var template: PaperTemplate = .dot
    var paperColor: PaperColor = .cream
    var orientation: PageOrientation = .portrait
    var lineSpacing: Double = 26
    /// Native Apple PencilKit binary drawing data
    var drawingData: Data = Data()
    /// Optional imported PDF page raster (rendered via Apple PDFKit)
    var pdfImageData: Data? = nil
    var elements: [PageElement] = []
}

struct Notebook: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var folder: String
    var coverId: String
    var defaultTemplate: PaperTemplate
    var defaultPaperColor: PaperColor
    var defaultOrientation: PageOrientation
    var starred: Bool = false
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    var pages: [NotePage]
}

// MARK: - Color Hex Helper

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r, g, b, a: UInt64
        switch cleaned.count {
        case 6:
            (r, g, b, a) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF, 255)
        case 8:
            (r, g, b, a) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b, a) = (30, 41, 59, 255)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
