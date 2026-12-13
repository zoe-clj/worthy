import UIKit
import Vision
import CoreImage

struct ProcessedItemImage {
    let cutoutImage: UIImage       // 抠好图并裁边的主图
    let imageData: Data            // 压缩后的主图数据（存 SwiftData）
    let thumbnailData: Data        // 300px 缩略图数据（列表高速滚动用）
    let primaryColorHex: String    // 主色调 Hex，如 "#E5D5C0"
    let colorGroup: ColorGroup     // 归类色系
}

enum ImageProcessor {
    private static let ciContext = CIContext(options: [.useSoftwareRenderer: false])
    
    /// 一键执行：规范方向 -> Vision 自动抠图并裁边 -> 提取主色 -> 双尺寸压缩
    static func process(_ original: UIImage, removeBackground: Bool = true) async -> ProcessedItemImage {
        await Task.detached(priority: .userInitiated) {
            let normalized = normalizeAndResize(original, maxDimension: 1400)
            
            let finalImage: UIImage
            if removeBackground, let matted = try? performForegroundMatting(on: normalized) {
                finalImage = matted
            } else {
                finalImage = normalized
            }
            
            let mainImage = normalizeAndResize(finalImage, maxDimension: 1024)
            let thumbImage = normalizeAndResize(finalImage, maxDimension: 300)
            
            let (hex, group) = extractDominantColor(from: thumbImage)
            
            let mainData = mainImage.heicData() ?? mainImage.pngData() ?? Data()
            let thumbData = thumbImage.heicData() ?? thumbImage.pngData() ?? Data()
            
            return ProcessedItemImage(
                cutoutImage: mainImage,
                imageData: mainData,
                thumbnailData: thumbData,
                primaryColorHex: hex,
                colorGroup: group
            )
        }.value
    }
    
    // MARK: - 1. iOS 17+ 原生主体抠图（离线零成本）
    private static func performForegroundMatting(on image: UIImage) throws -> UIImage? {
        guard let cgImage = image.cgImage else { return nil }
        let inputCI = CIImage(cgImage: cgImage)
        
        let request = VNGenerateForegroundInstanceMaskRequest()
        let handler = VNImageRequestHandler(ciImage: inputCI, options: [:])
        try handler.perform([request])
        
        guard let observation = request.results?.first,
              !observation.allInstances.isEmpty else {
            return nil
        }
        
        let maskedBuffer = try observation.generateMaskedImage(
            ofInstances: observation.allInstances,
            from: handler,
            croppedToInstancesExtent: true
        )
        
        let outputCI = CIImage(cvPixelBuffer: maskedBuffer)
        guard let outCG = ciContext.createCGImage(outputCI, from: outputCI.extent) else {
            return nil
        }
        return UIImage(cgImage: outCG)
    }
    
    // MARK: - 2. 方向规范化 & 等比缩放
    static func normalizeAndResize(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let size = image.size
        guard size.width > 0, size.height > 0 else { return image }
        
        let longest = max(size.width, size.height)
        let ratio = longest > maxDimension ? (maxDimension / longest) : 1.0
        let targetSize = CGSize(width: max(1, floor(size.width * ratio)), height: max(1, floor(size.height * ratio)))
        
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = false
        
        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
    
    // MARK: - 3. 跳过透明像素的精准主色提取
    static func extractDominantColor(from image: UIImage) -> (hex: String, group: ColorGroup) {
        let sampleSize = 32
        var pixels = [UInt8](repeating: 0, count: sampleSize * sampleSize * 4)
        
        guard let cgImage = image.cgImage,
              let ctx = CGContext(
                data: &pixels,
                width: sampleSize,
                height: sampleSize,
                bitsPerComponent: 8,
                bytesPerRow: sampleSize * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
              ) else {
            return ("#F8F7F4", .white)
        }
        
        ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: sampleSize, height: sampleSize))
        
        struct Bucket { var count = 0; var rSum = 0; var gSum = 0; var bSum = 0 }
        var buckets: [Int: Bucket] = [:]
        
        for i in stride(from: 0, to: pixels.count, by: 4) {
            let a = Int(pixels[i + 3])
            guard a > 180 else { continue }
            
            let r = min(255, Int(pixels[i]) * 255 / a)
            let g = min(255, Int(pixels[i + 1]) * 255 / a)
            let b = min(255, Int(pixels[i + 2]) * 255 / a)
            
            let key = ((r >> 4) << 8) | ((g >> 4) << 4) | (b >> 4)
            var bucket = buckets[key, default: Bucket()]
            bucket.count += 1
            bucket.rSum += r
            bucket.gSum += g
            bucket.bSum += b
            buckets[key] = bucket
        }
        
        guard let top = buckets.values.max(by: { $0.count < $1.count }), top.count > 0 else {
            return ("#F8F7F4", .white)
        }
        
        let avgR = CGFloat(top.rSum / top.count) / 255.0
        let avgG = CGFloat(top.gSum / top.count) / 255.0
        let avgB = CGFloat(top.bSum / top.count) / 255.0
        
        let hex = String(format: "#%02X%02X%02X", Int(avgR * 255), Int(avgG * 255), Int(avgB * 255))
        let group = classifyColor(r: avgR, g: avgG, b: avgB)
        return (hex, group)
    }
    
    // MARK: - 4. HSB 色系归类
    private static func classifyColor(r: CGFloat, g: CGFloat, b: CGFloat) -> ColorGroup {
        let uiColor = UIColor(red: r, green: g, blue: b, alpha: 1.0)
        var h: CGFloat = 0, s: CGFloat = 0, v: CGFloat = 0, a: CGFloat = 0
        uiColor.getHue(&h, saturation: &s, brightness: &v, alpha: &a)
        
        if v < 0.20 { return .black }
        if s < 0.12 {
            return v > 0.85 ? .white : .gray
        }
        
        let hueDeg = h * 360.0
        if hueDeg >= 20 && hueDeg <= 55 {
            if s < 0.38 && v > 0.72 { return .beige }
            if v < 0.62 { return .brown }
        }
        
        switch hueDeg {
        case 0..<15, 340...360: return (s < 0.45 && v > 0.70) ? .pink : .red
        case 15..<42:           return .orange
        case 42..<68:           return .yellow
        case 68..<165:          return .green
        case 165..<255:         return .blue
        case 255..<310:         return .purple
        default:                return .pink
        }
    }
}
