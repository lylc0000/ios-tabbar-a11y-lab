import UIKit
import XCTest

final class TabBarAccessibilityTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = true
    }

    // 10 种模式拆分为独立测试用例，互不阻塞
    func test_01_uikit_native() throws {
        try runModeAudit(id: "uikit_native", expectedTabs: ["首页", "消息", "发现", "我的"])
    }

    func test_02_uikit_custom_subview() throws {
        try runModeAudit(id: "uikit_custom_subview", expectedTabs: ["首页", "消息", "发现", "我的"])
    }

    func test_03_uikit_custom_center_btn() throws {
        try runModeAudit(id: "uikit_custom_center_btn", expectedTabs: ["首页", "消息", "发布", "发现", "我的"])
    }

    func test_04_uikit_hidden_overlay_static() throws {
        try runModeAudit(id: "uikit_hidden_overlay_static", expectedTabs: ["首页", "消息", "发现", "我的"])
    }

    func test_05_uikit_hidden_overlay_scroll() throws {
        try runModeAudit(id: "uikit_hidden_overlay_scroll", expectedTabs: ["首页", "消息", "发布", "发现", "我的"])
    }

    func test_06_uikit_manual_a11y_elements() throws {
        try runModeAudit(id: "uikit_manual_a11y_elements", expectedTabs: ["首页", "消息", "发现", "我的"])
    }

    func test_07_swiftui_legacy_tabitem() throws {
        try runModeAudit(id: "swiftui_legacy_tabitem", expectedTabs: ["首页", "消息", "发现", "我的"])
    }

    func test_08_swiftui_modern_tab() throws {
        try runModeAudit(id: "swiftui_modern_tab", expectedTabs: ["首页", "消息", "发现", "我的"])
    }

    func test_09_swiftui_hidden_custom_bar() throws {
        try runModeAudit(id: "swiftui_hidden_custom_bar", expectedTabs: ["首页", "消息", "发现", "我的"])
    }

    func test_10_swiftui_page_overlay_bar() throws {
        try runModeAudit(id: "swiftui_page_overlay_bar", expectedTabs: ["首页", "消息", "发现", "我的"])
    }

    func test_11_uikit_toolbar_native() throws {
        try runModeAudit(id: "uikit_toolbar_native", expectedTabs: ["首页", "消息", "发现", "我的"])
    }

    func test_12_uikit_toolbar_custom_subview() throws {
        try runModeAudit(id: "uikit_toolbar_custom_subview", expectedTabs: ["首页", "消息", "发现", "我的"])
    }

    func test_13_uikit_navbar_native() throws {
        try runModeAudit(id: "uikit_navbar_native", expectedTabs: ["首页", "消息", "发现", "我的"])
    }

    func test_14_uikit_navbar_custom_subview() throws {
        try runModeAudit(id: "uikit_navbar_custom_subview", expectedTabs: ["首页", "消息", "发现", "我的"])
    }

    // MARK: - Core Audit Runner

    private func runModeAudit(id: String, expectedTabs: [String]) throws {
        let app = XCUIApplication()
        app.launchArguments = ["-mode", id]
        app.launch()

        // 等待窗口就绪与首帧异步布局稳定
        _ = app.wait(for: .runningForeground, timeout: 10)
        Thread.sleep(forTimeInterval: 1.2)

        let coldSnapshot = captureStage(app: app, expectedTabs: expectedTabs, stage: "cold_launch")

        // 切换到“我的”标签（用坐标直接点对应位置或无障碍节点，避免阻塞超时）
        let switchedToProfileMethod = tapTab(app: app, title: "我的", snapshotInfo: coldSnapshot, fallbackNormalizedX: 0.875)
        Thread.sleep(forTimeInterval: 0.8)
        let afterProfileSnapshot = captureStage(app: app, expectedTabs: expectedTabs, stage: "after_switch_to_profile")

        // 切回“首页”
        let switchedBackHomeMethod = tapTab(app: app, title: "首页", snapshotInfo: afterProfileSnapshot, fallbackNormalizedX: 0.125)
        Thread.sleep(forTimeInterval: 0.8)
        let afterHomeSnapshot = captureStage(app: app, expectedTabs: expectedTabs, stage: "after_switch_back_home")

        let report: [String: Any] = [
            "mode": id,
            "iosVersion": UIDevice.current.systemVersion,
            "deviceModel": UIDevice.current.model,
            "expectedTabs": expectedTabs,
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
            attach.name = "a11y_\(id).json"
            attach.lifetime = .keepAlways
            add(attach)
        }

        app.terminate()
    }

    private func tapTab(app: XCUIApplication, title: String, snapshotInfo: [String: Any], fallbackNormalizedX: CGFloat) -> String {
        if let checks = snapshotInfo["tabChecks"] as? [[String: Any]],
           let match = checks.first(where: { ($0["title"] as? String) == title }) {
            if (match["existsInTabBarButtons"] as? Bool) == true {
                let btn = app.tabBars.buttons[title].firstMatch
                if btn.exists && btn.isHittable {
                    btn.tap()
                    return "tabBars.buttons.tap"
                }
            }
            if (match["existsInButtons"] as? Bool) == true {
                let btn = app.buttons[title].firstMatch
                if btn.exists && btn.isHittable {
                    btn.tap()
                    return "buttons.tap"
                }
            }
        }
        // 兜底：模拟盲点/屏幕识别点击底部对应坐标
        let coord = app.coordinate(withNormalizedOffset: CGVector(dx: fallbackNormalizedX, dy: 0.94))
        coord.tap()
        return "coordinate_fallback_tap"
    }

    // MARK: - Single-Snapshot In-Memory Accessibility Tree Extraction

    private func captureStage(app: XCUIApplication, expectedTabs: [String], stage: String) -> [String: Any] {
        guard let root = try? app.snapshot() else {
            return [
                "stage": stage,
                "error": "snapshot_failed",
                "tabBarCount": 0,
                "tabBars": [],
                "tabChecks": expectedTabs.map { [
                    "title": $0,
                    "existsInTabBarButtons": false,
                    "hittableInTabBarButtons": false,
                    "existsInButtons": false,
                    "hittableInButtons": false,
                    "existsAnywhere": false,
                    "hittableAnywhere": false,
                    "isSelected": false,
                    "elementType": "none",
                    "identifier": "",
                    "frame": "none",
                ] as [String: Any] },
                "allButtonsCount": 0,
                "allButtons": [],
                "auditIssues": [],
                "debugDescription": "ERROR: app.snapshot() failed",
            ]
        }

        var tabBarSnapshots: [XCUIElementSnapshot] = []
        var allButtons: [XCUIElementSnapshot] = []
        var allNodes: [XCUIElementSnapshot] = []
        var activePageText = ""
        var treeLines: [String] = []

        func walk(_ node: XCUIElementSnapshot, depth: Int) {
            allNodes.append(node)
            let indent = String(repeating: "  ", count: depth)
            let typeName = elementTypeName(node.elementType)
            treeLines.append(
                "\(indent)\(typeName) label='\(node.label)' id='\(node.identifier)' sel=\(node.isSelected) en=\(node.isEnabled) frame=\(formatFrame(node.frame))"
            )

            if node.elementType == .tabBar {
                tabBarSnapshots.append(node)
            }
            if node.elementType == .button {
                allButtons.append(node)
            }
            if node.identifier == "active_page_label" && !node.label.isEmpty {
                activePageText = node.label
            }
            for child in node.children {
                walk(child, depth: depth + 1)
            }
        }
        walk(root, depth: 0)

        // 收集所有位于 XCUIElementTypeTabBar 内部的按钮
        var tabBarButtons: [XCUIElementSnapshot] = []
        func collectButtons(in node: XCUIElementSnapshot, into list: inout [XCUIElementSnapshot]) {
            if node.elementType == .button {
                list.append(node)
            }
            for child in node.children {
                collectButtons(in: child, into: &list)
            }
        }

        let tabBarList: [[String: Any]] = tabBarSnapshots.map { bar in
            var btns: [XCUIElementSnapshot] = []
            collectButtons(in: bar, into: &btns)
            tabBarButtons.append(contentsOf: btns)
            return [
                "label": bar.label,
                "identifier": bar.identifier,
                "exists": true,
                "isHittable": isLikelyHittable(bar),
                "frame": formatFrame(bar.frame),
                "buttonCount": btns.count,
                "buttons": btns.map { btnDict($0) },
            ]
        }

        let tabChecks: [[String: Any]] = expectedTabs.map { title in
            let inTabBar = tabBarButtons.first { $0.label == title }
            let inButtons = allButtons.first { $0.label == title }
            let inAny = allNodes.first { $0.label == title }
            let primary = inTabBar ?? inButtons ?? inAny

            return [
                "title": title,
                "existsInTabBarButtons": inTabBar != nil,
                "hittableInTabBarButtons": inTabBar.map { isLikelyHittable($0) } ?? false,
                "existsInButtons": inButtons != nil,
                "hittableInButtons": inButtons.map { isLikelyHittable($0) } ?? false,
                "existsAnywhere": inAny != nil,
                "hittableAnywhere": inAny.map { isLikelyHittable($0) } ?? false,
                "isSelected": primary?.isSelected ?? false,
                "elementType": primary.map { elementTypeName($0.elementType) } ?? "none",
                "identifier": primary?.identifier ?? "",
                "frame": primary.map { formatFrame($0.frame) } ?? "none",
            ]
        }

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
            "allButtons": allButtons.map { btnDict($0) },
            "auditIssues": auditIssues,
            "debugDescription": treeLines.joined(separator: "\n"),
        ]
    }

    private func isLikelyHittable(_ snap: XCUIElementSnapshot) -> Bool {
        return snap.isEnabled && snap.frame.width > 1 && snap.frame.height > 1
    }

    private func btnDict(_ snap: XCUIElementSnapshot) -> [String: Any] {
        return [
            "label": snap.label,
            "identifier": snap.identifier,
            "isHittable": isLikelyHittable(snap),
            "isSelected": snap.isSelected,
            "frame": formatFrame(snap.frame),
        ]
    }

    private func formatFrame(_ rect: CGRect) -> String {
        return String(format: "(%.1f, %.1f, %.1f, %.1f)", rect.origin.x, rect.origin.y, rect.size.width, rect.size.height)
    }

    private func elementTypeName(_ t: XCUIElement.ElementType) -> String {
        switch t {
        case .application: return "Application"
        case .window: return "Window"
        case .tabBar: return "TabBar"
        case .toolbar: return "Toolbar"
        case .button: return "Button"
        case .staticText: return "StaticText"
        case .navigationBar: return "NavigationBar"
        case .scrollView: return "ScrollView"
        case .collectionView: return "CollectionView"
        case .cell: return "Cell"
        case .image: return "Image"
        case .other: return "Other"
        default: return "Type(\(t.rawValue))"
        }
    }
}
