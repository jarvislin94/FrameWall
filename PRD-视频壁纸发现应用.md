# PRD — 视频壁纸发现应用

> **版本**：v1.0 (MVP)  
> **日期**：2026-08-11  
> **负责人**：Lin  
> **定价**：¥1（Gumroad 或自建站支付）
> **平台**：macOS（首发）→ iOS（V2）
> **分发方式**：DMG + Developer ID 签名 + 公证（不走 App Store）

---

## 一、背景

### 1.1 问题与机会

用户在电影或 B 站视频中被某一帧画面打动时，想把它设为桌面壁纸，现有工具链是断裂的：

- 截图工具（如 VideoSnap Pro）能截帧但不管壁纸设置；
- 壁纸管理工具（如 Wallnetic、Dynamic Wallpaper）管壁纸但不从视频抽帧；
- 用户需要"手动截图 → 裁剪 → 设壁纸"三步手工流程，体验割裂。

更关键的是，**用户往往不知道哪一帧好看**——一部两小时的电影，画面数以万计，手动找经典帧效率极低。

### 1.2 产品定位

本产品是一款**壁纸发现 + AI 自动策展应用**：用户搜索喜欢的电影或 B 站 UP 主，应用自动提取视频帧、用算法筛选出高质量画面，生成壁纸画廊供用户挑选并一键设为桌面壁纸。

核心差异化：**从"手动截图工具"升级为"AI 自动发现引擎"**。

### 1.3 竞品分析

| 类型 | 代表产品 | 能力 | 缺口 |
|------|---------|------|------|
| 视频截图 | VideoSnap Pro (Chrome 扩展) | Bilibili/YouTube 截图 | 不设壁纸，无 AI 筛选 |
| 视频壁纸 | wallpaper-box (开源) | 下载 B 站视频设为动态壁纸 | 不做帧提取与筛选 |
| 壁纸管理 | Wallnetic / Dynamic Wallpaper / SakuraWallpaper | 壁纸轮播、多屏 | 不从视频抽帧 |

**结论**：无直接竞品覆盖"视频抽帧 → AI 筛选 → 设壁纸"完整链路。

---

## 二、目标

### 2.1 业务目标

- Mac App Store 上架，¥1 付费下载
- MVP 上线后 3 个月内积累首批种子用户
- 建立"搜电影/UP主 → 自动出壁纸"的核心体验闭环

### 2.2 用户目标

| 用户目标 | 衡量标准 |
|---------|---------|
| 搜索电影/UP主后快速获得精美壁纸 | 从搜索到看到第一张壁纸 < 30 秒 |
| 壁纸质量高，不需手动筛选太多 | 用户保留率 > 60%（首张壁纸即设为桌面） |
| 一键设为桌面壁纸 | 从画廊到壁纸设置成功 < 3 秒 |

### 2.3 非目标（MVP 不做）

- 本地视频文件导入
- 动态壁纸 / 视频壁纸（静态图片轮播，非视频壁纸）
- 社区贡献经典帧数据库
- iOS 版本
- AI 美学评分模型（CoreML NIMA 等，V2 再做）
- 时间段轮播（早晚自动切换不同壁纸组，V2 再做）
- 多显示器独立轮播（MVP 仅主屏幕）

---

## 三、用户画像与使用场景

### 3.1 目标用户

**画像**：热爱影视与视觉美学的 Mac 用户，注重桌面个性化，活跃于 B 站，对"好看的壁纸"有持续需求但懒得手动截图。

### 3.2 用户故事

**US-1 电影壁纸发现**
> 作为一个电影爱好者，当我在网上看到一部电影的精彩画面时，我希望打开应用、搜索电影名，应用就能自动给我一批高质量壁纸，这样我不需要自己去截图和筛选。

**US-2 B 站 UP 主壁纸发现**
> 作为一个 B 站用户，当我喜欢某个 UP 主（如 linksphotoshop）的视觉风格时，我希望搜索他的名字，应用就能从他的视频中自动提取好看的帧作为壁纸。

