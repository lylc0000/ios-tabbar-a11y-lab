# ios-tabbar-a11y-lab

> Minimal iOS UIKit & SwiftUI TabBar VoiceOver / Accessibility Tree Regression Lab (iOS 27.2 vs iOS 27.3+).
>
> 用于定位和复现 **iOS 27.3 起部分第三方 App 底部标签栏无法被旁白（VoiceOver）朗读/聚焦** 问题的最小对照实验工程。

## 背景说明

自 **iOS 27.3**（Beta 至 2026-12-14 正式版）起，大量用户反馈 QQ、抖音等第三方 App 的底部 Tab 栏无法被旁白获取焦点，而苹果自带 App、微信等则保持正常；且同一套 App 在 **iOS 27.2.1** 上完全正常。

本仓库内置了 **10 种最常见的 iOS 底部标签栏实现方式（UIKit 6 种 + SwiftUI 4 种）**，同时支持：

1. **云端 GitHub Actions 自动对比无障碍树**：通过 `XCUITest` 在 iOS 模拟器中逐个冷启动 10 种模式，记录“冷启动 → 切换到‘我的’ → 切回‘首页’”三个阶段的完整无障碍节点树（`debugDescription`）、`tabBars`、`buttons`、`isHittable` 与 `performAccessibilityAudit()`，并在双版本（如 iOS 27.2 vs iOS 27.3）可用时自动输出逐项 Diff。
2. **真机同包 A/B 对照测试**：工作流自动编出未签名 `.ipa`（分别提供 `UIDesignRequiresCompatibility = false` 液态玻璃路径与 `true` 旧兼容路径两个包），同一份二进制包安装到 iOS 27.2.1 与 iOS 27.3 真机即可用旁白直接验证差异，并可直接打包提交给 Apple Feedback Assistant。

---

## 内置的 10 种底部标签栏变体

### UIKit `UITabBar` 变体（6 种）

| 模式 ID | 名称 | 实现方式 |
| --- | --- | --- |
| `uikit_native` | UIKit-1：标准原生 `UITabBar` | 对照组：标准 `UITabBarController` + `UITabBarItem`（类似系统 App / 微信） |
| `uikit_custom_subview` | UIKit-2：魔改 `UITabBar` | 隐藏系统 `UITabBarButton`，往 `UITabBar` 内直接 `addSubview` 自定义按钮 |
| `uikit_custom_center_btn` | UIKit-3：原生 `UITabBar` + 中间凸起按钮 | 重排原生按钮位置并重写 `hitTest` 托管中间“发布”按钮 |
| `uikit_hidden_overlay_static` | UIKit-4：隐藏系统底栏 + 静态页自绘浮层 | `tabBar.isHidden = true`，底部叠自定义 `UIView`（设 `.tabBar` trait） |
| `uikit_hidden_overlay_scroll` | UIKit-5：隐藏系统底栏 + 全屏滚流浮层 | 仿抖音：全屏垂直分页 `UICollectionView` 上盖半透明自定义底栏（含中间发布键） |
| `uikit_manual_a11y_elements` | UIKit-6：自绘底栏 + 手动 `accessibilityElements` | 异步动态挂载 `accessibilityElements` 与选中态 |

### SwiftUI `TabView` 变体（4 种）

| 模式 ID | 名称 | 实现方式 |
| --- | --- | --- |
| `swiftui_legacy_tabitem` | SwiftUI-1：传统 `TabView` + `.tabItem` | iOS 13–17 传统写法 |
| `swiftui_modern_tab` | SwiftUI-2：现代 `TabView` + `Tab(...)` | iOS 18+/26+/27+ 新 API |
| `swiftui_hidden_custom_bar` | SwiftUI-3：隐藏系统底栏 + `safeAreaInset` 自绘栏 | `.toolbar(.hidden, for: .tabBar)` + 底部自定义 `HStack` 按钮栏 |
| `swiftui_page_overlay_bar` | SwiftUI-4：分页 `TabView(.page)` + `ZStack` 浮层栏 | 全屏横向分页容器 + 底部浮层自定义栏 |

---

## 使用方法

### 1. 在 GitHub Actions 里直接运行（无需 Mac）

1. 将本目录推送到你自己的 GitHub 仓库（**公开仓库可免费使用 macOS `xcode-27` 托管机**）。
2. 推送后工作流会自动触发，也可以进入 **Actions → iOS TabBar Accessibility Matrix & IPA Build → Run workflow** 手动触发。
3. 运行完成后：
   * 直接在本次 Action 的 **Summary（摘要页）** 即可阅读完整的 Markdown 报告与（当 27.3 模拟器上线后的）27.2 vs 27.3 Diff 结论。
   * 在 **Artifacts** 中可下载：
     * `a11y-simulator-reports`：完整 `summary.json`、`summary.md` 以及每个模式的原始无障碍树文本 `trees/*.txt`。
     * `TabBarA11yLab-Unsigned-IPAs`：两个未签名 `.ipa`（液态玻璃版 & 旧兼容模式版），可用于真机自签/重签对照实测。

> **关于模拟器测试边界的说明**：iOS 模拟器不包含真机 VoiceOver 守护进程，本 CI 抓取的是 UIKit/SwiftUI 暴露给系统无障碍服务（也是旁白读取）的底层无障碍元素树。若 27.2 与 27.3 模拟器报告出现差异，可直接锁死为 UIKit/SwiftUI 无障碍树回归；若两者完全一致，则可排除无障碍树丢失，将问题精准锁定在真机 VoiceOver 焦点遍历层。

### 2. 本地手动对比两份 JSON 报告

```bash
python3 scripts/parse_and_diff_reports.py diff \
  reports/ios_27.2_compat_false/summary.json \
  reports/ios_27.3_compat_false/summary.json \
  diff_report.md
```

### 3. 本地用 Xcode / XcodeGen 生成工程

```bash
brew install xcodegen
xcodegen generate
open TabBarA11yLab.xcodeproj
```

支持冷启动参数直达任意模式（便于 `XCUITest` 或自动化脚本调用）：

```text
-mode uikit_hidden_overlay_scroll
```
