import UIKit
import SwiftUI

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    static weak var shared: SceneDelegate?
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        SceneDelegate.shared = self

        let win = UIWindow(windowScene: windowScene)
        self.window = win

        if let launchMode = Self.parseLaunchMode() {
            win.rootViewController = makeRootViewController(for: launchMode)
        } else {
            win.rootViewController = makeMenuRoot()
        }
        win.makeKeyAndVisible()
    }

    static func parseLaunchMode() -> TestMode? {
        let args = ProcessInfo.processInfo.arguments
        if let idx = args.firstIndex(of: "-mode"), idx + 1 < args.count {
            return TestMode(rawValue: args[idx + 1])
        }
        return nil
    }

    func switchTo(mode: TestMode?) {
        guard let win = window else { return }
        if let mode = mode {
            win.rootViewController = makeRootViewController(for: mode)
        } else {
            win.rootViewController = makeMenuRoot()
        }
        UIAccessibility.post(notification: .screenChanged, argument: nil)
    }

    private func makeMenuRoot() -> UIViewController {
        let menu = HomeMenuViewController(style: .insetGrouped)
        return UINavigationController(rootViewController: menu)
    }

    private func makeRootViewController(for mode: TestMode) -> UIViewController {
        switch mode {
        case .uikitNative:
            return UIKitNativeTabBarController()
        case .uikitCustomSubview:
            return UIKitCustomSubviewTabBarController()
        case .uikitCustomCenterBtn:
            return UIKitCenterButtonTabBarController()
        case .uikitHiddenOverlayStatic:
            return UIKitHiddenOverlayTabBarController(useFullScreenScrollFeed: false)
        case .uikitHiddenOverlayScroll:
            return UIKitHiddenOverlayTabBarController(useFullScreenScrollFeed: true)
        case .uikitManualA11yElements:
            return UIKitManualA11yTabBarController()
        case .uikitToolbarNative:
            return UIKitToolbarDemoFactory.makeNative()
        case .uikitToolbarCustomSubview:
            return UIKitToolbarDemoFactory.makeCustomSubview()
        case .uikitNavBarNative:
            return UIKitNavBarDemoFactory.makeNative()
        case .uikitNavBarCustomSubview:
            return UIKitNavBarDemoFactory.makeCustomSubview()
        case .swiftuiLegacyTabItem:
            return UIHostingController(rootView: SwiftUILegacyTabItemView())
        case .swiftuiModernTab:
            return UIHostingController(rootView: SwiftUIModernTabView())
        case .swiftuiHiddenCustomBar:
            return UIHostingController(rootView: SwiftUIHiddenCustomBarView())
        case .swiftuiPageOverlayBar:
            return UIHostingController(rootView: SwiftUIPageOverlayBarView())
        }
    }
}