**US-3 一键设壁纸**
> 作为一个注重效率的用户，当我在画廊中看到满意的壁纸时，我希望一键将它设为桌面壁纸，而不需要保存到桌面再去系统设置里手动换。

**US-4 壁纸组与轮播**
> 作为一个喜欢新鲜感的用户，当我从画廊中选出几张满意的壁纸时，我希望把它们组成一个壁纸组并设置自动轮播，这样我的桌面就能定时自动换上新画面，不用手动操作。

**US-5 壁纸管理**
> 作为一个频繁换壁纸的用户，我希望应用能保存我收藏过的壁纸和壁纸组，方便随时切换回之前用过的壁纸。

---

## 四、功能清单（MVP）

| 编号 | 功能模块 | 功能描述 | 优先级 |
|------|---------|---------|--------|
| F1 | 电影搜索 | 输入电影名 → TMDB API 搜索 → 返回电影列表（含海报、简介） | P0 |
| F2 | 电影壁纸生成 | 选中电影 → 获取 TMDB backdrop 高清图 + 下载 YouTube 预告片 → 自动抽帧 → AI 评分筛选 → 生成壁纸画廊 | P0 |
| F3 | B 站 UP 主搜索 | 输入 UP 主名/ID → B 站 API 搜索 → 返回 UP 主列表（含头像、粉丝数） | P0 |
| F4 | B 站壁纸生成 | 选中 UP 主 → 获取最新 N 条视频 → yt-dlp 下载 → 自动抽帧 → AI 评分筛选 → 生成壁纸画廊 | P0 |
| F5 | 壁纸画廊 | 展示生成的壁纸网格 → 支持预览大图、左右滑动浏览 | P0 |
| F6 | 壁纸组管理 | 在画廊中勾选多张壁纸 → 创建壁纸组（可命名）→ 组内可增删壁纸 | P0 |
| F7 | 设为桌面壁纸 | 在画廊中点击壁纸 → 一键设为 macOS 桌面壁纸（单张或整组） | P0 |
| F8 | 壁纸轮播 | 为壁纸组配置轮播规则（间隔 + 模式）→ 定时自动切换桌面壁纸 | P0 |
| F9 | 壁纸收藏夹 | 收藏满意的壁纸 → 收藏夹列表 → 可随时切换回旧壁纸 | P0 |
| F10 | 抽帧数量设置 | 用户可选择每个来源生成 10/20/50 张壁纸（默认 20） | P0 |
| F11 | B 站视频数量设置 | 用户可选择下载 UP 主最新 10-20 条视频（默认 15） | P1 |
| F12 | 壁纸适配裁剪 | 自动检测屏幕比例，裁剪/适配壁纸至当前屏幕尺寸 | P0 |
| F13 | 加载状态展示 | 显示"搜索中→下载中→抽帧中→筛选中→完成"的进度反馈 | P0 |

---

## 五、详细需求说明（EARS 规范）

### 5.1 电影搜索（F1）

**REQ-1.1** (Ubiquitous) The system shall provide a search bar on the home screen where the user can input a movie name in Chinese or English.

**REQ-1.2** (Event-driven) When the user submits a search query, the system shall call the TMDB Search API and return a list of matching movies within 3 seconds, each displaying: poster image, title, release year, and a one-line synopsis.

**REQ-1.3** (Unwanted) If the TMDB API returns no results, then the system shall display an empty state with the message "未找到相关电影，换个关键词试试" and a retry button.

**REQ-1.4** (Unwanted) If the TMDB API call fails due to network error, then the system shall display an error state with a retry button.

### 5.2 电影壁纸生成（F2）

**REQ-2.1** (Event-driven) When the user selects a movie from the search results, the system shall:
1. Fetch the movie's backdrop images from TMDB (high-resolution, ≥ 1920px wide)
2. Search for the movie's official trailer(s) on YouTube
3. Download the trailer video(s) using yt-dlp
4. Perform automatic frame extraction at 1 frame per 2 seconds
5. Run AI quality scoring on all extracted frames
6. Rank and select the top N frames (based on user setting, default 20)
7. Merge TMDB backdrops with extracted frames into a unified wallpaper gallery

