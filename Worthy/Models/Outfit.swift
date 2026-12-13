import Foundation
import SwiftData

/// 穿搭拼图模板（支持二次编辑与重复打卡）
@Model
final class Outfit {
    var id: UUID = UUID()
    var title: String = ""
    var backgroundStyle: String = "paper_cream"
    var seasonsRaw: [String] = []
    var createdAt: Date = Date()
    
    /// 合成好的成品预览图（日历、列表、Widget 直接读取）
    @Attribute(.externalStorage) var renderedImageData: Data?
    
    @Relationship(deleteRule: .cascade, inverse: \OutfitPlacement.outfit)
    var placements: [OutfitPlacement]?
    
    @Relationship(deleteRule: .nullify, inverse: \WearLog.outfit)
    var wearLogs: [WearLog]?
    
    init(title: String = "", backgroundStyle: String = "paper_cream") {
        self.id = UUID()
        self.title = title
        self.backgroundStyle = backgroundStyle
        self.createdAt = Date()
    }
}

/// 画布中单品的位置与变换信息（0.0~1.0 归一化坐标，适配所有尺寸 iPhone）
@Model
final class OutfitPlacement {
    var id: UUID = UUID()
    var posX: Double = 0.5
    var posY: Double = 0.5
    var scale: Double = 1.0
    var rotationDegrees: Double = 0.0
    var zIndex: Int = 0
    
    var outfit: Outfit?
    var item: Item?
    
    init(
        posX: Double = 0.5,
        posY: Double = 0.5,
        scale: Double = 1.0,
        rotationDegrees: Double = 0.0,
        zIndex: Int = 0
    ) {
        self.id = UUID()
        self.posX = posX
        self.posY = posY
        self.scale = scale
        self.rotationDegrees = rotationDegrees
        self.zIndex = zIndex
    }
}

/// 每日穿搭打卡记录（可关联拼图、快速勾选单品、附带对镜自拍）
@Model
final class WearLog {
    var id: UUID = UUID()
    var date: Date = Date()
    var weatherNote: String = ""
    @Attribute(.externalStorage) var selfieImageData: Data?
    
    var outfit: Outfit?
    var items: [Item]?
    
    init(date: Date = Date(), weatherNote: String = "") {
        self.id = UUID()
        self.date = Calendar.current.startOfDay(for: date)
        self.weatherNote = weatherNote
    }
}
