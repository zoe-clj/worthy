import Foundation
import SwiftData
import UIKit

/// 开发与首次演示用：一键生成极简示例数据（方便模拟器体验全流程）
enum SampleDataSeeder {
    static func seed(into context: ModelContext) {
        let now = Date()
        let cal = Calendar.current
        
        let coat = Item(
            space: .wardrobe,
            name: "双面羊绒长款大衣",
            category: .outerwear,
            brand: "COS",
            price: 1890,
            purchaseDate: cal.date(byAdding: .month, value: -8, to: now) ?? now,
            primaryColorHex: "#D9C7B2",
            colorGroup: .beige
        )
        coat.wearCount = 42
        coat.size = "S"
        coat.seasonsRaw = ["autumn", "winter"]
        coat.lastWornDate = cal.date(byAdding: .day, value: -2, to: now)
        attachPlaceholderImage(to: coat, symbol: "jacket.fill", hex: "#D9C7B2")
        
        let shirt = Item(
            space: .wardrobe,
            name: "法式真丝白衬衫",
            category: .top,
            brand: "Massimo Dutti",
            price: 590,
            purchaseDate: cal.date(byAdding: .month, value: -5, to: now) ?? now,
            primaryColorHex: "#F4F1EA",
            colorGroup: .white
        )
        shirt.wearCount = 26
        shirt.size = "S"
        shirt.seasonsRaw = ["spring", "autumn"]
        attachPlaceholderImage(to: shirt, symbol: "tshirt.fill", hex: "#DDD7CC")
        
        let dress = Item(
            space: .wardrobe,
            name: "鼠尾草绿醋酸连衣裙",
            category: .dress,
            brand: "Simple Retro",
            price: 460,
            purchaseDate: cal.date(byAdding: .month, value: -6, to: now) ?? now,
            primaryColorHex: "#7A9A8B",
            colorGroup: .green
        )
        dress.wearCount = 12
        dress.size = "M"
        dress.seasonsRaw = ["spring", "summer"]
        attachPlaceholderImage(to: dress, symbol: "figure.stand.dress", hex: "#7A9A8B")
        
        let bag = Item(
            space: .wardrobe,
            name: "复古托特通勤包",
            category: .bag,
            brand: "Songmont",
            price: 1580,
            purchaseDate: cal.date(byAdding: .month, value: -10, to: now) ?? now,
            primaryColorHex: "#7C5844",
            colorGroup: .brown
        )
        bag.wearCount = 85
        attachPlaceholderImage(to: bag, symbol: "handbag.fill", hex: "#7C5844")
        
        // 美妆示例（含 1 个即将过期单品，用于测试临期预警）
        let serum = Item(
            space: .beauty,
            name: "小黑瓶肌底精华",
            category: .skincare,
            brand: "Lancôme",
            price: 780,
            purchaseDate: cal.date(byAdding: .month, value: -7, to: now) ?? now,
            primaryColorHex: "#2F2E2C",
            colorGroup: .black
        )
        serum.isOpened = true
        serum.openedDate = cal.date(byAdding: .day, value: -162, to: now)
        serum.paoMonths = 6 // 即将到期（约剩 18 天）
        serum.rating = .holyGrail
        serum.wearCount = 90
        attachPlaceholderImage(to: serum, symbol: "drop.fill", hex: "#4A4845")
        
        let lipstick = Item(
            space: .beauty,
            name: "丝绒哑光唇釉",
            category: .lip,
            brand: "Armani",
            price: 350,
            purchaseDate: cal.date(byAdding: .month, value: -3, to: now) ?? now,
            primaryColorHex: "#C45B56",
            colorGroup: .red
        )
        lipstick.shadeName = "#405 烂番茄"
        lipstick.isOpened = true
        lipstick.openedDate = cal.date(byAdding: .month, value: -2, to: now)
        lipstick.paoMonths = 12
        lipstick.rating = .holyGrail
        lipstick.wearCount = 31
        attachPlaceholderImage(to: lipstick, symbol: "mouth.fill", hex: "#C45B56")
        
        let perfume = Item(
            space: .beauty,
            name: "鼠尾草与海盐香水",
            category: .fragrance,
            brand: "Jo Malone",
            price: 680,
            purchaseDate: cal.date(byAdding: .month, value: -4, to: now) ?? now,
            primaryColorHex: "#E5D5C0",
            colorGroup: .beige
        )
        perfume.isOpened = true
        perfume.openedDate = cal.date(byAdding: .month, value: -4, to: now)
        perfume.paoMonths = 24
        perfume.rating = .holyGrail
        perfume.wearCount = 48
        attachPlaceholderImage(to: perfume, symbol: "aqi.medium", hex: "#C9B79C")
        
        let sunscreen = Item(
            space: .beauty,
            name: "清透防晒乳",
            category: .skincare,
            brand: "EltaMD",
            price: 218,
            purchaseDate: cal.date(byAdding: .month, value: -6, to: now) ?? now,
            primaryColorHex: "#E8C97A",
            colorGroup: .yellow
        )
        sunscreen.isOpened = true
        sunscreen.openedDate = cal.date(byAdding: .day, value: -171, to: now)
        sunscreen.paoMonths = 6 // 约剩 9 天
        sunscreen.rating = .neutral
        sunscreen.wearCount = 35
        attachPlaceholderImage(to: sunscreen, symbol: "sun.max.fill", hex: "#D6B05B")
        
        [coat, shirt, dress, bag, serum, lipstick, perfume, sunscreen].forEach {
            context.insert($0)
        }
        try? context.save()
    }
    
    private static func attachPlaceholderImage(to item: Item, symbol: String, hex: String) {
        let size = CGSize(width: 300, height: 300)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = false
        
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        let image = renderer.image { _ in
            let tint = UIColor(hex: hex)
            let config = UIImage.SymbolConfiguration(pointSize: 112, weight: .light)
            if let sym = UIImage(systemName: symbol, withConfiguration: config)?.withTintColor(tint, renderingMode: .alwaysOriginal) {
                let symSize = sym.size
                let rect = CGRect(
                    x: (size.width - symSize.width) / 2,
                    y: (size.height - symSize.height) / 2,
                    width: symSize.width,
                    height: symSize.height
                )
                sym.draw(in: rect)
            }
        }
        let data = image.pngData()
        item.imageData = data
        item.thumbnailData = data
    }
}

private extension UIColor {
    convenience init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r = CGFloat((int >> 16) & 0xFF) / 255.0
        let g = CGFloat((int >> 8) & 0xFF) / 255.0
        let b = CGFloat(int & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
}
