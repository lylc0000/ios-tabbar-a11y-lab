import SwiftUI
import UIKit

// MARK: - SwiftUI 通用页面内容

private struct SwiftUIDemoContentView: View {
    let modeTitle: String
    let tabName: String
    let tabIndex: Int
    let color: Color

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Button("返回模式列表") {
                    SceneDelegate.shared?.switchTo(mode: nil)
                }
                .accessibilityIdentifier("return_home_button")

                Spacer()

                Button("刷新无障碍树") {
                    UIAccessibility.post(notification: .layoutChanged, argument: nil)
                }
                .accessibilityIdentifier("force_a11y_refresh_button")
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)

            Spacer()

            VStack(spacing: 14) {
                Text("\(modeTitle)\n当前页面：\(tabName)（第 \(tabIndex + 1) 页）")
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier("active_page_label")

                Text("请用旁白触摸底部标签栏或左右轻扫，观察能否正常聚焦“首页、消息、发现、我的”。")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(24)
            .background(color.opacity(0.15), in: RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal, 20)

            Spacer()
        }
    }
}

// MARK: - 7. SwiftUI-1: 传统 TabView + .tabItem

struct SwiftUILegacyTabItemView: View {
    @State private var selectedTab = 0
    private let colors: [Color] = [.blue, .green, .orange, .purple]

    var body: some View {
        TabView(selection: $selectedTab) {
            ForEach(TabSpec.standardFour, id: \.index) { spec in
                SwiftUIDemoContentView(
                    modeTitle: TestMode.swiftuiLegacyTabItem.title,
                    tabName: spec.title,
                    tabIndex: spec.index,
                    color: colors[spec.index]
                )
                .tabItem {
                    Label(spec.title, systemImage: spec.systemImage)
                }
                .tag(spec.index)
            }
        }
    }
}

// MARK: - 8. SwiftUI-2: 现代 TabView + Tab(...) (iOS 18+/26+/27+)

struct SwiftUIModernTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("首页", systemImage: "house", value: 0) {
                SwiftUIDemoContentView(
                    modeTitle: TestMode.swiftuiModernTab.title,
                    tabName: "首页",
                    tabIndex: 0,
                    color: .blue
                )
            }
            Tab("消息", systemImage: "message", value: 1) {
                SwiftUIDemoContentView(
                    modeTitle: TestMode.swiftuiModernTab.title,
                    tabName: "消息",
                    tabIndex: 1,
                    color: .green
                )
            }
            Tab("发现", systemImage: "safari", value: 2) {
                SwiftUIDemoContentView(
                    modeTitle: TestMode.swiftuiModernTab.title,
                    tabName: "发现",
                    tabIndex: 2,
                    color: .orange
                )
            }
            Tab("我的", systemImage: "person", value: 3) {
                SwiftUIDemoContentView(
                    modeTitle: TestMode.swiftuiModernTab.title,
                    tabName: "我的",
                    tabIndex: 3,
                    color: .purple
                )
            }
        }
    }
}

// MARK: - 9. SwiftUI-3: 隐藏系统底栏 + safeAreaInset 自定义底栏

struct SwiftUIHiddenCustomBarView: View {
    @State private var selectedTab = 0
    private let colors: [Color] = [.blue, .green, .orange, .purple]

    var body: some View {
        TabView(selection: $selectedTab) {
            ForEach(TabSpec.standardFour, id: \.index) { spec in
                SwiftUIDemoContentView(
                    modeTitle: TestMode.swiftuiHiddenCustomBar.title,
                    tabName: spec.title,
                    tabIndex: spec.index,
                    color: colors[spec.index]
                )
                .toolbar(.hidden, for: .tabBar)
                .tag(spec.index)
            }
        }
        .safeAreaInset(edge: .bottom) {
            SwiftUICustomBarStrip(selectedTab: $selectedTab)
        }
    }
}

// MARK: - 10. SwiftUI-4: 分页滑动 TabView(.page) + ZStack 底部浮层自定义栏

struct SwiftUIPageOverlayBarView: View {
    @State private var selectedTab = 0
    private let colors: [Color] = [.blue, .green, .orange, .purple]

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                ForEach(TabSpec.standardFour, id: \.index) { spec in
                    SwiftUIDemoContentView(
                        modeTitle: TestMode.swiftuiPageOverlayBar.title,
                        tabName: spec.title,
                        tabIndex: spec.index,
                        color: colors[spec.index]
                    )
                    .tag(spec.index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            SwiftUICustomBarStrip(selectedTab: $selectedTab)
        }
    }
}

private struct SwiftUICustomBarStrip: View {
    @Binding var selectedTab: Int

    var body: some View {
        HStack {
            ForEach(TabSpec.standardFour, id: \.index) { spec in
                let isSelected = (selectedTab == spec.index)
                Button {
                    selectedTab = spec.index
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: spec.systemImage)
                        Text(spec.title)
                            .font(.caption)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
                }
                .accessibilityLabel(spec.title)
                .accessibilityIdentifier(spec.identifier)
                .accessibilityAddTraits(isSelected ? [.isSelected] : [])
            }
        }
        .padding(.horizontal, 8)
        .background(.ultraThinMaterial)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
        .accessibilityIdentifier("swiftui_custom_tabbar")
    }
}