**REQ-2.2** (State-driven) While the system is processing (downloading, extracting, or scoring), the system shall display a progress indicator showing the current stage: "搜索预告片 → 下载中 → 抽帧中 → AI 筛选中 → 即将完成".

**REQ-2.3** (Optional) Where multiple trailers are available, the system shall download and process all of them to maximize frame variety.

### 5.3 B 站 UP 主搜索（F3）

**REQ-3.1** (Event-driven) When the user enters a B 站 UP 主 name or UID and submits the search, the system shall query the Bilibili API and return a list of matching UP masters, each displaying: avatar, name, follower count, and total video count.

**REQ-3.2** (Unwanted) If the search returns no results, then the system shall display "未找到该 UP 主" with a retry option.

### 5.4 B 站壁纸生成（F4）

**REQ-4.1** (Event-driven) When the user selects a UP master, the system shall:
1. Fetch the UP master's latest N videos (default 15, user-adjustable 10-20)
2. Download each video using yt-dlp
3. Perform automatic frame extraction at 1 frame per 2 seconds
4. Run AI quality scoring on all extracted frames
5. Rank and select the top N frames (default 20)
6. Present the gallery

**REQ-4.2** (Unwanted) If a video download fails (e.g., video is private, deleted, or region-locked), then the system shall skip that video and continue processing the remaining ones, logging the failure in the background.

**REQ-4.3** (State-driven) While processing, the system shall display progress per video: "正在下载第 3/15 个视频 → 抽帧中 → AI 筛选中".

### 5.5 AI 质量评分引擎

**REQ-5.1** (Ubiquitous) The system shall score every extracted frame using the following heuristic metrics:

| 指标 | 计算方法 | 权重 | 过滤阈值 |
|------|---------|------|---------|
| 清晰度 | Laplacian 方差 | 0.3 | < 100 → 丢弃（运动模糊） |
| 亮度 | 像素均值 | 0.15 | < 40 或 > 220 → 丢弃 |
| 色彩丰富度 | 颜色直方图方差 | 0.2 | < 30 → 丢弃（色彩单调） |
| 对比度 | 像素标准差 | 0.15 | < 20 → 丢弃（画面平淡） |
| 构图平衡 | 三分法区域亮度分布 | 0.2 | — |

**REQ-5.2** (Ubiquitous) The system shall filter out frames with:
- Black bars (detect ≥ 5% pure black border on any edge → crop or discard)
- Subtitle text (detect high text density in bottom 15% region → discard)
- Duplicate frames (perceptual hash pHash Hamming distance < 5 vs already selected → discard)

**REQ-5.3** (Event-driven) When scoring is complete, the system shall rank frames by composite score descending and select the top N (user-configurable: 10/20/50, default 20).

**REQ-5.4** (State-driven) While the AI engine is running, the system shall not block the UI — the user can browse TMDB backdrops (already available) while extracted frames are being processed.

### 5.6 壁纸画廊（F5）

**REQ-6.1** (Ubiquitous) The system shall display the wallpaper gallery as a responsive grid (3-4 columns), each item showing a thumbnail with its quality score badge.

**REQ-6.2** (Event-driven) When the user clicks a thumbnail, the system shall display a full-screen preview with left/right navigation arrows and a "设为壁纸" button.

**REQ-6.3** (Event-driven) When the user swipes or clicks arrows, the system shall navigate to the previous/next wallpaper with smooth transition animation.

**REQ-6.4** (Event-driven) When the user enters "多选模式" (via toolbar button or long-press), the system shall display a checkbox on each wallpaper thumbnail and a bottom action bar with "创建壁纸组" button.

**REQ-6.5** (Event-driven) When the user selects multiple wallpapers and clicks "创建壁纸组", the system shall prompt for a group name (pre-filled with the source name, e.g. "盗梦空间"), create the group, and navigate to the group's rotation settings page.

### 5.7 壁纸组管理（F6）

