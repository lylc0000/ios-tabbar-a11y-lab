import UIKit

// MARK: - 通用测试内容页

final class DemoPageViewController: UIViewController {
    private let modeTitle: String
    private let tabName: String
    private let tabIndex: Int
    private let accentColor: UIColor

    init(modeTitle: String, tabName: String, tabIndex: Int, accentColor: UIColor) {
        self.modeTitle = modeTitle
        self.tabName = tabName
        self.tabIndex = tabIndex
        self.accentColor = accentColor
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let headerBar = makeControlHeaderBar()
        let titleLabel = UILabel()
        titleLabel.text = "\(modeTitle)\n当前页面：\(tabName)（第 \(tabIndex + 1) 页）"
        titleLabel.font = .preferredFont(forTextStyle: .title3)
        titleLabel.numberOfLines = 0
        titleLabel.textAlignment = .center
        titleLabel.accessibilityIdentifier = "active_page_label"

        let hintLabel = UILabel()
        hintLabel.text = "请用旁白触摸底部标签栏或左右轻扫，观察能否正常朗读“首页、消息、发现、我的”。"
        hintLabel.font = .preferredFont(forTextStyle: .body)
        hintLabel.textColor = .secondaryLabel
        hintLabel.numberOfLines = 0
        hintLabel.textAlignment = .center

        let badgeView = UIView()
        badgeView.backgroundColor = accentColor.withAlphaComponent(0.16)
        badgeView.layer.cornerRadius = 12
        badgeView.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [titleLabel, hintLabel])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(headerBar)
        view.addSubview(badgeView)
        badgeView.addSubview(stack)

        NSLayoutConstraint.activate([
            headerBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            headerBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            headerBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            badgeView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            badgeView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            badgeView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            stack.topAnchor.constraint(equalTo: badgeView.topAnchor, constant: 24),
            stack.bottomAnchor.constraint(equalTo: badgeView.bottomAnchor, constant: -24),
            stack.leadingAnchor.constraint(equalTo: badgeView.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: badgeView.trailingAnchor, constant: -16),
        ])
    }

    private func makeControlHeaderBar() -> UIStackView {
        let backBtn = UIButton(type: .system)
        backBtn.setTitle("返回模式列表", for: .normal)
        backBtn.accessibilityIdentifier = "return_home_button"
        backBtn.addTarget(self, action: #selector(onReturnHome), for: .touchUpInside)

        let refreshBtn = UIButton(type: .system)
        refreshBtn.setTitle("刷新无障碍树", for: .normal)
        refreshBtn.accessibilityIdentifier = "force_a11y_refresh_button"
        refreshBtn.addTarget(self, action: #selector(onForceRefresh), for: .touchUpInside)

        let bar = UIStackView(arrangedSubviews: [backBtn, UIView(), refreshBtn])
        bar.axis = .horizontal
        bar.translatesAutoresizingMaskIntoConstraints = false
        return bar
    }

    @objc private func onReturnHome() {
        SceneDelegate.shared?.switchTo(mode: nil)
    }

    @objc private func onForceRefresh() {
        UIAccessibility.post(notification: .layoutChanged, argument: nil)
    }
}

// MARK: - 仿抖音全屏分页滚动流页面

final class FullScreenFeedViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    private let modeTitle: String
    private var collectionView: UICollectionView!

    init(modeTitle: String) {
        self.modeTitle = modeTitle
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.isPagingEnabled = true
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.backgroundColor = .black
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(FeedItemCell.self, forCellWithReuseIdentifier: "FeedCell")
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)

        let backBtn = UIButton(type: .system)
        backBtn.setTitle("返回模式列表", for: .normal)
        backBtn.tintColor = .white
        backBtn.backgroundColor = UIColor.black.withAlphaComponent(0.55)
        backBtn.layer.cornerRadius = 8
        backBtn.contentEdgeInsets = UIEdgeInsets(top: 6, left: 10, bottom: 6, right: 10)
        backBtn.accessibilityIdentifier = "return_home_button"
        backBtn.addTarget(self, action: #selector(onReturnHome), for: .touchUpInside)
        backBtn.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backBtn)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            backBtn.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            backBtn.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
        ])
    }

    @objc private func onReturnHome() {
        SceneDelegate.shared?.switchTo(mode: nil)
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 5
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "FeedCell", for: indexPath) as! FeedItemCell
        cell.configure(
            modeTitle: modeTitle,
            index: indexPath.item
        )
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        return collectionView.bounds.size
    }
}

private final class FeedItemCell: UICollectionViewCell {
    private let titleLabel = UILabel()
    private let likeBtn = UIButton(type: .system)

