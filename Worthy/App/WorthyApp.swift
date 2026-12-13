import SwiftUI
import SwiftData

@main
struct WorthyApp: App {
    let modelContainer: ModelContainer
    
    init() {
        let schema = Schema([
            Item.self,
            Outfit.self,
            OutfitPlacement.self,
            WearLog.self
        ])
        
        // 准备开启 iCloud 同步时，在 Xcode Signing & Capabilities 添加 iCloud (CloudKit)
        // 并将下方 cloudKitDatabase 从 .none 改为 .automatic 即可。
        let config = ModelConfiguration(
            "WorthyStore",
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .none
        )
        
        do {
            self.modelContainer = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("无法初始化 SwiftData ModelContainer: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .tint(WorthyTheme.sage)
        }
        .modelContainer(modelContainer)
    }
}
