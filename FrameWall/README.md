# FrameWall — 视频壁纸发现应用

> 从电影和 B 站视频中自动提取高质量画面作为桌面壁纸

## 快速开始

### 1. 创建 Xcode 项目

```bash
# 打开 Xcode → New Project → macOS → App
# Product Name: FrameWall
# Interface: SwiftUI
# Language: Swift
# Storage: SwiftData (if option exists)
# Bundle Identifier: com.lin.framewall
```

### 2. 拖入源代码

将 `FrameWall/` 目录下所有 `.swift` 文件和子目录拖入 Xcode 项目导航器：
- 勾选 "Copy items if needed"
- 选择 "Create groups"

### 3. 配置 yt-dlp 二进制

```bash
# 安装 yt-dlp (开发环境)
brew install yt-dlp

# 生产环境：将二进制放入 App Bundle
# 在 Xcode → Build Phases → Copy Bundle Resources
# 添加 yt-dlp 二进制文件
```

### 4. 配置 TMDB API Key

- 去 [themoviedb.org/settings/api](https://www.themoviedb.org/settings/api) 免费申请
- 启动 App → 设置 → 填入 API Key

### 5. 构建运行

```
Cmd + R  →  编译运行
```

## 项目结构

```
FrameWall/
├── FrameWallApp.swift              # App 入口 + AppState
├── Models/                         # SwiftData 数据模型
│   ├── Wallpaper.swift             # 壁纸实体
│   ├── WallpaperGroup.swift        # 壁纸组实体
│   ├── CollectionItem.swift        # 收藏夹实体
│   ├── SearchHistory.swift         # 搜索历史
│   ├── AppSettings.swift           # 用户设置
│   ├── TMDBModels.swift            # TMDB API 响应模型
│   └── BilibiliModels.swift        # Bilibili API 响应模型
├── Services/                       # 核心服务层
│   ├── TMDBService.swift           # TMDB 电影搜索 + 背景图 + 预告片
│   ├── BilibiliService.swift       # B站 UP 主搜索 + 视频列表
│   ├── YTDLPService.swift          # yt-dlp 视频下载封装
│   ├── FrameExtractor.swift        # AVFoundation 视频抽帧
│   ├── QualityScorer.swift        # AI 启发式评分（Laplacian/亮度/色彩/对比度/构图）
│   ├── WallpaperService.swift     # NSWorkspace 壁纸设置
│   ├── RotationService.swift      # macOS 系统原生文件夹轮播
│   └── PipelineService.swift      # 管线编排（搜索→下载→抽帧→评分→画廊）
├── Utilities/
│   ├── PHash.swift                 # 感知哈希（DCT 去重）
│   ├── ScreenDetector.swift       # 屏幕分辨率检测
│   └── ImageUtils.swift           # 图像处理（裁剪/黑边检测/字幕检测）
├── ViewModels/
│   ├── SearchViewModel.swift      # 搜索 + 生成状态管理
│   ├── GalleryViewModel.swift     # 画廊 + 多选 + 收藏
│   ├── GroupViewModel.swift       # 壁纸组 + 轮播控制
│   ├── CollectionViewModel.swift  # 收藏夹管理
│   └── SettingsViewModel.swift    # 设置管理
└── Views/
    ├── ContentView.swift           # 主窗口 + Tab 导航
    ├── Home/HomeView.swift         # 首页搜索
    ├── Home/SearchResultsView.swift # 搜索结果列表
    ├── Gallery/GalleryView.swift   # 壁纸画廊网格
    ├── Gallery/WallpaperDetailView.swift # 全屏预览
    ├── Groups/GroupListView.swift  # 壁纸组列表
    ├── Groups/GroupDetailView.swift # 组详情 + 轮播设置
    ├── Collection/CollectionView.swift # 收藏夹
    ├── Settings/SettingsView.swift # 设置面板
    └── Generation/GenerationProgressView.swift # 生成进度
```

## 架构

**MVVM + Service Layer**

```
User Action → ViewModel → Service → Pipeline → Result
     ↑                                              ↓
     └──────────── SwiftUI View ←──────────────────┘
```

## 核心管线

```
[搜索] → [元数据获取] → [视频下载] → [AVAsset 帧提取]
  → [Core Image 评分] → [pHash 去重] → [排名筛选]
  → [壁纸画廊]
      ├─ [NSImage 壁纸适配] → [NSWorkspace 设壁纸]（单张）
      └─ [壁纸组创建] → [写入 ~/Pictures/FrameWall/] → [macOS 系统原生轮播]（轮播）
```

## AI 评分引擎

| 指标 | 计算方法 | 权重 | 过滤阈值 |
|------|---------|------|---------|
| 清晰度 | Laplacian 方差 | 0.30 | < 100 → 丢弃 |
| 亮度 | 像素均值 | 0.15 | < 40 或 > 220 → 丢弃 |
| 色彩丰富度 | 颜色直方图方差 | 0.20 | < 30 → 丢弃 |
| 对比度 | 像素标准差 | 0.15 | < 20 → 丢弃 |
| 构图平衡 | 三分法区域亮度 | 0.20 | — |

**过滤规则**：去黑边（检测 > 5% 纯黑边缘）、去字幕（底部 15% 文字密度检测）、去重（pHash 汉明距离 < 5）

## 技术栈

| 层 | 技术 | 说明 |
|----|------|------|
| UI | SwiftUI | macOS 原生 |
| 视频处理 | AVFoundation | 视频解码、帧提取 |
| 图像分析 | Core Image + vImage | 直方图、Laplacian、像素统计 |
| 感知哈希 | DCT 自实现 | 去重 |
| 视频下载 | yt-dlp (嵌入二进制) | YouTube + Bilibili |
| API | TMDB API + Bilibili API | 元数据与搜索 |
| 壁纸设置 | NSWorkspace | macOS 桌面壁纸 API |
| 壁纸轮播 | macOS 系统原生文件夹轮播 | App 关闭后系统接管 |
| 存储 | SwiftData | 收藏夹 + 壁纸组持久化 |
| 分发 | Developer ID + Notarization | DMG 分发 |

## 开发路线

### MVP (当前)
- [x] 项目骨架与架构
- [x] 数据模型 (SwiftData)
- [x] TMDB API 集成
- [x] Bilibili API 集成
- [x] yt-dlp 下载封装
- [x] AVFoundation 抽帧
- [x] AI 评分引擎
- [x] 壁纸设置 + 系统原生轮播
- [x] SwiftUI 全部视图
- [ ] 编译调试 & 修复类型错误
- [ ] yt-dlp 二进制嵌入 Bundle
- [ ] 实际视频测试

### 待完成
1. **编译调试**：代码写完但未编译过，可能有类型不匹配
2. **yt-dlp 嵌入**：将 yt-dlp 二进制加入 Build Phases → Copy Bundle Resources
3. **B站 WBI 签名**：B站 API 需要 wbi 签名，当前实现可能需要补充 Cookie/签名逻辑
4. **SearchResultsView 集成**：搜索结果页需要在 HomeView 中展示并触发生成
5. **壁纸组详情导航**：GroupListView → GroupDetailView 的导航需要接通
6. **AppleScript 权限**：需要 Info.plist 中声明 Apple Events 权限
7. **App Sandbox**：DMG 分发可以关闭 Sandbox，但需确认文件系统权限
8. **Developer ID 签名**：上架前需要 $99/年 Apple Developer 账号

## 系统要求

- macOS 14.0+ (Sonoma) — SwiftData 最低版本要求
- Xcode 15.0+
- Swift 5.9+
- yt-dlp 二进制
- TMDB API Key (免费)
