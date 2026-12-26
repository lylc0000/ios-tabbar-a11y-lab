import Foundation

enum TestMode: String, CaseIterable {
    // UIKit UITabBar 变体 (6 种)
    case uikitNative = "uikit_native"
    case uikitCustomSubview = "uikit_custom_subview"
    case uikitCustomCenterBtn = "uikit_custom_center_btn"
    case uikitHiddenOverlayStatic = "uikit_hidden_overlay_static"
    case uikitHiddenOverlayScroll = "uikit_hidden_overlay_scroll"
    case uikitManualA11yElements = "uikit_manual_a11y_elements"
    case uikitToolbarNative = "uikit_toolbar_native"
    case uikitToolbarCustomSubview = "uikit_toolbar_custom_subview"
    case uikitNavBarNative = "uikit_navbar_native"
    case uikitNavBarCustomSubview = "uikit_navbar_custom_subview"

    // SwiftUI TabView 变体 (4 种)
    case swiftuiLegacyTabItem = "swiftui_legacy_tabitem"
    case swiftuiModernTab = "swiftui_modern_tab"
    case swiftuiHiddenCustomBar = "swiftui_hidden_custom_bar"
    case swiftuiPageOverlayBar = "swiftui_page_overlay_bar"

    var isUIKit: Bool {
        switch self {
        case .uikitNative, .uikitCustomSubview, .uikitCustomCenterBtn,
             .uikitHiddenOverlayStatic, .uikitHiddenOverlayScroll, .uikitManualA11yElements,
             .uikitToolbarNative, .uikitToolbarCustomSubview,
             .uikitNavBarNative, .uikitNavBarCustomSubview:
            return true
        case .swiftuiLegacyTabItem, .swiftuiModernTab,
             .swiftuiHiddenCustomBar, .swiftuiPageOverlayBar:
            return false
        }
    }

    var title: String {
        switch self {
        case .uikitNative:
            return "UIKit-1：标准原生 UITabBar"
        case .uikitCustomSubview:
            return "UIKit-2：魔改 UITabBar（隐藏原生+自绘子按钮）"
        case .uikitCustomCenterBtn:
            return "UIKit-3：原生 UITabBar + 中间凸起按钮"
        case .uikitHiddenOverlayStatic:
            return "UIKit-4：隐藏系统底栏 + 静态页自绘浮层"
        case .uikitHiddenOverlayScroll:
            return "UIKit-5：隐藏系统底栏 + 全屏滚流浮层（仿抖音）"
        case .uikitManualA11yElements:
            return "UIKit-6：自绘底栏 + 手动 accessibilityElements"
        case .uikitToolbarNative:
            return "UIKit-7：标准原生 UIToolbar"
        case .uikitToolbarCustomSubview:
            return "UIKit-8：魔改 UIToolbar（内部自绘子按钮）"
        case .uikitNavBarNative:
            return "UIKit-9：标准原生 UINavigationBar"
        case .uikitNavBarCustomSubview:
            return "UIKit-10：魔改 UINavigationBar（内部自绘子按钮）"
        case .swiftuiLegacyTabItem:
            return "SwiftUI-1：传统 TabView + .tabItem"
        case .swiftuiModernTab:
            return "SwiftUI-2：现代 TabView + Tab(...)"
        case .swiftuiHiddenCustomBar:
            return "SwiftUI-3：隐藏系统底栏 + safeAreaInset 自绘栏"
        case .swiftuiPageOverlayBar:
            return "SwiftUI-4：分页 TabView(.page) + ZStack 浮层栏"
        }
    }

    var subtitle: String {
        switch self {
        case .uikitNative:
            return "对照组：标准 UITabBarController + UITabBarItem（类似系统 App/微信）"
        case .uikitCustomSubview:
            return "隐藏系统 UITabBarButton，在 UITabBar 内直接 addSubview 自定义按钮"
        case .uikitCustomCenterBtn:
            return "原生 UITabBar 重排位置并重写 hitTest 托管中间“发布”按钮"
        case .uikitHiddenOverlayStatic:
            return "tabBar.isHidden = true，底部叠自定义 UIView 并设 .tabBar 特征"
        case .uikitHiddenOverlayScroll:
            return "全屏分页 UICollectionView 之上盖半透明自定义底栏（含中间发布键）"
        case .uikitManualA11yElements:
            return "自定义底栏容器异步更新 accessibilityElements 与选中状态"
        case .uikitToolbarNative:
            return "标准 UINavigationController 底部 UIToolbar + UIBarButtonItem"
        case .uikitToolbarCustomSubview:
            return "隐藏 UIToolbar 原生项，在 UIToolbar 内部直接 addSubview 自定义按钮"
        case .uikitNavBarNative:
            return "标准 UINavigationBar + UIBarButtonItem"
        case .uikitNavBarCustomSubview:
            return "在 UINavigationBar 内部直接 addSubview 自定义按钮"
        case .swiftuiLegacyTabItem:
            return "iOS 13-17 传统 SwiftUI .tabItem 写法"
        case .swiftuiModernTab:
            return "iOS 18+/26+/27+ 现代 Tab(...) 写法"
        case .swiftuiHiddenCustomBar:
            return ".toolbar(.hidden, for: .tabBar) + safeAreaInset 底部自定义按钮栏"
        case .swiftuiPageOverlayBar:
            return "横向分页 .tabViewStyle(.page) + ZStack 底部自定义栏"
        }
    }

    var hasCenterPublishButton: Bool {
        switch self {
        case .uikitCustomCenterBtn, .uikitHiddenOverlayScroll:
            return true
        default:
            return false
        }
    }

    static var uikitModes: [TestMode] { allCases.filter { $0.isUIKit } }
    static var swiftuiModes: [TestMode] { allCases.filter { !$0.isUIKit } }
}

struct TabSpec {
    let index: Int
    let title: String
    let systemImage: String
    let identifier: String

    static let standardFour: [TabSpec] = [
        TabSpec(index: 0, title: "首页", systemImage: "house", identifier: "tab_home"),
        TabSpec(index: 1, title: "消息", systemImage: "message", identifier: "tab_messages"),
        TabSpec(index: 2, title: "发现", systemImage: "safari", identifier: "tab_discover"),
        TabSpec(index: 3, title: "我的", systemImage: "person", identifier: "tab_profile"),
    ]
}
