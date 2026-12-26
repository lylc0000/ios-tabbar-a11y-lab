import UIKit

final class HomeMenuViewController: UITableViewController {
    private let uikitModes = TestMode.uikitModes
    private let swiftuiModes = TestMode.swiftuiModes

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "底栏无障碍对照实验室"
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "ModeCell")
        tableView.tableHeaderView = buildHeaderView()
    }

    private func buildHeaderView() -> UIView {
        let compat = (Bundle.main.object(forInfoDictionaryKey: "UIDesignRequiresCompatibility") as? Bool) ?? false
        let sysVer = UIDevice.current.systemVersion
        let model = UIDevice.current.model

        let container = UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 96))
        let label = UILabel()
        label.numberOfLines = 0
        label.font = .preferredFont(forTextStyle: .footnote)
        label.textColor = .secondaryLabel
        label.text = """
        系统版本：iOS \(sysVer)（\(model)）
        UIDesignRequiresCompatibility：\(compat ? "YES（旧外观兼容模式）" : "NO（默认液态玻璃路径）")
        点选下方任意模式即切换为根控制器，便于真机旁白对照测试。
        """
        label.translatesAutoresizingMaskIntoConstraints = false
        label.accessibilityIdentifier = "env_info_label"
        container.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
            label.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -8),
        ])
        return container
    }

    override func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return section == 0 ? "UIKit 栏控件变体（10 种：TabBar / Toolbar / NavBar）" : "SwiftUI TabView 变体（4 种）"
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return section == 0 ? uikitModes.count : swiftuiModes.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let mode = modeFor(indexPath)
        let cell = tableView.dequeueReusableCell(withIdentifier: "ModeCell", for: indexPath)
        var config = cell.defaultContentConfiguration()
        config.text = mode.title
        config.secondaryText = mode.subtitle
        config.secondaryTextProperties.numberOfLines = 2
        config.secondaryTextProperties.color = .secondaryLabel
        cell.contentConfiguration = config
        cell.accessoryType = .disclosureIndicator
        cell.accessibilityIdentifier = "menu_\(mode.rawValue)"
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let mode = modeFor(indexPath)
        SceneDelegate.shared?.switchTo(mode: mode)
    }

    private func modeFor(_ indexPath: IndexPath) -> TestMode {
        return indexPath.section == 0 ? uikitModes[indexPath.row] : swiftuiModes[indexPath.row]
    }
}
