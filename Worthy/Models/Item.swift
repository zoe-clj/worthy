import Foundation
import SwiftData
import SwiftUI

// MARK: - 业务枚举

enum ItemSpace: String, CaseIterable, Codable, Identifiable {
    case wardrobe
    case beauty
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .wardrobe: return "衣橱"
        case .beauty: return "梳妆台"
        }
    }
    
    var iconName: String {
        switch self {
        case .wardrobe: return "hanger"
        case .beauty: return "sparkles"
        }
    }
}

enum ItemStatus: String, CaseIterable, Codable, Identifiable {
    case active
    case wishlist
    case retired
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .active: return "使用中"
        case .wishlist: return "心愿单"
        case .retired: return "已退役"
        }
    }
}

enum ItemCategory: String, CaseIterable, Codable, Identifiable {
    // 衣橱品类
    case top
    case dress
    case bottom
    case outerwear
    case shoes
    case bag
    case accessory
    
    // 美妆梳妆台品类
    case skincare
    case base
    case lip
    case eye
    case cheek
    case fragrance
    case bodycare
    
    var id: String { rawValue }
    
    var space: ItemSpace {
        switch self {
        case .top, .dress, .bottom, .outerwear, .shoes, .bag, .accessory:
            return .wardrobe
        case .skincare, .base, .lip, .eye, .cheek, .fragrance, .bodycare:
            return .beauty
        }
    }
    
    var title: String {
        switch self {
        case .top: return "上衣"
        case .dress: return "裙装"
        case .bottom: return "下装"
        case .outerwear: return "外套"
        case .shoes: return "鞋履"
        case .bag: return "包袋"
        case .accessory: return "配饰"
        case .skincare: return "护肤"
        case .base: return "底妆"
        case .lip: return "唇妆"
        case .eye: return "眼妆"
        case .cheek: return "腮红修容"
        case .fragrance: return "香水"
        case .bodycare: return "个护"
        }
    }
    
    var iconName: String {
        switch self {
        case .top: return "tshirt"
        case .dress: return "figure.stand.dress"
        case .bottom: return "lines.measurement.vertical"
        case .outerwear: return "jacket"
        case .shoes: return "shoe"
        case .bag: return "handbag"
        case .accessory: return "eyeglasses"
        case .skincare: return "drop"
        case .base: return "circle.lefthalf.filled"
        case .lip: return "mouth"
        case .eye: return "eye"
        case .cheek: return "sun.min"
        case .fragrance: return "aqi.medium"
        case .bodycare: return "bubbles.and.sparkles"
        }
    }
    
    static func categories(for space: ItemSpace) -> [ItemCategory] {
        allCases.filter { $0.space == space }
    }
}

enum ItemSeason: String, CaseIterable, Codable, Identifiable {
    case spring, summer, autumn, winter
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .spring: return "春"
        case .summer: return "夏"
        case .autumn: return "秋"
        case .winter: return "冬"
        }
    }
}

enum ColorGroup: String, CaseIterable, Codable, Identifiable {
    case white, beige, brown, gray, black, pink, red, orange, yellow, green, blue, purple
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .white: return "白"
        case .beige: return "米杏"
        case .brown: return "棕咖"
        case .gray: return "灰"
        case .black: return "黑"
        case .pink: return "粉"
        case .red: return "红"
        case .orange: return "橘"
        case .yellow: return "黄"
        case .green: return "绿"
        case .blue: return "蓝"
        case .purple: return "紫"
        }
    }
    
    var swatchHex: String {
        switch self {
        case .white: return "#F8F7F4"
        case .beige: return "#E5D5C0"
        case .brown: return "#8D6A54"
        case .gray: return "#A5A39E"
        case .black: return "#262523"
        case .pink: return "#E6B8BE"
        case .red: return "#C45B56"
        case .orange: return "#DE8E63"
        case .yellow: return "#E6C775"
        case .green: return "#7A9A8B"
        case .blue: return "#7B98B3"
        case .purple: return "#A48FB3"
        }
    }
    
    var sortIndex: Int {
        Self.allCases.firstIndex(of: self) ?? 0
    }
}

enum BeautyRating: Int, CaseIterable, Identifiable {
    case unrated = 0
    case avoid = 1
    case neutral = 2
    case holyGrail = 3
    
    var id: Int { rawValue }
    
    var title: String {
        switch self {
        case .unrated: return "未评"
        case .avoid: return "黑榜避雷"
        case .neutral: return "中规中矩"
        case .holyGrail: return "红榜必回购"
        }
    }
}

// MARK: - SwiftData 主表（严格遵循 CloudKit 兼容规范）

@Model
final class Item {
    var id: UUID = UUID()
    var spaceRaw: String = ItemSpace.wardrobe.rawValue
    var statusRaw: String = ItemStatus.active.rawValue
    
