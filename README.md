# 本物 · Worthy

> 让每一件心爱之物，都物有所值。

**本物（Worthy）** 是一款面向 iOS 的极简个人物品档案与理性消费助手。一期聚焦女性高频场景——**电子衣橱**与**美妆梳妆台**，通过端侧零成本视觉能力实现极速建档、单次使用成本量化、美妆开封保质期预警与 OOTD 搭配记录。

## 技术栈（零后端成本架构）

- **平台要求**：iOS 17.0+（SwiftUI 原生开发）
- **数据与同步**：`SwiftData` + `CloudKit`（私有 iCloud 数据库，数据归用户所有）
- **端侧视觉**：`Vision`（`VNGenerateForegroundInstanceMaskRequest` 一键本地抠图与智能裁边）+ 透明通道过滤主色提取
- **图表与提醒**：`Swift Charts` + `UserNotifications`（本地临期推送）
- **商业化（规划）**：`StoreKit 2`

## 目录结构

```text
worthy/
├── Worthy.xcodeproj          # Xcode 工程（Folder-Synchronized，自动同步 Worthy/ 目录）
├── docs/
│   └── MVP_SPEC.md           # MVP 1.0 产品规划与排期文档
└── Worthy/
    ├── App/                  # App 入口与根 Tab 容器
    ├── DesignSystem/         # 理性美学配色与通用 UI 组件
    ├── Models/               # SwiftData 模型（CloudKit 兼容规范）
    ├── Services/             # 端侧视觉抠图、主色提取、本地通知调度
    ├── Features/
    │   ├── Gallery/          # 图鉴首页（衣橱 / 梳妆台、色系墙、单品详情）
    │   ├── AddItem/          # 极速入库流（选图 -> 自动抠图 -> 精简建档）
    │   ├── Outfits/          # 搭配日历与自由拼图画布
    │   ├── Insights/         # 资产洞察、临期预警与回本榜单
    │   └── Profile/          # 设置、数据导出与调试工具
    └── Resources/
        └── Assets.xcassets   # AppIcon 与主题色资源
```

## 快速开始

1. 使用 **Xcode 16+** 打开 `Worthy.xcodeproj`。
2. 在 **Signing & Capabilities** 中选择你的 Apple Developer 账号，按需修改 Bundle Identifier（默认 `com.zoeclj.worthy`）。
3. 选择 **真机 iPhone** 运行（`Vision` 一键抠图依赖真机神经网络引擎；模拟器会自动降级保留原图，可配合「我的 -> 导入体验示例数据」预览完整界面）。
4. 准备开启云同步时，在 **Signing & Capabilities** 添加 `iCloud`（勾选 `CloudKit`）和 `Background Modes`（勾选 `Remote notifications`），并在 `WorthyApp.swift` 中将 `cloudKitDatabase` 切换为 `.automatic`。
