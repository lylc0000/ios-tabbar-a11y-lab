#!/usr/bin/env python3
"""
Find an available iPhone simulator UDID for a target iOS version (e.g. 27.2 or 27.3).
With --create-if-runtime-exists, if the target iOS runtime is installed but has no
iPhone device created yet, automatically creates one via `xcrun simctl create`.
"""

import json
import subprocess
import sys


def find_device(ver: str):
    token = f"iOS-{ver.replace('.', '-')}"
    raw = subprocess.check_output(["xcrun", "simctl", "list", "devices", "available", "--json"])
    data = json.loads(raw)

    target_key = None
    for key in sorted(data.get("devices", {}).keys()):
        if token in key:
            target_key = key
            break

    if not target_key:
        return None

    devices = [d for d in data["devices"][target_key] if d.get("isAvailable")]
    preferred = [d for d in devices if "iPhone" in d.get("name", "") and "Duo" not in d.get("name", "")]
    fallback = [d for d in devices if "iPhone" in d.get("name", "")]
    chosen = preferred or fallback
    if not chosen:
        return None
    return chosen[0]["udid"], chosen[0]["name"]


def create_device_if_runtime_exists(ver: str):
    token = f"iOS-{ver.replace('.', '-')}"
    rt_raw = subprocess.check_output(["xcrun", "simctl", "list", "runtimes", "--json"])
    runtimes = json.loads(rt_raw).get("runtimes", [])

    runtime_id = None
    for rt in runtimes:
        if rt.get("isAvailable") and (token in rt.get("identifier", "") or rt.get("version", "").startswith(ver)):
            runtime_id = rt["identifier"]
            break
    if not runtime_id:
        return None

    dt_raw = subprocess.check_output(["xcrun", "simctl", "list", "devicetypes", "--json"])
    devicetypes = json.loads(dt_raw).get("devicetypes", [])
    iphones = [dt for dt in devicetypes if "iPhone" in dt.get("name", "") and "Duo" not in dt.get("name", "")]
    if not iphones:
        iphones = [dt for dt in devicetypes if "iPhone" in dt.get("name", "")]
    if not iphones:
        return None

    chosen_dt = iphones[-1]
    sim_name = f"{chosen_dt['name']} (Auto iOS {ver})"
    udid = subprocess.check_output(
        ["xcrun", "simctl", "create", sim_name, chosen_dt["identifier"], runtime_id],
        text=True,
    ).strip()
    return udid, sim_name


def main() -> None:
    if len(sys.argv) < 2:
        print("Usage: find_simulator.py <ios_version> [--create-if-runtime-exists]", file=sys.stderr)
        sys.exit(2)

    ver = sys.argv[1]
    allow_create = "--create-if-runtime-exists" in sys.argv[2:]

    found = find_device(ver)
    if not found and allow_create:
        found = create_device_if_runtime_exists(ver)

    if not found:
        sys.exit(1)

    print(f"{found[0]}|{found[1]}")


if __name__ == "__main__":
    main()