    override init(frame: CGRect) {
        super.init(frame: frame)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 0
        titleLabel.textAlignment = .center
        titleLabel.font = .preferredFont(forTextStyle: .title2)
        titleLabel.accessibilityIdentifier = "active_page_label"
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        likeBtn.setTitle("点赞测试按钮", for: .normal)
        likeBtn.tintColor = .white
        likeBtn.backgroundColor = UIColor.systemPink.withAlphaComponent(0.75)
        likeBtn.layer.cornerRadius = 10
        likeBtn.contentEdgeInsets = UIEdgeInsets(top: 10, left: 16, bottom: 10, right: 16)
        likeBtn.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(titleLabel)
        contentView.addSubview(likeBtn)

        NSLayoutConstraint.activate([
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor, constant: -24),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),

            likeBtn.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            likeBtn.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(modeTitle: String, index: Int) {
        let colors: [UIColor] = [.systemIndigo, .systemTeal, .systemPurple, .systemBrown, .darkGray]
        contentView.backgroundColor = colors[index % colors.count]
        titleLabel.text = "\(modeTitle)\n全屏视频流 第 \(index + 1) 条\n（当前页面：首页）"
    }
}

// MARK: - 1. UIKit-1: 标准原生 UITabBarController（对照组）

final class UIKitNativeTabBarController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()
        let colors: [UIColor] = [.systemBlue, .systemGreen, .systemOrange, .systemPurple]
        viewControllers = TabSpec.standardFour.map { spec in
            let vc = DemoPageViewController(
                modeTitle: TestMode.uikitNative.title,
                tabName: spec.title,
                tabIndex: spec.index,
                accentColor: colors[spec.index]
            )
            let item = UITabBarItem(
                title: spec.title,
                image: UIImage(systemName: spec.systemImage),
                tag: spec.index
            )
            item.accessibilityIdentifier = spec.identifier
            vc.tabBarItem = item
            return vc
        }
    }
}

// MARK: - 2. UIKit-2: 魔改原生 UITabBar（隐藏系统 UITabBarButton + 内部塞自定义子按钮）

private final class CustomSubviewTabBar: UITabBar {
    var onSelectIndex: ((Int) -> Void)?
    private var customButtons: [UIButton] = []
    private var activeIndex: Int = 0

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupCustomButtons()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func setupCustomButtons() {
        for spec in TabSpec.standardFour {
            let btn = UIButton(type: .system)
            btn.setTitle(spec.title, for: .normal)
            btn.setImage(UIImage(systemName: spec.systemImage), for: .normal)
            btn.tag = spec.index
            btn.accessibilityLabel = spec.title
            btn.accessibilityIdentifier = spec.identifier
            btn.addTarget(self, action: #selector(didTap(_:)), for: .touchUpInside)
            addSubview(btn)
            customButtons.append(btn)
        }
        updateSelection(index: 0)
    }

    func updateSelection(index: Int) {
        activeIndex = index
        for btn in customButtons {
            let isSel = (btn.tag == index)
            btn.isSelected = isSel
            btn.tintColor = isSel ? .systemBlue : .secondaryLabel
            btn.accessibilityTraits = isSel ? [.button, .selected] : [.button]
        }
    }

    @objc private func didTap(_ sender: UIButton) {
        updateSelection(index: sender.tag)
        onSelectIndex?(sender.tag)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        // 典型国内老 App 魔改做法：隐藏系统 UITabBarButton，改由内部自定义 UIButton 承载
        for subview in subviews {
            let clsName = String(describing: type(of: subview))
            if clsName.contains("UITabBarButton") {
                subview.isHidden = true
                subview.isAccessibilityElement = false
            }
        }
        let count = CGFloat(max(customButtons.count, 1))
        let w = bounds.width / count
        let h: CGFloat = 49
        for (idx, btn) in customButtons.enumerated() {
            btn.frame = CGRect(x: CGFloat(idx) * w, y: 0, width: w, height: h)
            bringSubviewToFront(btn)
        }
    }
}

final class UIKitCustomSubviewTabBarController: UITabBarController {
    private let customBar = CustomSubviewTabBar()

    override func viewDidLoad() {
        super.viewDidLoad()
        customBar.onSelectIndex = { [weak self] idx in
            self?.selectedIndex = idx
        }
        setValue(customBar, forKey: "tabBar")

        let colors: [UIColor] = [.systemBlue, .systemGreen, .systemOrange, .systemPurple]
        viewControllers = TabSpec.standardFour.map { spec in
            let vc = DemoPageViewController(
                modeTitle: TestMode.uikitCustomSubview.title,
                tabName: spec.title,
                tabIndex: spec.index,
                accentColor: colors[spec.index]
            )
            vc.tabBarItem = UITabBarItem(title: "", image: nil, tag: spec.index)
            return vc
        }
    }
}

// MARK: - 3. UIKit-3: 原生 UITabBar + 中间凸起“发布”按钮（重写 hitTest）

private final class CenterButtonTabBar: UITabBar {
    var onPublishTap: (() -> Void)?

