#!/usr/bin/env python3
"""Find the best available iPhone simulator UDID for a target iOS version (e.g. 27.2 or 27.3)."""

import json
import subprocess
import sys


def main() -> None:
    if len(sys.argv) < 2:
        print("Usage: find_simulator.py <ios_version>", file=sys.stderr)
        sys.exit(2)
    ver = sys.argv[1]
    token = f"iOS-{ver.replace('.', '-')}"

    raw = subprocess.check_output(["xcrun", "simctl", "list", "devices", "available", "--json"])
    data = json.loads(raw)

    target_key = None
    for key in sorted(data.get("devices", {}).keys()):
        if token in key:
            target_key = key
            break

    if not target_key:
        sys.exit(1)

    devices = [d for d in data["devices"][target_key] if d.get("isAvailable")]
    preferred = [d for d in devices if "iPhone" in d.get("name", "") and "Duo" not in d.get("name", "")]
    fallback = [d for d in devices if "iPhone" in d.get("name", "")]
    chosen = preferred or fallback
    if not chosen:
        sys.exit(1)

    print(f"{chosen[0]['udid']}|{chosen[0]['name']}")


if __name__ == "__main__":
    main()
