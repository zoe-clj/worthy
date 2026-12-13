import SwiftUI
import SwiftData

struct GalleryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Item.createdAt, order: .reverse) private var allItems: [Item]
    
    @Binding var selectedSpace: ItemSpace
    var onTapAdd: () -> Void
    
    @State private var selectedStatus: ItemStatus = .active
    @State private var selectedCategory: ItemCategory?
    @State private var isColorWallMode = false
    
    private var filteredItems: [Item] {
        let base = allItems.filter { item in
            item.space == selectedSpace &&
            item.status == selectedStatus &&
            (selectedCategory == nil || item.category == selectedCategory)
        }
        if isColorWallMode {
            return base.sorted { $0.colorGroup.sortIndex < $1.colorGroup.sortIndex }
        }
        return base
    }
    
    private var gridColumns: [GridItem] {
        let count = isColorWallMode ? 3 : 2
        return Array(repeating: GridItem(.flexible(), spacing: 12), count: count)
    }
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                WorthyTheme.background.ignoresSafeArea()
                
                VStack(spacing: 12) {
                    spacePickerBar
                    categoryFilterBar
                    
                    if filteredItems.isEmpty {
                        emptyStateView
                    } else {
                        ScrollView {
                            LazyVGrid(columns: gridColumns, spacing: 12) {
                                ForEach(filteredItems) { item in
                                    NavigationLink {
                                        ItemDetailView(item: item)
                                    } label: {
                                        ItemGridCard(item: item, compact: isColorWallMode)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 88)
                        }
                    }
                }
                
                // 悬浮极速入库按钮
                Button(action: onTapAdd) {
                    Image(systemName: "plus")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(WorthyTheme.primaryText)
                        .clipShape(Circle())
                        .shadow(color: Color.black.opacity(0.16), radius: 12, x: 0, y: 6)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 18)
                .accessibilityLabel("新增单品")
            }
            .navigationTitle("本物")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        ForEach(ItemStatus.allCases) { status in
                            Button {
                                selectedStatus = status
                            } label: {
                                if selectedStatus == status {
                                    Label(status.title, systemImage: "checkmark")
                                } else {
                                    Text(status.title)
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(selectedStatus.title)
                                .font(.subheadline.weight(.medium))
                            Image(systemName: "chevron.down")
                                .font(.caption2)
                        }
                        .foregroundStyle(WorthyTheme.primaryText)
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        withAnimation(.snappy) {
                            isColorWallMode.toggle()
                        }
                    } label: {
                        Image(systemName: isColorWallMode ? "square.grid.2x2" : "paintpalette")
                            .foregroundStyle(WorthyTheme.primaryText)
                    }
                    .accessibilityLabel(isColorWallMode ? "切换网格图鉴" : "切换色系墙")
                }
            }
        }
    }
    
    private var spacePickerBar: some View {
        Picker("空间", selection: $selectedSpace) {
            ForEach(ItemSpace.allCases) { space in
                Text(space.title).tag(space)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, 16)
        .onChange(of: selectedSpace) { _, _ in
            selectedCategory = nil
        }
    }
    
    private var categoryFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                categoryChip(title: "全部", isSelected: selectedCategory == nil) {
                    selectedCategory = nil
                }
                
                ForEach(ItemCategory.categories(for: selectedSpace)) { cat in
                    categoryChip(title: cat.title, isSelected: selectedCategory == cat) {
                        selectedCategory = (selectedCategory == cat) ? nil : cat
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }
    
    private func categoryChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.footnote.weight(isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? .white : WorthyTheme.primaryText)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(isSelected ? WorthyTheme.primaryText : WorthyTheme.card)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: selectedSpace.iconName)
                .font(.system(size: 42, weight: .ultraLight))
                .foregroundStyle(WorthyTheme.secondaryText)
            
            Text("还没有收录\(selectedSpace.title)单品")
                .font(.headline)
                .foregroundStyle(WorthyTheme.primaryText)
            
            Text("拍张照一键自动抠图，记录单次成本与开封效期")
                .font(.subheadline)
                .foregroundStyle(WorthyTheme.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            HStack(spacing: 12) {
                Button(action: onTapAdd) {
                    Text("添加第一件")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 11)
                        .background(WorthyTheme.primaryText)
                        .clipShape(Capsule())
                }
                
                if allItems.isEmpty {
                    Button {
                        SampleDataSeeder.seed(into: modelContext)
                    } label: {
                        Text("导入示例体验")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(WorthyTheme.primaryText)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 11)
                            .background(WorthyTheme.card)
                            .clipShape(Capsule())
                    }
                }
            }
            .padding(.top, 4)
            Spacer()
        }
        .padding(.bottom, 60)
    }
}

// MARK: - 图鉴单品卡片

struct ItemGridCard: View {
    let item: Item
    var compact: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(WorthyTheme.imageSurface)
                    .aspectRatio(1, contentMode: .fit)
                