    private lazy var publishButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("发布", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.backgroundColor = .systemPink
        btn.layer.cornerRadius = 26
        btn.accessibilityLabel = "发布"
        btn.accessibilityIdentifier = "tab_publish"
        btn.addTarget(self, action: #selector(didTapPublish), for: .touchUpInside)
        return btn
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(publishButton)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    @objc private func didTapPublish() {
        onPublishTap?()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let slotWidth = bounds.width / 5.0
        var btnIndex = 0
        for subview in subviews {
            let clsName = String(describing: type(of: subview))
            if clsName.contains("UITabBarButton") {
                let slot = btnIndex >= 2 ? btnIndex + 1 : btnIndex
                subview.frame = CGRect(
                    x: CGFloat(slot) * slotWidth,
                    y: subview.frame.origin.y,
                    width: slotWidth,
                    height: subview.frame.size.height
                )
                btnIndex += 1
            }
        }
        publishButton.frame = CGRect(
            x: (bounds.width - 52) / 2.0,
            y: -14,
            width: 52,
            height: 52
        )
        bringSubviewToFront(publishButton)
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if !isUserInteractionEnabled || isHidden || alpha < 0.01 { return nil }
        let p = publishButton.convert(point, from: self)
        if publishButton.bounds.contains(p) {
            return publishButton
        }
        return super.hitTest(point, with: event)
    }
}

final class UIKitCenterButtonTabBarController: UITabBarController {
    private let centerBar = CenterButtonTabBar()

    override func viewDidLoad() {
        super.viewDidLoad()
        centerBar.onPublishTap = { [weak self] in
            let alert = UIAlertController(title: "发布按钮已触发", message: "中间凸起按钮响应正常", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "好", style: .default))
            self?.present(alert, animated: true)
        }
        setValue(centerBar, forKey: "tabBar")

        let colors: [UIColor] = [.systemBlue, .systemGreen, .systemOrange, .systemPurple]
        viewControllers = TabSpec.standardFour.map { spec in
            let vc = DemoPageViewController(
                modeTitle: TestMode.uikitCustomCenterBtn.title,
                tabName: spec.title,
                tabIndex: spec.index,
                accentColor: colors[spec.index]
            )
            let item = UITabBarItem(
                title: spec.title,
                image: UIImage(systemName: spec.systemImage),
                tag: spec.index
            )
            item.accessibilityIdentifier = spec.identifier
            vc.tabBarItem = item
            return vc
        }
    }
}

// MARK: - 4 & 5. UIKit-4/5: 隐藏系统 TabBar + 底部自绘浮层 UIView（静态页 / 仿抖音全屏滚流）

final class UIKitHiddenOverlayTabBarController: UITabBarController {
    private let useFullScreenScrollFeed: Bool
    private let overlayBar = UIView()
    private var tabButtons: [UIButton] = []

    init(useFullScreenScrollFeed: Bool) {
        self.useFullScreenScrollFeed = useFullScreenScrollFeed
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        tabBar.isHidden = true

        let mode: TestMode = useFullScreenScrollFeed ? .uikitHiddenOverlayScroll : .uikitHiddenOverlayStatic
        let colors: [UIColor] = [.systemBlue, .systemGreen, .systemOrange, .systemPurple]

        viewControllers = TabSpec.standardFour.map { spec in
            if useFullScreenScrollFeed && spec.index == 0 {
                return FullScreenFeedViewController(modeTitle: mode.title)
            }
            return DemoPageViewController(
                modeTitle: mode.title,
                tabName: spec.title,
                tabIndex: spec.index,
                accentColor: colors[spec.index]
            )
        }

        setupOverlayBar()
        selectTab(0)
    }

