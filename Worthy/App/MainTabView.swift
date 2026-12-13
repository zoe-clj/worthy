import SwiftUI

enum AppTab: Hashable {
    case gallery
    case outfits
    case insights
    case profile
}

struct MainTabView: View {
    @State private var selectedTab: AppTab = .gallery
    @State private var activeSpace: ItemSpace = .wardrobe
    @State private var showAddItem = false
    
    var body: some View {
        TabView(selection: $selectedTab) {
            GalleryView(
                selectedSpace: $activeSpace,
                onTapAdd: { showAddItem = true }
            )
            .tabItem {
                Label("图鉴", systemImage: "square.grid.2x2")
            }
            .tag(AppTab.gallery)
            
            OutfitsView()
                .tabItem {
                    Label("搭配", systemImage: "calendar")
                }
                .tag(AppTab.outfits)
            
            InsightsView()
                .tabItem {
                    Label("洞察", systemImage: "chart.bar.xaxis")
                }
                .tag(AppTab.insights)
            
            ProfileView()
                .tabItem {
                    Label("我的", systemImage: "person")
                }
                .tag(AppTab.profile)
        }
        .sheet(isPresented: $showAddItem) {
            AddItemSheet(defaultSpace: activeSpace)
        }
    }
}