**REQ-7.1** (Ubiquitous) The system shall maintain a list of wallpaper groups, each containing: group name, ordered list of wallpaper IDs, rotation rule, creation date, and source metadata.

**REQ-7.2** (Event-driven) When the user opens the "壁纸组" tab, the system shall display all groups as cards, each showing: group name, thumbnail of first wallpaper, wallpaper count, and current rotation status (active/paused).

**REQ-7.3** (Event-driven) When the user clicks a group, the system shall open the group detail page showing: wallpaper grid (reorderable by drag), rotation rule settings, "立即设为壁纸" and "删除壁纸组" buttons.

**REQ-7.4** (Event-driven) When the user drags to reorder wallpapers within a group, the system shall persist the new order immediately and apply it to sequential rotation.

**REQ-7.5** (Event-driven) When the user clicks "添加壁纸" in a group, the system shall navigate to the gallery or collection for multi-select, then append selected wallpapers to the group.

### 5.8 设为桌面壁纸（F7）

**REQ-8.1** (Event-driven) When the user clicks "设为壁纸" on a single wallpaper in the gallery, the system shall:
1. Detect the current screen resolution and aspect ratio
2. Auto-crop/fit the selected image to the screen dimensions
3. Set the image as the macOS desktop wallpaper using NSWorkspace
4. Show a success toast: "壁纸已设置 ✓"

**REQ-8.2** (Event-driven) When the user clicks "立即设为壁纸" on a wallpaper group, the system shall set the first wallpaper in the group as the current desktop wallpaper and start (or resume) the rotation timer.

**REQ-8.3** (Unwanted) If setting the wallpaper fails (e.g., permission denied), then the system shall display an error message with instructions to grant Desktop access permission in System Settings.

**REQ-8.4** (Optional) Where multiple displays are connected, the system shall allow the user to choose which display(s) to set the wallpaper on. (MVP: primary display only)

### 5.9 壁纸轮播（F8）

**REQ-9.1** (Ubiquitous) The system shall support the following rotation intervals: 30 minutes, 1 hour, 3 hours, 12 hours, 24 hours, and "每次登录/唤醒" (on login or wake from sleep). Default: 1 hour. (Note: on macOS Sonoma+, interval is configured in System Settings, not programmatically.)

**REQ-9.2** (Ubiquitous) The system shall support two rotation modes:
- **顺序轮播**（default）: cycles through wallpapers in group order, 1 → 2 → ... → N → 1
- **随机轮播**: picks a random wallpaper each interval, avoiding immediate repeats (never shows the same wallpaper twice in a row)
(Note: on macOS Sonoma+, random/sequential is toggled in System Settings.)

**REQ-9.3** (Event-driven) When the user activates a wallpaper group for rotation, the system shall:
1. Write all wallpapers in the group to `~/Pictures/FrameWall/` (clearing previous content first)
2. Check if the folder is already configured as the macOS wallpaper rotation source
3. If not configured (first time): open System Settings > Wallpaper via deep link (`x-apple.systempreferences:com.apple.Wallpaper-Settings.extension`) and display an in-app overlay guide instructing the user to add the FrameWall folder and enable auto-rotation
4. If already configured: macOS automatically picks up the new folder content and continues rotating

**REQ-9.4** (State-driven) While a group is "active" (rotation enabled), the system shall display a status indicator in the group card showing "轮播中（系统管理）" and note that rotation is handled by macOS natively.

**REQ-9.5** (State-driven) While a group is "paused", the system shall set a single static wallpaper via `NSWorkspace.setDesktopImageURL` (the current wallpaper), effectively overriding folder rotation.

**REQ-9.6** (Event-driven) When the user switches to a different active group, the system shall clear `~/Pictures/FrameWall/` and write the new group's wallpapers. macOS automatically picks up the change.

**REQ-9.7** (Event-driven) When the user wants to change rotation interval or mode, the system shall open System Settings > Wallpaper via deep link, since AppleScript `change interval` is broken on macOS Sonoma+.

**REQ-9.8** (Event-driven) When the user clicks "立即换一张", the system shall pick the next wallpaper from the group and set it via `NSWorkspace.setDesktopImageURL`.

