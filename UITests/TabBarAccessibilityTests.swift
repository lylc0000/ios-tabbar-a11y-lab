import UIKit
import XCTest

final class TabBarAccessibilityTests: XCTestCase {
    private struct ModeConfig {
        let id: String
        let expectedTabs: [String]
    }

    private let modes: [ModeConfig] = [
        ModeConfig(id: "uikit_native", expectedTabs: ["首页", "消息", "发现", "我的"]),
        ModeConfig(id: "uikit_custom_subview", expectedTabs: ["首页", "消息", "发现", "我的"]),
        ModeConfig(id: "uikit_custom_center_btn", expectedTabs: ["首页", "消息", "发布", "发现", "我的"]),
        ModeConfig(id: "uikit_hidden_overlay_static", expectedTabs: ["首页", "消息", "发现", "我的"]),
        ModeConfig(id: "uikit_hidden_overlay_scroll", expectedTabs: ["首页", "消息", "发布", "发现", "我的"]),
        ModeConfig(id: "uikit_manual_a11y_elements", expectedTabs: ["首页", "消息", "发现", "我的"]),
        ModeConfig(id: "swiftui_legacy_tabitem", expectedTabs: ["首页", "消息", "发现", "我的"]),
        ModeConfig(id: "swiftui_modern_tab", expectedTabs: ["首页", "消息", "发现", "我的"]),
        ModeConfig(id: "swiftui_hidden_custom_bar", expectedTabs: ["首页", "消息", "发现", "我的"]),
        ModeConfig(id: "swiftui_page_overlay_bar", expectedTabs: ["首页", "消息", "发现", "我的"]),
    ]

    override func setUpWithError() throws {
        continueAfterFailure = true
    }

    func testDumpAllTabBarModes() throws {
        for mode in modes {
            runModeAudit(mode)
        }
    }

    private func runModeAudit(_ mode: ModeConfig) {
        let app = XCUIApplication()
        app.launchArguments = ["-mode", mode.id]
        app.launch()

        // 等待首帧与异步 accessibilityElements 初始化完成
        Thread.sleep(forTimeInterval: 1.0)

        let coldSnapshot = captureSnapshot(app: app, expectedTabs: mode.expectedTabs, stage: "cold_launch")

        // 尝试切换到“我的”标签（模拟用户切页行为，验证是否“切一次短暂恢复”）
        let switchedToProfileMethod = tapTab(app: app, title: "我的", fallbackNormalizedX: 0.875)
        Thread.sleep(forTimeInterval: 0.6)
        let afterProfileSnapshot = captureSnapshot(app: app, expectedTabs: mode.expectedTabs, stage: "after_switch_to_profile")

        // 再切回“首页”
        let switchedBackHomeMethod = tapTab(app: app, title: "首页", fallbackNormalizedX: 0.125)
        Thread.sleep(forTimeInterval: 0.6)
        let afterHomeSnapshot = captureSnapshot(app: app, expectedTabs: mode.expectedTabs, stage: "after_switch_back_home")

        let report: [String: Any] = [
            "mode": mode.id,
            "iosVersion": UIDevice.current.systemVersion,
            "deviceModel": UIDevice.current.model,
            "expectedTabs": mode.expectedTabs,
            "switchToProfileMethod": switchedToProfileMethod,
            "switchBackHomeMethod": switchedBackHomeMethod,
            "coldLaunch": coldSnapshot,
            "afterSwitchToProfile": afterProfileSnapshot,
            "afterSwitchBackHome": afterHomeSnapshot,
        ]

        if let data = try? JSONSerialization.data(withJSONObject: report, options: []),
           let jsonStr = String(data: data, encoding: .utf8) {
            print("A11Y_JSON_BEGIN \(jsonStr) A11Y_JSON_END")
            let attach = XCTAttachment(data: data, uniformTypeIdentifier: "public.json")
            attach.name = "a11y_\(mode.id).json"
            attach.lifetime = .keepAlways
            add(attach)
        }

        app.terminate()
    }

