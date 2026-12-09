import SwiftUI

/// 主题色系统，对应原版 Vyrbe 的「主题色」设置
enum AppTheme: String, CaseIterable, Identifiable, Codable {
    case purple, sakura, moss, celadon, orange, red, green, violet
    case yellow, mistBlue, olive, mint, slate, ochre, cyan, plain

    var id: String { rawValue }

    var name: String {
        switch self {
        case .purple: return "暮紫"
        case .sakura: return "樱粉"
        case .moss: return "松石"
        case .celadon: return "青瓷"
        case .orange: return "橙色"
        case .red: return "红色"
        case .green: return "绿色"
        case .violet: return "紫色"
        case .yellow: return "黄色"
        case .mistBlue: return "雾蓝"
        case .olive: return "橄榄"
        case .mint: return "薄荷"
        case .slate: return "石板"
        case .ochre: return "赭石"
        case .cyan: return "青色"
        case .plain: return "纯色"
        }
    }

    /// 主色
    var primary: Color {
        switch self {
        case .purple: return Color(hex: "#7B5CE6")
        case .sakura: return Color(hex: "#F178A6")
        case .moss: return Color(hex: "#2FB6A8")
        case .celadon: return Color(hex: "#5BBF9A")
        case .orange: return Color(hex: "#F08A3C")
        case .red: return Color(hex: "#E8503A")
        case .green: return Color(hex: "#4CAF50")
        case .violet: return Color(hex: "#8E5BE6")
        case .yellow: return Color(hex: "#E8B23A")
        case .mistBlue: return Color(hex: "#4E86C9")
        case .olive: return Color(hex: "#8A9A4B")
        case .mint: return Color(hex: "#5FC9B0")
        case .slate: return Color(hex: "#6B7A90")
        case .ochre: return Color(hex: "#C8863C")
        case .cyan: return Color(hex: "#2D9FD1")
        case .plain: return Color(hex: "#6E6E73")
        }
    }

    /// 渐变两端（取自主图标的紫→青）
    var gradientColors: [Color] {
        switch self {
        case .purple: return [Color(hex: "#5F45BE"), Color(hex: "#2D80C1"), Color(hex: "#3FEEFB")]
        case .sakura: return [Color(hex: "#B24592"), Color(hex: "#F15F79"), Color(hex: "#F7A07B")]
        case .moss: return [Color(hex: "#1E7A6E"), Color(hex: "#2FB6A8"), Color(hex: "#7FE3C0")]
        case .celadon: return [Color(hex: "#3C8D77"), Color(hex: "#5BBF9A"), Color(hex: "#B8E6C8")]
        case .orange: return [Color(hex: "#C65F1A"), Color(hex: "#F08A3C"), Color(hex: "#F7C16B")]
        case .red: return [Color(hex: "#A32E1E"), Color(hex: "#E8503A"), Color(hex: "#F58A6E")]
        case .green: return [Color(hex: "#2E7D32"), Color(hex: "#4CAF50"), Color(hex: "#9BE0A0")]
        case .violet: return [Color(hex: "#5B2C91"), Color(hex: "#8E5BE6"), Color(hex: "#C6A0F0")]
        case .yellow: return [Color(hex: "#B8860B"), Color(hex: "#E8B23A"), Color(hex: "#F7DE8A")]
        case .mistBlue: return [Color(hex: "#2C5A9E"), Color(hex: "#4E86C9"), Color(hex: "#9CC4EC")]
        case .olive: return [Color(hex: "#5E6B2E"), Color(hex: "#8A9A4B"), Color(hex: "#C2CE86")]
        case .mint: return [Color(hex: "#2E9C86"), Color(hex: "#5FC9B0"), Color(hex: "#B5EAD9")]
        case .slate: return [Color(hex: "#3E4A5C"), Color(hex: "#6B7A90"), Color(hex: "#AEBACB")]
        case .ochre: return [Color(hex: "#8C5A1E"), Color(hex: "#C8863C"), Color(hex: "#EDBE82")]
        case .cyan: return [Color(hex: "#1B6E96"), Color(hex: "#2D9FD1"), Color(hex: "#8FD8F0")]
        case .plain: return [Color(hex: "#4A4A4E"), Color(hex: "#6E6E73"), Color(hex: "#A0A0A5")]
        }
    }
}

/// 全局外观设置
final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    @Published var theme: AppTheme {
        didSet { UserDefaults.standard.set(theme.rawValue, forKey: "today.theme") }
    }
    @Published var fontSize: Int {
        didSet { UserDefaults.standard.set(fontSize, forKey: "today.fontsize") }
    }
    @Published var blurCover: Bool {
        didSet { UserDefaults.standard.set(blurCover, forKey: "today.blurcover") }
    }

    private init() {
        let raw = UserDefaults.standard.string(forKey: "today.theme") ?? ""
        theme = AppTheme(rawValue: raw) ?? .purple
        let fs = UserDefaults.standard.integer(forKey: "today.fontsize")
        fontSize = fs == 0 ? 1 : fs
        blurCover = UserDefaults.standard.bool(forKey: "today.blurcover")
    }
}

// MARK: - Color 十六进制支持
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB,
                  red: Double(r) / 255,
                  green: Double(g) / 255,
                  blue: Double(b) / 255,
                  opacity: Double(a) / 255)
    }
}

/// 主题渐变背景
struct ThemeGradient: ViewModifier {
    @EnvironmentObject var settings: AppSettings
    var opacity: Double = 1.0
    func body(content: Content) -> some View {
        content.background(
            LinearGradient(colors: settings.theme.gradientColors.map { $0.opacity(opacity) },
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
    }
}

extension View {
    func themeGradient(_ opacity: Double = 1.0) -> some View {
        modifier(ThemeGradient(opacity: opacity))
    }
}
