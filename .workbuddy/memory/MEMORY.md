# 项目记忆 - 视频壁纸发现应用

## 用户
- Lin，厦门开发者，个人项目，App Store 1 元定价，后期支持 iOS

## 产品定位
- "壁纸发现 + AI 自动策展"应用，非手动截图工具
- 电影模式：搜电影名 → 自动提取经典画面 → 壁纸画廊 → 设壁纸
- B站模式：搜 UP 主 → 从其视频自动提取好看画面 → 壁纸画廊 → 设壁纸
- 纯在线，不支持本地文件导入
- AI 评分筛选是核心壁垒（清晰度/亮度/色彩/对比度/去字幕去黑边去重）
- 壁纸组 + 轮播：用户从画廊多选壁纸创建组，配置轮播规则（间隔+模式），自动切换桌面壁纸

## 技术方向
- SwiftUI 原生（DMG 分发，AVFoundation/CoreImage 原生支持，iOS 易迁移）
- 电影来源：TMDB API 元数据 + YouTube 预告片下载抽帧
- B站来源：yt-dlp 下载 UP 主视频
- AI 评分：CV 启发式算法（Laplacian 方差、直方图、pHash），V2 上 CoreML 美学模型
- 壁纸轮播：macOS 系统原生文件夹轮播（App 写壁纸到 ~/Pictures/FrameWall/，系统定时器接管，App 不需要运行）
  - 注意：macOS Sonoma+ 的 AppleScript 设置轮播参数 API 已损坏，用混合方案（首次引导用户在系统设置加文件夹）

## 分发策略（已定）
- 方案 A：DMG + Developer ID 签名 + 公证，不走 App Store
- 原因：Apple 禁止 App 下载第三方内容（YouTube/B站），yt-dlp 含 GPLv3 代码与 App Store 冲突
- 付费：Gumroad 或自建站，¥1
- 产品名：FrameWall

## 开发状态
- 项目骨架已搭建完成（34 个 Swift 文件，~3400 行代码）
- 架构：MVVM + Service Layer
- 已完成：Models、Services、Utilities、ViewModels、Views 全部源文件
- 待完成：编译调试、yt-dlp 嵌入 Bundle、B站 WBI 签名、导航接通、实际测试