**REQ-9.9** (Unwanted) If a wallpaper file in the group is missing or corrupted at rotation time, then macOS shall skip it automatically (native behavior).

### 5.10 壁纸收藏夹（F9）

**REQ-10.1** (Event-driven) When the user clicks the "收藏" button on any wallpaper, the system shall save it to the local collection with metadata: source (movie/UP master name), date saved, quality score.

**REQ-10.2** (Event-driven) When the user opens the collection tab, the system shall display all saved wallpapers in a grid, sorted by date saved descending.

**REQ-10.3** (Event-driven) When the user clicks a saved wallpaper and selects "设为壁纸", the system shall set it as the desktop wallpaper.

**REQ-10.4** (Event-driven) When the user swipes left on a saved wallpaper (or clicks delete), the system shall remove it from the collection with a confirmation dialog.

### 5.11 设置（F10, F11）

**REQ-11.1** (Ubiquitous) The system shall provide a Settings view with:
- 壁纸数量：10 / 20 / 50（默认 20）
- B 站视频数量：10 / 15 / 20（默认 15）
- 抽帧间隔：1s / 2s / 3s（默认 2s，影响抽帧密度）

**REQ-11.2** (Optional) Where the user changes settings, the system shall apply the new settings to the next search (current in-progress search uses old settings).

---

## 六、流程说明

### 6.1 主流程（电影模式）

```
首页 → 输入电影名 → TMDB 搜索 → 选择电影
  → 下载 TMDB backdrop（立即展示）
  → 后台：YouTube 搜索预告片 → yt-dlp 下载 → 抽帧 → AI 评分 → 筛选
  → 壁纸画廊（backdrop + 精选帧）
  → 选择壁纸：
      ├─ 单张 → 裁剪适配 → 设为桌面壁纸
      ├─ 多选 → 创建壁纸组 → 配置轮播规则 → 启动轮播
      └─ 收藏到收藏夹
```

### 6.2 主流程（B 站模式）

```
首页 → 输入 UP 主名/UID → B 站搜索 → 选择 UP 主
  → 获取最新 N 条视频列表
  → 逐个 yt-dlp 下载 → 抽帧 → AI 评分
  → 全部视频处理完成 → 合并筛选 → 壁纸画廊
  → 选择壁纸：
      ├─ 单张 → 裁剪适配 → 设为桌面壁纸
      ├─ 多选 → 创建壁纸组 → 配置轮播规则 → 启动轮播
      └─ 收藏到收藏夹
```

### 6.3 壁纸组轮播流程

```
壁纸组列表 → 选择组 → 组详情页
  → 拖拽调整壁纸顺序（可选）→ 添加/删除壁纸（可选）
  → 点击"启动轮播"
  → App 清空 ~/Pictures/FrameWall/ → 写入该组所有壁纸
  → 检测系统壁纸是否已配置文件夹轮播：
      ├─ 已配置 → 系统自动发现新壁纸，继续轮播（完成）
      └─ 未配置 → App 打开系统设置 > 壁纸，显示引导浮层
          → 用户添加 FrameWall 文件夹 → 开启轮播 → 选间隔 → 完成
  → 后续：App 可关闭，macOS 系统定时器接管轮播
  → 切换其他组：App 替换文件夹内容，系统自动适配
```

### 6.4 异常流程

| 异常场景 | 处理方式 |
|---------|---------|
| TMDB 搜索无结果 | 显示空状态，引导换关键词 |
| YouTube 无预告片 | 仅展示 TMDB backdrop（降级体验，不阻断） |
| yt-dlp 下载失败 | 跳过该视频，继续处理其他视频 |
| 全部视频下载失败 | 显示错误状态，引导检查网络 |
| 抽帧后无合格帧 | 仅展示 TMDB backdrop（降级体验） |
| 设壁纸权限被拒 | 引导用户去系统设置授权 |
| 轮播时壁纸文件丢失 | macOS 原生行为自动跳过该壁纸 |
| 系统壁纸设置被用户手动修改 | App 下次激活组时重新写入文件夹并检测配置状态 |
| macOS 版本变更导致壁纸设置 API 变化 | 抽象壁纸设置层接口；NSWorkspace API 稳定，AppleScript 路径降级为手动引导 |