                if let data = item.thumbnailData ?? item.imageData,
                   let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .padding(compact ? 8 : 12)
                } else {
                    Image(systemName: item.category.iconName)
                        .font(.largeTitle)
                        .foregroundStyle(WorthyTheme.secondaryText.opacity(0.5))
                }
                
                // 右上角主色小圆点
                Circle()
                    .fill(Color(hex: item.primaryColorHex))
                    .frame(width: 10, height: 10)
                    .overlay(Circle().stroke(Color.black.opacity(0.1), lineWidth: 0.5))
                    .padding(8)
            }
            .aspectRatio(1, contentMode: .fit)
            
            if !compact {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.displayTitle)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(WorthyTheme.primaryText)
                        .lineLimit(1)
                    
                    HStack {
                        if item.space == .beauty, let days = item.daysUntilExpiry {
                            Text(days < 0 ? "已过期" : "剩 \(days) 天")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(days <= 30 ? WorthyTheme.terracotta : WorthyTheme.sage)
                        } else {
                            Text(item.formattedCostPerWear)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(WorthyTheme.sage)
                        }
                        
                        Spacer()
                        
                        if item.wearCount > 0 {
                            Text("\(item.wearCount)次")
                                .font(.caption2)
                                .foregroundStyle(WorthyTheme.secondaryText)
                        }
                    }
                }
                .padding(.horizontal, 4)
                .padding(.bottom, 4)
            }
        }
        .padding(8)
        .background(WorthyTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: WorthyTheme.cardRadius, style: .continuous))
        .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)
    }
}

// MARK: - 单品详情页

struct ItemDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var item: Item
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // 大图展示区
                ZStack {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(WorthyTheme.imageSurface)
                        .frame(height: 290)
                    
                    if let data = item.imageData ?? item.thumbnailData,
                       let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 250)
                            .padding(20)
                    } else {
                        Image(systemName: item.category.iconName)
                            .font(.system(size: 64, weight: .ultraLight))
                            .foregroundStyle(WorthyTheme.secondaryText)
                    }
                }
                
                // 核心价值指标卡（单次成本 + 快捷 +1）
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.displayTitle)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(WorthyTheme.primaryText)
                        
                        HStack(spacing: 8) {
                            Text(item.category.title)
                            if !item.brand.isEmpty {
                                Text("·")
                                Text(item.brand)
                            }
                            if !item.shadeName.isEmpty {
                                Text("·")
                                Text(item.shadeName)
                            }
                        }
                        .font(.footnote)
                        .foregroundStyle(WorthyTheme.secondaryText)
                    }
                    
                    Spacer()
                    
                    Button {
                        withAnimation(.snappy) {
                            item.wearCount += 1
                            item.lastWornDate = Date()
                        }
                    } label: {
                        Label(item.space == .wardrobe ? "穿 +1" : "用 +1", systemImage: "plus.circle.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(WorthyTheme.sage)
                            .clipShape(Capsule())
                    }
                }
                .worthyCard()
                
                // 数据网格卡
                HStack(spacing: 12) {
                    metricBox(title: "购入价", value: item.price > 0 ? String(format: "¥%.0f", item.price) : "--")
                    metricBox(title: "使用次数", value: "\(item.wearCount) 次")
                    metricBox(title: "单次成本", value: item.formattedCostPerWear, highlight: WorthyTheme.sage)
                }
                
                // 美妆保质期与红黑榜卡片
                if item.space == .beauty {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("保质期与口碑")
                                .font(.subheadline.weight(.semibold))
                            Spacer()
                            if let days = item.daysUntilExpiry {
                                Text(days < 0 ? "已过期 \(-days) 天" : "距离过期还有 \(days) 天")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(days <= 30 ? WorthyTheme.terracotta : WorthyTheme.sage)
                            }
                        }
                        
                        Picker("口碑评价", selection: Binding(
                            get: { item.rating },
                            set: { item.rating = $0 }
                        )) {
                            ForEach(BeautyRating.allCases) { r in
                                Text(r.title).tag(r)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .worthyCard()
                }
                
                // 生命周期操作（空瓶/退役 & 删除）
                VStack(spacing: 10) {
                    if item.status != .retired {
                        Button {
                            item.status = .retired
                            item.retiredDate = Date()
                            NotificationManager.cancelReminders(for: item.id)
                        } label: {
                            Text(item.space == .beauty ? "标记为空瓶 / 退役" : "移入退役博物馆")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(WorthyTheme.primaryText)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(WorthyTheme.card)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }
                    
                    Button(role: .destructive) {
                        NotificationManager.cancelReminders(for: item.id)
                        modelContext.delete(item)
                        dismiss()
                    } label: {
                        Text("删除单品")
                            .font(.subheadline)
                            .foregroundStyle(WorthyTheme.terracotta)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                }
            }
            .padding(16)
        }
        .background(WorthyTheme.background.ignoresSafeArea())
        .navigationTitle("单品档案")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func metricBox(title: String, value: String, highlight: Color = WorthyTheme.primaryText) -> some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(WorthyTheme.secondaryText)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(highlight)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .worthyCard(padding: 12)
    }
}
