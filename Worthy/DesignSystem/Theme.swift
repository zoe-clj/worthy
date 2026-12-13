import SwiftUI

enum WorthyTheme {
    /// 温暖奶油白主背景
    static let background = Color(hex: "#FAF8F5")
    /// 纯白卡片面
    static let card = Color.white
    /// 浅暖米画布/图片托底
    static let imageSurface = Color(hex: "#F4F0EA")
    /// 炭黑主文字
    static let primaryText = Color(hex: "#1E1E1E")
    /// 暖灰辅助文字
    static let secondaryText = Color(hex: "#8C867E")
    /// 莫兰迪鼠尾草绿（回本 / 状态良好 / 主强调色）
    static let sage = Color(hex: "#7A9A8B")
    /// 柔陶土红（美妆临期 / 闲置预警）
    static let terracotta = Color(hex: "#D47A6A")
    /// 极淡暖灰分割线
    static let divider = Color(hex: "#EAE5DD")
    
    static let cardRadius: CGFloat = 18
    static let chipRadius: CGFloat = 12
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r, g, b: UInt64
        switch cleaned.count {
        case 6:
            (r, g, b) = (int >> 16, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (255, 255, 255)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255.0,
            green: Double(g) / 255.0,
            blue: Double(b) / 255.0,
            opacity: 1.0
        )
    }
}

struct WorthyCardModifier: ViewModifier {
    var padding: CGFloat = 14
    
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(WorthyTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: WorthyTheme.cardRadius, style: .continuous))
            .shadow(color: Color.black.opacity(0.035), radius: 10, x: 0, y: 4)
    }
}

extension View {
    func worthyCard(padding: CGFloat = 14) -> some View {
        modifier(WorthyCardModifier(padding: padding))
    }
}