---

## 七、交互说明

### 7.1 首页

- 顶部 Tab 切换：**电影** | **B 站 UP 主** | **壁纸组** | **收藏夹**
- 大搜索框居中，Placeholder 随 Tab 切换：
  - 电影模式："搜索电影名，如：盗梦空间"
  - B 站模式："搜索 UP 主名或 UID，如：linksphotoshop"
- 搜索框下方：最近搜索历史（最近 5 条，点击直接搜索）
- 首次使用时显示 3 条引导卡片（示例电影/示例 UP 主）

### 7.2 搜索结果页

- 电影模式：垂直列表，每行 1 部电影（海报 + 标题 + 年份 + 简介）
- B 站模式：垂直列表，每行 1 个 UP 主（头像 + 名字 + 粉丝数 + 视频数）
- 点击 → 进入壁纸生成流程

### 7.3 壁纸生成加载页

- 显示进度条 + 当前阶段文字：
  ```
  ✓ 已获取元数据
  ✓ 已下载 3/5 个预告片
  ○ 抽帧中（已提取 120 帧）
  ○ AI 筛选中
  ```
- 电影模式下，TMDB backdrop 已就绪时底部显示"已有 6 张壁纸，点击先看 →"

### 7.4 壁纸画廊页

- 顶部：来源标题（如"盗梦空间"或"linksphotoshop 的视频"）
- 网格布局，每张壁纸右下角显示质量分（如 87 分）
- 顶部工具栏：单选模式（默认）/ 多选模式切换按钮
- 多选模式下：每张缩略图左上角显示勾选框，底部出现操作栏（"创建壁纸组" / "收藏选中" / "设为壁纸"）
- 点击 → 全屏预览，底部"设为壁纸" + "收藏" + "加入壁纸组"按钮
- 左右滑动切换

### 7.5 壁纸组页

- 网格布局展示所有壁纸组卡片
- 每张卡片：组名 + 首张壁纸缩略图 + 壁纸数量 + 轮播状态（"轮播中" / "已暂停"）
- 点击卡片 → 进入组详情页

### 7.6 壁纸组详情页

- 顶部：组名（可编辑）+ 轮播开关
- 中部：壁纸网格，支持拖拽排序，每张可删除
- 右上角："添加壁纸"按钮 → 跳转画廊或收藏夹多选
- 底部：轮播状态区
  - 未启动："启动轮播"主按钮
  - 已启动（系统管理）："轮播中（系统管理）"状态 + "立即换一张"按钮 + "打开系统壁纸设置"链接
  - 提示文字："轮播由 macOS 系统管理，App 关闭后也会自动切换"

### 7.7 收藏夹页

- 网格布局，按收藏时间倒序
- 每张壁纸下方显示来源（电影名/UP主名）和收藏日期
- 长按/右键 → 设为壁纸 / 加入壁纸组 / 删除

---

## 八、数据指标

### 8.1 核心指标

| 指标 | 定义 | 目标 |
|------|------|------|
| 搜索到首张壁纸时间 | 从提交搜索到画廊出现的耗时 | < 30s（电影）/ < 60s（B 站） |
| 壁纸设置成功率 | 用户点击"设为壁纸"到成功的比例 | > 95% |
| 单次会话设壁纸数 | 用户在一次会话中设置壁纸的次数 | ≥ 1 |
| 壁纸组创建率 | 创建过至少 1 个壁纸组的用户占比 | > 40% |
| 轮播启用率 | 启用过轮播功能的用户占比 | > 30% |
| 7 日留存率 | 首次使用后 7 天再次打开的比例 | > 30% |

### 8.2 埋点需求