    // 基础档案
    var name: String = ""
    var categoryRaw: String = ItemCategory.top.rawValue
    var brand: String = ""
    var price: Double = 0.0
    var purchaseDate: Date = Date()
    var notes: String = ""
    var createdAt: Date = Date()
    
    // 视觉与图片
    var primaryColorHex: String = "#F8F7F4"
    var colorGroupRaw: String = ColorGroup.white.rawValue
    @Attribute(.externalStorage) var imageData: Data?
    @Attribute(.externalStorage) var thumbnailData: Data?
    
    // 衣橱专属字段
    var seasonsRaw: [String] = []
    var size: String = ""
    var wearCount: Int = 0
    var lastWornDate: Date?
    
    // 美妆专属字段
    var isOpened: Bool = false
    var openedDate: Date?
    var paoMonths: Int?
    var expirationDate: Date?
    var shadeName: String = ""
    var ratingRaw: Int = BeautyRating.unrated.rawValue
    
    // 退役 / 空瓶记录
    var retiredDate: Date?
    var retireReason: String = ""
    
    // 关联关系（CloudKit 要求必须为 Optional）
    @Relationship(deleteRule: .cascade, inverse: \OutfitPlacement.item)
    var placements: [OutfitPlacement]?
    
    @Relationship(inverse: \WearLog.items)
    var wearLogs: [WearLog]?
    
    init(
        space: ItemSpace = .wardrobe,
        status: ItemStatus = .active,
        name: String = "",
        category: ItemCategory = .top,
        brand: String = "",
        price: Double = 0.0,
        purchaseDate: Date = Date(),
        primaryColorHex: String = "#F8F7F4",
        colorGroup: ColorGroup = .white
    ) {
        self.id = UUID()
        self.spaceRaw = space.rawValue
        self.statusRaw = status.rawValue
        self.name = name
        self.categoryRaw = category.rawValue
        self.brand = brand
        self.price = price
        self.purchaseDate = purchaseDate
        self.primaryColorHex = primaryColorHex
        self.colorGroupRaw = colorGroup.rawValue
        self.createdAt = Date()
    }
}

// MARK: - 便捷计算属性

extension Item {
    var space: ItemSpace {
        get { ItemSpace(rawValue: spaceRaw) ?? .wardrobe }
        set { spaceRaw = newValue.rawValue }
    }
    
    var status: ItemStatus {
        get { ItemStatus(rawValue: statusRaw) ?? .active }
        set { statusRaw = newValue.rawValue }
    }
    
    var category: ItemCategory {
        get { ItemCategory(rawValue: categoryRaw) ?? (space == .wardrobe ? .top : .skincare) }
        set { categoryRaw = newValue.rawValue }
    }
    
    var colorGroup: ColorGroup {
        get { ColorGroup(rawValue: colorGroupRaw) ?? .white }
        set { colorGroupRaw = newValue.rawValue }
    }
    
    var rating: BeautyRating {
        get { BeautyRating(rawValue: ratingRaw) ?? .unrated }
        set { ratingRaw = newValue.rawValue }
    }
    
    /// 单次使用成本（至少按 1 次计算，避免除以 0）
    var costPerWear: Double {
        guard price > 0 else { return 0 }
        return price / Double(max(wearCount, 1))
    }
    
    var formattedCostPerWear: String {
        guard price > 0 else { return "未填价格" }
        if costPerWear >= 100 {
            return String(format: "¥%.0f/次", costPerWear)
        }
        return String(format: "¥%.1f/次", costPerWear)
    }
    
    /// 美妆最终有效过期日：取「未开封保质期」与「开封日 + PAO月数」中较早者
    var effectiveExpiryDate: Date? {
        var candidates: [Date] = []
        if let expirationDate {
            candidates.append(expirationDate)
        }
        if isOpened, let openedDate, let paoMonths, paoMonths > 0,
           let paoExpiry = Calendar.current.date(byAdding: .month, value: paoMonths, to: openedDate) {
            candidates.append(paoExpiry)
        }
        return candidates.min()
    }
    
    /// 距离过期的剩余天数（负数表示已过期）
    var daysUntilExpiry: Int? {
        guard let target = effectiveExpiryDate else { return nil }
        let start = Calendar.current.startOfDay(for: Date())
        let end = Calendar.current.startOfDay(for: target)
        return Calendar.current.dateComponents([.day], from: start, to: end).day
    }
    
    var isExpired: Bool {
        guard let days = daysUntilExpiry else { return false }
        return days < 0
    }
    
    var isExpiringSoon: Bool {
        guard let days = daysUntilExpiry else { return false }
        return days >= 0 && days <= 30
    }
    
    var displayTitle: String {
        if !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return name
        }
        if !brand.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "\(brand) \(category.title)"
        }
        return category.title
    }
}
