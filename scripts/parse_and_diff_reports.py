#!/usr/bin/env python3
"""
Parse XCUITest stdout logs into structured JSON/Markdown accessibility reports,
and diff reports across two iOS versions (e.g. iOS 27.2 vs iOS 27.3).
"""

import json
import os
import re
import sys
from pathlib import Path


def parse_log(log_path: str, out_dir: str, compat_flag: str = "unknown") -> None:
    out = Path(out_dir)
    trees_dir = out / "trees"
    trees_dir.mkdir(parents=True, exist_ok=True)

    text = Path(log_path).read_text(encoding="utf-8", errors="replace")
    pattern = re.compile(r"A11Y_JSON_BEGIN\s+(\{.*?\})\s+A11Y_JSON_END")
    matches = pattern.findall(text)

    if not matches:
        print(f"ERROR: No A11Y_JSON_BEGIN markers found in {log_path}", file=sys.stderr)
        sys.exit(1)

    records = []
    seen_modes = set()
    for raw in matches:
        try:
            obj = json.loads(raw)
        except json.JSONDecodeError as e:
            print(f"WARNING: Failed to decode one JSON record: {e}", file=sys.stderr)
            continue
        mode = obj.get("mode", "unknown")
        if mode in seen_modes:
            continue
        seen_modes.add(mode)
        records.append(obj)

        # Save raw accessibility trees separately for deep inspection
        for stage_key, suffix in [
            ("coldLaunch", "cold"),
            ("afterSwitchToProfile", "after_profile"),
            ("afterSwitchBackHome", "after_home"),
        ]:
            tree = obj.get(stage_key, {}).get("debugDescription", "")
            (trees_dir / f"{mode}_{suffix}.txt").write_text(tree, encoding="utf-8")

    ios_ver = records[0].get("iosVersion", "unknown") if records else "unknown"
    device = records[0].get("deviceModel", "unknown") if records else "unknown"

    bundle = {
        "iosVersion": ios_ver,
        "deviceModel": device,
        "uiDesignRequiresCompatibility": compat_flag,
        "modeCount": len(records),
        "modes": records,
    }
    (out / "summary.json").write_text(
        json.dumps(bundle, ensure_ascii=False, indent=2), encoding="utf-8"
    )

    # Generate concise, screen-reader-friendly Markdown summary
    md = [
        f"# iOS {ios_ver} 底部标签栏无障碍树测试报告",
        "",
        f"- **iOS 模拟器版本**：{ios_ver}",
        f"- **设备类型**：{device}",
        f"- **UIDesignRequiresCompatibility**：`{compat_flag}`",
        f"- **已测模式数**：{len(records)}",
        "",
        "## 各模式总览",
        "",
        "| 模式 ID | 冷启动 TabBar 容器数 | 冷启动可读标签 | 冷启动可命中标签 | 切到“我的”方式 | 切回首页可读标签 |",
        "| --- | :---: | --- | --- | --- | --- |",
    ]

    for r in records:
        mode = r["mode"]
        cold = r.get("coldLaunch", {})
        back = r.get("afterSwitchBackHome", {})
        expected = r.get("expectedTabs", [])

        cold_found = [t["title"] for t in cold.get("tabChecks", []) if t.get("existsAnywhere")]
        cold_hit = [t["title"] for t in cold.get("tabChecks", []) if t.get("hittableAnywhere")]
        back_found = [t["title"] for t in back.get("tabChecks", []) if t.get("existsAnywhere")]

        cold_missing = [x for x in expected if x not in cold_found]
        cold_str = f"{len(cold_found)}/{len(expected)}" + (
            f"（缺：{'、'.join(cold_missing)}）" if cold_missing else "（全可读）"
        )
        hit_str = f"{len(cold_hit)}/{len(expected)}"
        back_missing = [x for x in expected if x not in back_found]
        back_str = f"{len(back_found)}/{len(expected)}" + (
            f"（缺：{'、'.join(back_missing)}）" if back_missing else "（全可读）"
        )

        md.append(
            f"| `{mode}` | {cold.get('tabBarCount', 0)} | {cold_str} | {hit_str} | `{r.get('switchToProfileMethod', '')}` | {back_str} |"
        )

    md.append("")
    md.append("## 逐模式详细明细（冷启动阶段）")
    md.append("")
    for r in records:
        mode = r["mode"]
        cold = r.get("coldLaunch", {})
        md.append(f"### `{mode}`")
        md.append(f"- 识别到的 `XCUIElementTypeTabBar` 数量：{cold.get('tabBarCount', 0)}")
        md.append(f"- 页面内全部 `buttons` 数量：{cold.get('allButtonsCount', 0)}")
        for t in cold.get("tabChecks", []):
            md.append(
                f"  - 标签 `{t['title']}`：tabBar内={t['existsInTabBarButtons']} / buttons内={t['existsInButtons']} / 全局={t['existsAnywhere']} / 可命中={t['hittableAnywhere']} / 选中={t['isSelected']} / frame={t['frame']}"
            )
        issues = cold.get("auditIssues", [])
        if issues:
            md.append(f"- 系统无障碍审计提示（{len(issues)} 条）：" + "；".join(issues[:5]))
        md.append("")

    (out / "summary.md").write_text("\n".join(md), encoding="utf-8")
    print(f"Parsed {len(records)} modes for iOS {ios_ver} -> {out}")