| 事件名 | 触发时机 | 关键参数 |
|--------|---------|---------|
| search_movie | 用户提交电影搜索 | keyword |
| search_uploader | 用户提交 UP 主搜索 | keyword |
| movie_selected | 用户选择电影 | movie_id, title |
| wallpaper_generated | 壁纸生成完成 | source, frame_count, duration |
| wallpaper_set | 用户设为壁纸 | wallpaper_id, source, type(single/group) |
| wallpaper_favorited | 用户收藏壁纸 | wallpaper_id, source |
| group_created | 用户创建壁纸组 | group_name, wallpaper_count, source |
| rotation_started | 用户启动轮播 | group_id, interval, mode |
| rotation_switched | 系统自动切换壁纸 | group_id, from_id, to_id |
| generation_failed | 生成失败 | source, error_type |

---

## 九、验收标准

### 9.1 功能验收

| 编号 | 验收项 | 验收标准 |
|------|--------|---------|
| AC-1 | 电影搜索 | 输入"盗梦空间" → 3 秒内返回 ≥ 1 条结果，含海报和基本信息 |
| AC-2 | 电影壁纸生成 | 选择电影 → TMDB backdrop 立即展示 → 60 秒内画廊出现 ≥ 10 张壁纸 |
| AC-3 | B 站 UP 主搜索 | 输入"linksphotoshop" → 返回该 UP 主，含头像和粉丝数 |
| AC-4 | B 站壁纸生成 | 选择 UP 主 → 90 秒内画廊出现 ≥ 10 张壁纸 |
| AC-5 | AI 筛选质量 | 生成的壁纸中运动模糊帧占比 < 5%，无重复帧，无黑边帧 |
| AC-6 | 设壁纸 | 点击"设为壁纸" → 桌面壁纸在 3 秒内更换成功 |
| AC-7 | 壁纸组创建 | 在画廊多选 5 张 → 创建壁纸组 → 组内可见 5 张 |
| AC-8 | 壁纸组排序 | 拖拽调整壁纸顺序 → 关闭重开组详情 → 顺序保持 |
| AC-9 | 轮播启动 | 创建组 → 点击"启动轮播" → ~/Pictures/FrameWall/ 出现该组壁纸 → 首次弹出系统设置引导 |
| AC-10 | 轮播文件替换 | 切换到另一个组 → FrameWall 文件夹内容更新为新组壁纸 → 系统继续轮播 |
| AC-11 | 轮播暂停 | 暂停轮播 → 设为单张静态壁纸 → 系统不再自动切换 |
| AC-12 | 立即换一张 | 点击"立即换一张" → 桌面壁纸立即切换为下一张 |
| AC-13 | 收藏 | 收藏壁纸 → 打开收藏夹 → 可见且可重新设为壁纸 |
| AC-14 | 设置生效 | 修改壁纸数量为 50 → 下次搜索生成 50 张 |
| AC-15 | 异常降级 | 电影无预告片时 → 仅展示 TMDB backdrop，不崩溃 |
| AC-16 | 异常跳过 | B 站某视频下载失败 → 跳过该视频，其余正常处理 |
| AC-17 | 异常-文件丢失 | 轮播时某壁纸文件被删 → macOS 自动跳过，不报错 |

### 9.2 性能验收

| 验收项 | 标准 |
|--------|------|
| 首屏渲染 | 搜索结果页 < 1 秒渲染完成 |
| 壁纸生成（电影） | < 60 秒（含 TMDB + 1 个预告片） |
| 壁纸生成（B 站 15 个视频） | < 120 秒 |
| 内存占用 | 处理期间峰值 < 1.5GB |
| 存储清理 | 处理完成后临时视频文件自动删除，仅保留壁纸图片 |

---

## 十、技术方案概要

### 10.1 技术栈

