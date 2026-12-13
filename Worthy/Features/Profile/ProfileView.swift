import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var allItems: [Item]
    
    @State private var notificationStatusText = "未开启"
    @State private var showClearConfirm = false
    
    var body: some View {
        NavigationStack {
            List {
                // 品牌卡片
                Section {
                    HStack(spacing: 14) {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(WorthyTheme.primaryText)
                            .frame(width: 54, height: 54)
                            .overlay(
                                Text("本")
                                    .font(.title2.weight(.semibold))
                                    .foregroundStyle(WorthyTheme.background)
                            )
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("本物 · Worthy")
                                .font(.headline)
                                .foregroundStyle(WorthyTheme.primaryText)
                            Text("让每一件心爱之物，都物有所值")
                                .font(.caption)
                                .foregroundStyle(WorthyTheme.secondaryText)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                Section("核心设置") {
                    Button {
                        Task {
                            let granted = await NotificationManager.requestAuthorization()
                            notificationStatusText = granted ? "已开启" : "请在系统设置中开启"
                            if granted {
                                for item in allItems where item.space == .beauty {
                                    NotificationManager.scheduleExpiryReminders(for: item)
                                }
                            }
                        }
                    } label: {
                        HStack {
                            Label("美妆临期本地提醒", systemImage: "bell.badge")
                                .foregroundStyle(WorthyTheme.primaryText)
                            Spacer()
                            Text(notificationStatusText)
                                .font(.caption)
                                .foregroundStyle(WorthyTheme.secondaryText)
                        }
                    }
                    
                    HStack {
                        Label("数据存储", systemImage: "icloud")
                        Spacer()
                        Text("本地 SwiftData（待启用 CloudKit）")
                            .font(.caption)
                            .foregroundStyle(WorthyTheme.secondaryText)
                    }
                }
                
                Section("开发与演示工具") {
                    Button {
                        SampleDataSeeder.seed(into: modelContext)
                    } label: {
                        Label("导入体验示例数据（8 件单品）", systemImage: "sparkles")
                            .foregroundStyle(WorthyTheme.sage)
                    }
                    
                    Button(role: .destructive) {
                        showClearConfirm = true
                    } label: {
                        Label("清空全部本地数据", systemImage: "trash")
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(WorthyTheme.background)
            .navigationTitle("我的")
            .navigationBarTitleDisplayMode(.inline)
            .confirmationDialog("确定清空全部本地数据吗？", isPresented: $showClearConfirm, titleVisibility: .visible) {
                Button("全部删除", role: .destructive) {
                    for item in allItems {
                        NotificationManager.cancelReminders(for: item.id)
                        modelContext.delete(item)
                    }
                    try? modelContext.save()
                }
                Button("取消", role: .cancel) {}
            }
        }
    }
}
