import UIKit

// MARK: - 7 & 8. UIToolbar 变体（标准原生 vs 魔改自定义子按钮）

enum UIKitToolbarDemoFactory {
    static func makeNative() -> UIViewController {
        let vc = ToolbarDemoContentViewController(modeTitle: TestMode.uikitToolbarNative.title)
        let items: [UIBarButtonItem] = [
            UIBarButtonItem(title: "首页", style: .plain, target: vc, action: #selector(ToolbarDemoContentViewController.onBarItemTap(_:))),
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            UIBarButtonItem(title: "消息", style: .plain, target: vc, action: #selector(ToolbarDemoContentViewController.onBarItemTap(_:))),
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            UIBarButtonItem(title: "发现", style: .plain, target: vc, action: #selector(ToolbarDemoContentViewController.onBarItemTap(_:))),
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            UIBarButtonItem(title: "我的", style: .plain, target: vc, action: #selector(ToolbarDemoContentViewController.onBarItemTap(_:))),
        ]
        vc.toolbarItems = items
        let nav = UINavigationController(rootViewController: vc)
        nav.isToolbarHidden = false
        return nav
    }

    static func makeCustomSubview() -> UIViewController {
        let vc = ToolbarDemoContentViewController(modeTitle: TestMode.uikitToolbarCustomSubview.title)
        // 提供一个空占位 item 让系统工具栏保持正常显示
        vc.toolbarItems = [UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)]
        let nav = UINavigationController(navigationBarClass: nil, toolbarClass: CustomSubviewToolbar.self)
        nav.viewControllers = [vc]
        nav.isToolbarHidden = false
        if let customToolbar = nav.toolbar as? CustomSubviewToolbar {
            customToolbar.onSelectTitle = { [weak vc] title in
                vc?.updateActiveLabel(title)
            }
        }
        return nav
    }
}

private final class CustomSubviewToolbar: UIToolbar {
    var onSelectTitle: ((String) -> Void)?
    private var customButtons: [UIButton] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupButtons()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func setupButtons() {
        for spec in TabSpec.standardFour {
            let btn = UIButton(type: .system)
            btn.setTitle(spec.title, for: .normal)
            btn.tag = spec.index
            btn.accessibilityLabel = spec.title
            btn.accessibilityIdentifier = "toolbar_\(spec.identifier)"
            btn.addTarget(self, action: #selector(didTap(_:)), for: .touchUpInside)
            addSubview(btn)
            customButtons.append(btn)
        }
        updateSelection(0)
    }

    private func updateSelection(_ index: Int) {
        for btn in customButtons {
            let sel = (btn.tag == index)
            btn.isSelected = sel
            btn.tintColor = sel ? .systemBlue : .secondaryLabel
            btn.accessibilityTraits = sel ? [.button, .selected] : [.button]
        }
    }

    @objc private func didTap(_ sender: UIButton) {
        updateSelection(sender.tag)
        onSelectTitle?(sender.currentTitle ?? "")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        // 隐藏系统 UIToolbar 原生内容容器，改由直接 addSubview 的自定义按钮承载
        for subview in subviews {
            let cls = String(describing: type(of: subview))
            if cls.contains("UIToolbarContentView") || cls.contains("ButtonBar") {
                subview.isHidden = true
                subview.isAccessibilityElement = false
            }
        }
        let count = CGFloat(max(customButtons.count, 1))
        let w = bounds.width / count
        let h: CGFloat = 44
        for (idx, btn) in customButtons.enumerated() {
            btn.frame = CGRect(x: CGFloat(idx) * w, y: 0, width: w, height: h)
            bringSubviewToFront(btn)
        }
    }
}

final class ToolbarDemoContentViewController: UIViewController {
    private let modeTitle: String
    private let statusLabel = UILabel()

    init(modeTitle: String) {
        self.modeTitle = modeTitle
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = modeTitle

        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "返回模式列表",
            style: .plain,
            target: self,
            action: #selector(onReturnHome)
        )
        navigationItem.leftBarButtonItem?.accessibilityIdentifier = "return_home_button"

        statusLabel.text = "\(modeTitle)\n当前选中：首页"
        statusLabel.numberOfLines = 0
        statusLabel.textAlignment = .center
        statusLabel.font = .preferredFont(forTextStyle: .title3)
        statusLabel.accessibilityIdentifier = "active_page_label"
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(statusLabel)

        NSLayoutConstraint.activate([
            statusLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
        ])
    }

    func updateActiveLabel(_ title: String) {
        statusLabel.text = "\(modeTitle)\n当前选中：\(title)"
    }

    @objc func onBarItemTap(_ sender: UIBarButtonItem) {
        updateActiveLabel(sender.title ?? "")
    }

    @objc private func onReturnHome() {
        SceneDelegate.shared?.switchTo(mode: nil)
    }
}

// MARK: - 9 & 10. UINavigationBar 变体（标准原生 vs 魔改自定义子按钮）

enum UIKitNavBarDemoFactory {
    static func makeNative() -> UIViewController {
        let vc = NavBarDemoContentViewController(modeTitle: TestMode.uikitNavBarNative.title, useCustomBar: false)
        return UINavigationController(rootViewController: vc)
    }

    static func makeCustomSubview() -> UIViewController {
        let vc = NavBarDemoContentViewController(modeTitle: TestMode.uikitNavBarCustomSubview.title, useCustomBar: true)
        let nav = UINavigationController(navigationBarClass: CustomSubviewNavigationBar.self, toolbarClass: nil)
        nav.viewControllers = [vc]
        if let customBar = nav.navigationBar as? CustomSubviewNavigationBar {
            customBar.onSelectTitle = { [weak vc] title in
                vc?.updateActiveLabel(title)
            }
        }
        return nav
    }
}

private final class CustomSubviewNavigationBar: UINavigationBar {
    var onSelectTitle: ((String) -> Void)?
    private var customButtons: [UIButton] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupButtons()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func setupButtons() {
        for spec in TabSpec.standardFour {
            let btn = UIButton(type: .system)
            btn.setTitle(spec.title, for: .normal)
            btn.tag = spec.index
            btn.accessibilityLabel = spec.title
            btn.accessibilityIdentifier = "navbar_\(spec.identifier)"
            btn.addTarget(self, action: #selector(didTap(_:)), for: .touchUpInside)
            addSubview(btn)
            customButtons.append(btn)
        }
    }

    @objc private func didTap(_ sender: UIButton) {
        onSelectTitle?(sender.currentTitle ?? "")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        // 隐藏原生 UINavigationBarContentView，改由直接 addSubview 的自定义按钮承载
        for subview in subviews {
            let cls = String(describing: type(of: subview))
            if cls.contains("UINavigationBarContentView") {
                subview.isHidden = true
                subview.isAccessibilityElement = false
            }
        }
        let count = CGFloat(max(customButtons.count, 1))
        let w = bounds.width / count
        let h = bounds.height
        for (idx, btn) in customButtons.enumerated() {
            btn.frame = CGRect(x: CGFloat(idx) * w, y: 0, width: w, height: h)
            bringSubviewToFront(btn)
        }
    }
}

final class NavBarDemoContentViewController: UIViewController {
    private let modeTitle: String
    private let useCustomBar: Bool
    private let statusLabel = UILabel()

    init(modeTitle: String, useCustomBar: Bool) {
        self.modeTitle = modeTitle
        self.useCustomBar = useCustomBar
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        if !useCustomBar {
            navigationItem.leftBarButtonItems = [
                UIBarButtonItem(title: "首页", style: .plain, target: self, action: #selector(onItemTap(_:))),
                UIBarButtonItem(title: "消息", style: .plain, target: self, action: #selector(onItemTap(_:))),
            ]
            navigationItem.rightBarButtonItems = [
                UIBarButtonItem(title: "我的", style: .plain, target: self, action: #selector(onItemTap(_:))),
                UIBarButtonItem(title: "发现", style: .plain, target: self, action: #selector(onItemTap(_:))),
            ]
        }

        let backBtn = UIButton(type: .system)
        backBtn.setTitle("返回模式列表", for: .normal)
        backBtn.accessibilityIdentifier = "return_home_button"
        backBtn.addTarget(self, action: #selector(onReturnHome), for: .touchUpInside)
        backBtn.translatesAutoresizingMaskIntoConstraints = false

        statusLabel.text = "\(modeTitle)\n当前选中：首页"
        statusLabel.numberOfLines = 0
        statusLabel.textAlignment = .center
        statusLabel.font = .preferredFont(forTextStyle: .title3)
        statusLabel.accessibilityIdentifier = "active_page_label"
        statusLabel.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(statusLabel)
        view.addSubview(backBtn)

        NSLayoutConstraint.activate([
            statusLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            backBtn.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 24),
            backBtn.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
    }

    func updateActiveLabel(_ title: String) {
        statusLabel.text = "\(modeTitle)\n当前选中：\(title)"
    }

    @objc private func onItemTap(_ sender: UIBarButtonItem) {
        updateActiveLabel(sender.title ?? "")
    }

    @objc private func onReturnHome() {
        SceneDelegate.shared?.switchTo(mode: nil)
    }
}