| 层 | 技术 | 说明 |
|----|------|------|
| UI | SwiftUI | macOS 原生，DMG 分发 |
| 视频处理 | AVFoundation | 视频解码、帧提取 |
| 图像分析 | Core Image + vImage | 直方图、Laplacian、像素统计 |
| 感知哈希 | pHash（自实现或 Vision 框架） | 去重 |
| 视频下载 | yt-dlp（独立二进制嵌入 bundle） | 支持 YouTube + Bilibili，无 App Store 限制 |
| API | TMDB API + Bilibili API | 元数据与搜索 |
| 壁纸设置 | NSWorkspace | macOS 桌面壁纸 API（单张设置，可靠） |
| 壁纸轮播 | macOS 系统原生文件夹轮播 | App 写壁纸到 ~/Pictures/FrameWall/，系统原生定时器轮播；首次需用户在系统设置中添加文件夹 |
| 系统设置跳转 | `x-apple.systempreferences:com.apple.Wallpaper-Settings.extension` | 深链接打开系统壁纸设置页 |
| 存储 | Core Data / SwiftData | 收藏夹 + 壁纸组持久化 |
| 分发签名 | Developer ID + Notarization | DMG 分发，用户首次打开提示"已验证开发者" |
| 临时文件 | FileManager + autoreleasepool | 处理完即清 |

### 10.2 核心管线

```
[搜索] → [元数据获取] → [视频下载] → [AVAsset 帧提取]
  → [Core Image 评分] → [pHash 去重] → [排名筛选]
  → [壁纸画廊]
      ├─ [NSImage 壁纸适配] → [NSWorkspace 设壁纸]（单张）
      └─ [壁纸组创建] → [写入 ~/Pictures/FrameWall/] → [macOS 系统原生轮播]（轮播）
```

### 10.3 关键依赖

- **TMDB API**：需申请 API Key（免费），用于电影搜索和元数据
- **yt-dlp**：开源命令行工具，需打包二进制到 App bundle
- **Bilibili API**：非官方 API，需处理反爬和 Cookie 鉴权
- **YouTube Data API**：搜索预告片（可选，也可用 yt-dlp 搜索功能替代）

### 10.4 已知风险

| 风险 | 影响 | 缓解 |
|------|------|------|
| yt-dlp 版本更新导致 B 站/YouTube 下载失效 | 下载功能不可用 | yt-dlp 二进制可热更新（检查新版 → 替换 bundle 内二进制）；抽象下载层接口 |
| B 站 API 变更或反爬 | B 站模式不可用 | 抽象下载层接口，便于切换实现；B 站不可用时降级为仅电影模式 |
| TMDB API 限流 | 搜索变慢 | 本地缓存搜索结果，减少重复请求 |
| 预告片画面 ≠ 正片经典画面 | 壁纸质量不如预期 | MVP 接受此限制；V2 可考虑社区经典帧库 |
| DMG 分发用户信任问题 | 用户不敢装未签名 App | Developer ID 签名 + 公证，首次打开提示"Apple 已验证" |

---

## 十一、版本规划

| 版本 | 功能 | 目标 |
|------|------|------|
| **MVP v1.0** | 电影搜索 + TMDB/预告片抽帧 + B 站 UP 主抽帧 + AI 筛选 + 画廊 + 壁纸组 + 轮播规则 + 设壁纸 + 收藏夹 | DMG 发布（Gumroad ¥1） |
| **V2** | CoreML 美学评分模型 + 多显示器支持 + 滤镜/调色 + 时间段轮播（早晚不同壁纸组） | 体验升级 |
| **V3** | 社区经典帧数据库（用户贡献 + 投票） | 壁纸生态 |
| **V4** | iOS 版（保存到相册 → Shortcuts 设壁纸） | 跨平台 |

---

## 十二、待确认问题

| 编号 | 问题 | 状态 |
|------|------|------|
| Q1 | 产品名称 | 已确认：FrameWall |
| Q2 | TMDB API Key 是否已申请？ | 待确认（Lin 后续申请） |
| Q3 | yt-dlp 二进制嵌入方式 | 已定：独立二进制嵌入 bundle，子进程调用，支持热更新 |
| Q4 | B 站 API 鉴权方式（Cookie vs 爬虫）？ | 技术调研中 |
| Q5 | 是否需要用户登录/账号系统？MVP 建议不需要 | 待确认 |
| Q6 | 分发渠道 | 已定：DMG + Developer ID 公证，Gumroad 支付 |
