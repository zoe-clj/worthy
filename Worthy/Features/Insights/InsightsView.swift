import SwiftUI
import SwiftData
import Charts

struct InsightsView: View {
    @Query private var allItems: [Item]
    
    private var activeItems: [Item] {
        allItems.filter { $0.status == .active }
    }
    
    private var totalValue: Double {
        activeItems.reduce(0) { $0 + $1.price }
    }
    
    private var expiringBeautyItems: [Item] {
        activeItems
            .filter { $0.space == .beauty && ($0.isExpiringSoon || $0.isExpired) }
            .sorted { ($0.daysUntilExpiry ?? 999) < ($1.daysUntilExpiry ?? 999) }
    }
    
    private var bestValueItems: [Item] {
        activeItems
            .filter { $0.price > 0 && $0.wearCount > 0 }
            .sorted { $0.costPerWear < $1.costPerWear }
            .prefix(5)
            .map { $0 }
    }
    
    private struct CategoryStat: Identifiable {
        let category: ItemCategory
        let count: Int
        var id: String { category.rawValue }
    }
    
    private var categoryStats: [CategoryStat] {
        let grouped = Dictionary(grouping: activeItems, by: \.category)
        return grouped
            .map { CategoryStat(category: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // 总览 KPI
                    HStack(spacing: 12) {
                        summaryCard(title: "在用单品", value: "\(activeItems.count) 件")
                        summaryCard(title: "资产总值", value: String(format: "¥%.0f", totalValue))
                        summaryCard(
                            title: "临期预警",
                            value: "\(expiringBeautyItems.count) 件",
                            tint: expiringBeautyItems.isEmpty ? WorthyTheme.sage : WorthyTheme.terracotta
                        )
                    }
                    
                    // 美妆临期预警卡
                    if !expiringBeautyItems.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("未来 30 天内需优先用完", systemImage: "exclamationmark.triangle.fill")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(WorthyTheme.terracotta)
                            
                            ForEach(expiringBeautyItems) { item in
                                NavigationLink {
                                    ItemDetailView(item: item)
                                } label: {
                                    HStack {
                                        Text(item.displayTitle)
                                            .font(.subheadline)
                                            .foregroundStyle(WorthyTheme.primaryText)
                                        Spacer()
                                        if let days = item.daysUntilExpiry {
                                            Text(days < 0 ? "已过期 \(-days) 天" : "剩 \(days) 天")
                                                .font(.caption.weight(.semibold))
                                                .foregroundStyle(WorthyTheme.terracotta)
                                        }
                                    }
                                    .padding(.vertical, 4)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .worthyCard()
                    }
                    
                    // 分类分布图（Apple 原生 Swift Charts）
                    if !categoryStats.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("品类分布")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(WorthyTheme.primaryText)
                            
                            Chart(categoryStats) { stat in
                                BarMark(
                                    x: .value("数量", stat.count),
                                    y: .value("品类", stat.category.title)
                                )
                                .foregroundStyle(WorthyTheme.sage.gradient)
                                .cornerRadius(6)
                            }
                            .frame(height: CGFloat(max(categoryStats.count * 34, 120)))
                        }
                        .worthyCard()
                    }
                    
                    // 回本之星 Top 5
                    VStack(alignment: .leading, spacing: 10) {
                        Text("回本之星 Top 5（单次成本最低）")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(WorthyTheme.primaryText)
                        
                        if bestValueItems.isEmpty {
                            Text("给单品填上价格并记录使用次数后，这里会展示你最物超所值的宝藏单品。")
                                .font(.footnote)
                                .foregroundStyle(WorthyTheme.secondaryText)
                        } else {
                            ForEach(Array(bestValueItems.enumerated()), id: \.element.id) { index, item in
                                NavigationLink {
                                    ItemDetailView(item: item)
                                } label: {
                                    HStack(spacing: 10) {
                                        Text("\(index + 1)")
                                            .font(.caption.weight(.bold))
                                            .foregroundStyle(.white)
                                            .frame(width: 22, height: 22)
                                            .background(index == 0 ? WorthyTheme.sage : WorthyTheme.secondaryText.opacity(0.6))
                                            .clipShape(Circle())
                                        
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(item.displayTitle)
                                                .font(.subheadline.weight(.medium))
                                                .foregroundStyle(WorthyTheme.primaryText)
                                            Text("已用 \(item.wearCount) 次 · 购入 ¥\(Int(item.price))")
                                                .font(.caption2)
                                                .foregroundStyle(WorthyTheme.secondaryText)
                                        }
                                        
                                        Spacer()
                                        
                                        Text(item.formattedCostPerWear)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(WorthyTheme.sage)
                                    }
                                    .padding(.vertical, 4)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .worthyCard()
                }
                .padding(16)
            }
            .background(WorthyTheme.background.ignoresSafeArea())
            .navigationTitle("洞察")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func summaryCard(title: String, value: String, tint: Color = WorthyTheme.primaryText) -> some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(WorthyTheme.secondaryText)
            Text(value)
                .font(.headline)
                .foregroundStyle(tint)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity)
        .worthyCard(padding: 12)
    }
}