    private func setupOverlayBar() {
        overlayBar.backgroundColor = useFullScreenScrollFeed
            ? UIColor.black.withAlphaComponent(0.75)
            : UIColor.secondarySystemBackground
        overlayBar.accessibilityTraits = .tabBar
        overlayBar.accessibilityIdentifier = "custom_overlay_tabbar"
        overlayBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(overlayBar)

        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        overlayBar.addSubview(stack)

        let specs = TabSpec.standardFour
        for (i, spec) in specs.enumerated() {
            if useFullScreenScrollFeed && i == 2 {
                let pub = UIButton(type: .system)
                pub.setTitle("发布", for: .normal)
                pub.tintColor = .systemPink
                pub.accessibilityLabel = "发布"
                pub.accessibilityIdentifier = "tab_publish"
                pub.addTarget(self, action: #selector(onPublish), for: .touchUpInside)
                stack.addArrangedSubview(pub)
            }
            let btn = UIButton(type: .system)
            btn.setTitle(spec.title, for: .normal)
            btn.tag = spec.index
            btn.accessibilityLabel = spec.title
            btn.accessibilityIdentifier = spec.identifier
            btn.addTarget(self, action: #selector(onTabTap(_:)), for: .touchUpInside)
            stack.addArrangedSubview(btn)
            tabButtons.append(btn)
        }

        NSLayoutConstraint.activate([
            overlayBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            overlayBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            overlayBar.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stack.topAnchor.constraint(equalTo: overlayBar.topAnchor, constant: 6),
            stack.leadingAnchor.constraint(equalTo: overlayBar.leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: overlayBar.trailingAnchor, constant: -8),
            stack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -4),
            stack.heightAnchor.constraint(equalToConstant: 44),
        ])
    }

    @objc private func onTabTap(_ sender: UIButton) {
        selectTab(sender.tag)
    }

    @objc private func onPublish() {
        let alert = UIAlertController(title: "仿抖音发布页", message: "底部浮层发布按钮响应正常", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "好", style: .default))
        present(alert, animated: true)
    }

    private func selectTab(_ index: Int) {
        selectedIndex = index
        let darkBar = useFullScreenScrollFeed && index == 0
        overlayBar.backgroundColor = darkBar
            ? UIColor.black.withAlphaComponent(0.75)
            : UIColor.secondarySystemBackground
        for btn in tabButtons {
            let isSel = (btn.tag == index)
            btn.isSelected = isSel
            btn.tintColor = isSel ? (darkBar ? .white : .systemBlue) : .systemGray
            btn.accessibilityTraits = isSel ? [.button, .selected] : [.button]
        }
    }
}

// MARK: - 6. UIKit-6: 自定义底栏 + 延迟/手动维护 accessibilityElements

private final class ManualA11yBarView: UIView {
    var onSelect: ((Int) -> Void)?
    private var buttons: [UIButton] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .secondarySystemBackground
        accessibilityTraits = .tabBar
        shouldGroupAccessibilityChildren = true
        accessibilityIdentifier = "manual_a11y_tabbar"

        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)

        for spec in TabSpec.standardFour {
            let btn = UIButton(type: .system)
            btn.setTitle(spec.title, for: .normal)
            btn.tag = spec.index
            btn.accessibilityLabel = spec.title
            btn.accessibilityIdentifier = spec.identifier
            btn.addTarget(self, action: #selector(didTap(_:)), for: .touchUpInside)
            stack.addArrangedSubview(btn)
            buttons.append(btn)
        }

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 6),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            stack.heightAnchor.constraint(equalToConstant: 44),
        ])

        // 模拟业务代码在首帧异步挂载 accessibilityElements（常见于动态配置 Tab 的大型 App）
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.accessibilityElements = self.buttons
            self.updateSelection(0)
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    @objc private func didTap(_ sender: UIButton) {
        updateSelection(sender.tag)
        onSelect?(sender.tag)
    }

    func updateSelection(_ index: Int) {
        for btn in buttons {
            let isSel = (btn.tag == index)
            btn.isSelected = isSel
            btn.tintColor = isSel ? .systemBlue : .secondaryLabel
            btn.accessibilityTraits = isSel ? [.button, .selected] : [.button]
        }
        accessibilityElements = buttons
    }
}

final class UIKitManualA11yTabBarController: UITabBarController {
    private let manualBar = ManualA11yBarView()

    override func viewDidLoad() {
        super.viewDidLoad()
        tabBar.isHidden = true

        let colors: [UIColor] = [.systemBlue, .systemGreen, .systemOrange, .systemPurple]
        viewControllers = TabSpec.standardFour.map { spec in
            DemoPageViewController(
                modeTitle: TestMode.uikitManualA11yElements.title,
                tabName: spec.title,
                tabIndex: spec.index,
                accentColor: colors[spec.index]
            )
        }

        manualBar.onSelect = { [weak self] idx in
            self?.selectedIndex = idx
        }
        manualBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(manualBar)

        NSLayoutConstraint.activate([
            manualBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            manualBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            manualBar.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            manualBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -52),
        ])
    }
}