    private func tapTab(app: XCUIApplication, title: String, fallbackNormalizedX: CGFloat) -> String {
        let tabBarBtn = app.tabBars.buttons[title].firstMatch
        if tabBarBtn.exists && tabBarBtn.isHittable {
            tabBarBtn.tap()
            return "tabBars.buttons.tap"
        }
        let anyBtn = app.buttons[title].firstMatch
        if anyBtn.exists && anyBtn.isHittable {
            anyBtn.tap()
            return "buttons.tap"
        }
        let anyElem = app.descendants(matching: .any)[title].firstMatch
        if anyElem.exists && anyElem.isHittable {
            anyElem.tap()
            return "descendants.tap"
        }
        // 模拟屏幕识别 / 盲点底部固定位置
        let coord = app.coordinate(withNormalizedOffset: CGVector(dx: fallbackNormalizedX, dy: 0.94))
        coord.tap()
        return "coordinate_fallback_tap"
    }

    private func captureSnapshot(app: XCUIApplication, expectedTabs: [String], stage: String) -> [String: Any] {
        let tabBarList: [[String: Any]] = app.tabBars.allElementsBoundByIndex.map { bar in
            let childBtnLabels = bar.buttons.allElementsBoundByIndex.map { btn in
                [
                    "label": btn.label,
                    "identifier": btn.identifier,
                    "isHittable": btn.isHittable,
                    "isSelected": btn.isSelected,
                    "frame": formatFrame(btn.frame),
                ] as [String: Any]
            }
            return [
                "label": bar.label,
                "identifier": bar.identifier,
                "exists": bar.exists,
                "isHittable": bar.isHittable,
                "frame": formatFrame(bar.frame),
                "buttonCount": childBtnLabels.count,
                "buttons": childBtnLabels,
            ]
        }

        var tabChecks: [[String: Any]] = []
        for title in expectedTabs {
            let inTabBar = app.tabBars.buttons[title].firstMatch
            let inButtons = app.buttons[title].firstMatch
            let inAny = app.descendants(matching: .any)[title].firstMatch

            let primary: XCUIElement? = inTabBar.exists ? inTabBar : (inButtons.exists ? inButtons : (inAny.exists ? inAny : nil))
            tabChecks.append([
                "title": title,
                "existsInTabBarButtons": inTabBar.exists,
                "hittableInTabBarButtons": inTabBar.exists ? inTabBar.isHittable : false,
                "existsInButtons": inButtons.exists,
                "hittableInButtons": inButtons.exists ? inButtons.isHittable : false,
                "existsAnywhere": inAny.exists,
                "hittableAnywhere": inAny.exists ? inAny.isHittable : false,
                "isSelected": primary?.isSelected ?? false,
                "elementType": primary.map { String(describing: $0.elementType.rawValue) } ?? "none",
                "identifier": primary?.identifier ?? "",
                "frame": primary.map { formatFrame($0.frame) } ?? "none",
            ])
        }

        let allButtons: [[String: Any]] = app.buttons.allElementsBoundByIndex.map { btn in
            [
                "label": btn.label,
                "identifier": btn.identifier,
                "isHittable": btn.isHittable,
                "isSelected": btn.isSelected,
                "frame": formatFrame(btn.frame),
            ]
        }

        let activeLabel = app.staticTexts["active_page_label"].firstMatch
        let activePageText = activeLabel.exists ? activeLabel.label : ""

        var auditIssues: [String] = []
        let runVisualAudit = ProcessInfo.processInfo.environment["RUN_VISUAL_AUDIT"] == "1"
        if runVisualAudit, #available(iOS 17.0, *) {
            do {
                try app.performAccessibilityAudit(for: .all) { issue in
                    auditIssues.append(issue.compactDescription)
                    return true
                }
            } catch {
                auditIssues.append("audit_error: \(error.localizedDescription)")
            }
        }

        return [
            "stage": stage,
            "activePageText": activePageText,
            "tabBarCount": tabBarList.count,
            "tabBars": tabBarList,
            "tabChecks": tabChecks,
            "allButtonsCount": allButtons.count,
            "allButtons": allButtons,
            "auditIssues": auditIssues,
            "debugDescription": app.debugDescription,
        ]
    }

    private func formatFrame(_ rect: CGRect) -> String {
        return String(format: "(%.1f, %.1f, %.1f, %.1f)", rect.origin.x, rect.origin.y, rect.size.width, rect.size.height)
    }
}