def diff_reports(old_json: str, new_json: str, out_md: str) -> None:
    old_data = json.loads(Path(old_json).read_text(encoding="utf-8"))
    new_data = json.loads(Path(new_json).read_text(encoding="utf-8"))

    old_ver = old_data.get("iosVersion", "old")
    new_ver = new_data.get("iosVersion", "new")
    old_map = {m["mode"]: m for m in old_data.get("modes", [])}
    new_map = {m["mode"]: m for m in new_data.get("modes", [])}

    lines = [
        f"# iOS {old_ver} vs iOS {new_ver} 底部标签栏无障碍树回归对比",
        "",
        f"- 基准旧版：iOS {old_ver}（compat=`{old_data.get('uiDesignRequiresCompatibility')}`）",
        f"- 对比新版：iOS {new_ver}（compat=`{new_data.get('uiDesignRequiresCompatibility')}`）",
        "",
    ]

    regressions = []
    for mode, old_m in old_map.items():
        new_m = new_map.get(mode)
        if not new_m:
            regressions.append(f"- `{mode}`：新版报告中缺失该模式结果。")
            continue

        for stage_key, stage_name in [
            ("coldLaunch", "冷启动"),
            ("afterSwitchBackHome", "切页返回首页后"),
        ]:
            old_checks = {c["title"]: c for c in old_m.get(stage_key, {}).get("tabChecks", [])}
            new_checks = {c["title"]: c for c in new_m.get(stage_key, {}).get("tabChecks", [])}
            for title, oc in old_checks.items():
                nc = new_checks.get(title, {})
                diffs = []
                for field in [
                    "existsInTabBarButtons",
                    "existsInButtons",
                    "existsAnywhere",
                    "hittableAnywhere",
                ]:
                    if oc.get(field) != nc.get(field):
                        diffs.append(f"{field}: {oc.get(field)} -> {nc.get(field)}")
                if diffs:
                    regressions.append(
                        f"- **`{mode}` [{stage_name}] 标签 `{title}` 发生变化**：" + "，".join(diffs)
                    )

    if regressions:
        lines.append(f"## 检测到 {len(regressions)} 处差异 / 潜在回归")
        lines.append("")
        lines.extend(regressions)
    else:
        lines.append("## 对比结论：无障碍树结构未检测到差异")
        lines.append("")
        lines.append(
            "说明在当前两个模拟器版本中，XCUITest 读取到的 UIKit/SwiftUI 无障碍节点树与可命中状态完全一致。"
            "若真机旁白仍无法聚焦，则问题大概率位于真机旁白守护进程（VoiceOverTouch）的焦点遍历层，而非 UIKit 节点丢失。"
        )

    Path(out_md).write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"Wrote diff report to {out_md} ({len(regressions)} differences)")


def main() -> None:
    if len(sys.argv) < 2:
        print("Usage: parse_and_diff_reports.py parse <log> <out_dir> [compat] | diff <old.json> <new.json> <out.md>")
        sys.exit(2)
    cmd = sys.argv[1]
    if cmd == "parse":
        compat = sys.argv[4] if len(sys.argv) > 4 else "unknown"
        parse_log(sys.argv[2], sys.argv[3], compat)
    elif cmd == "diff":
        diff_reports(sys.argv[2], sys.argv[3], sys.argv[4])
    else:
        print(f"Unknown command: {cmd}", file=sys.stderr)
        sys.exit(2)


if __name__ == "__main__":
    main()
