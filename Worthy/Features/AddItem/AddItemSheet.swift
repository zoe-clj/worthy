import SwiftUI
import SwiftData
import PhotosUI

struct AddItemSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let defaultSpace: ItemSpace
    
    @State private var space: ItemSpace
    @State private var category: ItemCategory
    @State private var status: ItemStatus = .active
    @State private var name = ""
    @State private var brand = ""
    @State private var priceText = ""
    @State private var purchaseDate = Date()
    @State private var size = ""
    @State private var shadeName = ""
    @State private var notes = ""
    
    // 美妆保质期字段
    @State private var isOpened = true
    @State private var openedDate = Date()
    @State private var paoMonths = 12
    
    // 图片与端侧视觉抠图状态
    @State private var pickerItem: PhotosPickerItem?
    @State private var originalImage: UIImage?
    @State private var processed: ProcessedItemImage?
    @State private var removeBackground = true
    @State private var isProcessingImage = false
    @State private var selectedColorGroup: ColorGroup = .beige
    
    init(defaultSpace: ItemSpace = .wardrobe) {
        self.defaultSpace = defaultSpace
        _space = State(initialValue: defaultSpace)
        _category = State(initialValue: defaultSpace == .wardrobe ? .top : .skincare)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                imageSection
                basicInfoSection
                
                if space == .beauty {
                    beautyExpirySection
                }
                
                optionalDetailsSection
            }
            .scrollContentBackground(.hidden)
            .background(WorthyTheme.background)
            .navigationTitle("收录新单品")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { saveItem() }
                        .fontWeight(.semibold)
                        .disabled(isProcessingImage)
                }
            }
            .onChange(of: pickerItem) { _, newValue in
                guard let newValue else { return }
                Task { await loadPickedPhoto(newValue) }
            }
            .onChange(of: removeBackground) { _, newValue in
                guard let originalImage else { return }
                Task { await runImageProcessing(originalImage, cutout: newValue) }
            }
            .onChange(of: space) { _, newSpace in
                if category.space != newSpace {
                    category = ItemCategory.categories(for: newSpace).first ?? .top
                }
            }
        }
    }
    
    // MARK: - 1. 图片选择与一键抠图预览
    private var imageSection: some View {
        Section {
            VStack(spacing: 12) {
                PhotosPicker(selection: $pickerItem, matching: .images) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(WorthyTheme.imageSurface)
                            .frame(height: 210)
                        
                        if isProcessingImage {
                            VStack(spacing: 8) {
                                ProgressView()
                                Text("端侧智能抠图与提色中...")
                                    .font(.caption)
                                    .foregroundStyle(WorthyTheme.secondaryText)
                            }
                        } else if let preview = processed?.cutoutImage {
                            Image(uiImage: preview)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 185)
                                .padding(12)
                        } else {
                            VStack(spacing: 8) {
                                Image(systemName: "photo.badge.plus")
                                    .font(.system(size: 32, weight: .light))
                                    .foregroundStyle(WorthyTheme.secondaryText)
                                Text("从相册选择照片（自动抠图）")
                                    .font(.subheadline)
                                    .foregroundStyle(WorthyTheme.secondaryText)
                            }
                        }
                    }
                }
                .buttonStyle(.plain)
                
                if originalImage != nil {
                    Toggle("自动去除背景（Vision 端侧免费）", isOn: $removeBackground)
                        .font(.footnote)
                        .tint(WorthyTheme.sage)
                }
            }
            .listRowInsets(EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12))
            .listRowBackground(Color.clear)
        }
    }
    
    // MARK: - 2. 核心高频字段
    private var basicInfoSection: some View {
        Section("核心信息") {
            Picker("归属空间", selection: $space) {
                ForEach(ItemSpace.allCases) { s in
                    Text(s.title).tag(s)
                }
            }
            .pickerStyle(.segmented)
            
            Picker("二级分类", selection: $category) {
                ForEach(ItemCategory.categories(for: space)) { cat in
                    Label(cat.title, systemImage: cat.iconName).tag(cat)
                }
            }
            
            TextField(space == .wardrobe ? "单品名称（如：米白羊绒开衫）" : "单品名称（如：小黑瓶精华）", text: $name)
            
            HStack {
                Text("购入价格")
                Spacer()
                TextField("¥ 0", text: $priceText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
            }
            
            DatePicker("购买日期", selection: $purchaseDate, displayedComponents: .date)
            
            // 主色系选择（抠图后已自动定位）
            VStack(alignment: .leading, spacing: 8) {
                Text("色系标签")
                    .font(.subheadline)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(ColorGroup.allCases) { group in
                            Button {
                                selectedColorGroup = group
                            } label: {
                                VStack(spacing: 4) {
                                    Circle()
                                        .fill(Color(hex: group.swatchHex))
                                        .frame(width: 26, height: 26)
                                        .overlay(
                                            Circle()
                                                .stroke(
                                                    selectedColorGroup == group ? WorthyTheme.primaryText : Color.black.opacity(0.12),
                                                    lineWidth: selectedColorGroup == group ? 2 : 0.8
                                                )
                                        )
                                    Text(group.title)
                                        .font(.caption2)
                                        .foregroundStyle(selectedColorGroup == group ? WorthyTheme.primaryText : WorthyTheme.secondaryText)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }
    
    // MARK: - 3. 美妆开封保质期（PAO）
    private var beautyExpirySection: some View {
        Section("开封效期（自动临期提醒）") {
            Toggle("已经开封使用", isOn: $isOpened)
                .tint(WorthyTheme.sage)
            
            if isOpened {
                DatePicker("开封日期", selection: $openedDate, displayedComponents: .date)
                
                Picker("开封后有效期 (PAO)", selection: $paoMonths) {
                    Text("3 个月 (3M)").tag(3)
                    Text("6 个月 (6M)").tag(6)
                    Text("12 个月 (12M)").tag(12)
                    Text("24 个月 (24M)").tag(24)
                }
            }
            
            TextField("色号 / 规格（如：#405 / 50ml）", text: $shadeName)
        }
    }
    
    // MARK: - 4. 选填补充信息
    private var optionalDetailsSection: some View {
        Section("更多信息（选填）") {
            Picker("当前状态", selection: $status) {
                Text("使用中").tag(ItemStatus.active)
                Text("心愿单（购物冷静期）").tag(ItemStatus.wishlist)
            }
            TextField("品牌", text: $brand)
            if space == .wardrobe {
                TextField("尺码（如：S / 37）", text: $size)
            }
            TextField("备注 / 入手理由", text: $notes, axis: .vertical)
                .lineLimit(2...4)
        }
    }
    
    // MARK: - 逻辑处理
    private func loadPickedPhoto(_ item: PhotosPickerItem) async {
        guard let rawData = try? await item.loadTransferable(type: Data.self),
              let uiImage = UIImage(data: rawData) else {
            return
        }
        originalImage = uiImage
        await runImageProcessing(uiImage, cutout: removeBackground)
    }
    
    private func runImageProcessing(_ image: UIImage, cutout: Bool) async {
        isProcessingImage = true
        let result = await ImageProcessor.process(image, removeBackground: cutout)
        processed = result
        selectedColorGroup = result.colorGroup
        isProcessingImage = false
    }
    
    private func saveItem() {
        let price = Double(priceText.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0
        let newItem = Item(
            space: space,
            status: status,
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            category: category,
            brand: brand.trimmingCharacters(in: .whitespacesAndNewlines),
            price: price,
            purchaseDate: purchaseDate,
            primaryColorHex: processed?.primaryColorHex ?? selectedColorGroup.swatchHex,
            colorGroup: selectedColorGroup
        )
        
        newItem.size = size.trimmingCharacters(in: .whitespacesAndNewlines)
        newItem.shadeName = shadeName.trimmingCharacters(in: .whitespacesAndNewlines)
        newItem.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        newItem.imageData = processed?.imageData
        newItem.thumbnailData = processed?.thumbnailData
        
        if space == .beauty {
            newItem.isOpened = isOpened
            newItem.openedDate = isOpened ? openedDate : nil
            newItem.paoMonths = isOpened ? paoMonths : nil
        }
        
        modelContext.insert(newItem)
        try? modelContext.save()
        
        if space == .beauty {
            NotificationManager.scheduleExpiryReminders(for: newItem)
        }
        dismiss()
    }
}
