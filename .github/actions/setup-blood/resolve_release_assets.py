#!/usr/bin/env python3
"""Resolve Blood release archive and checksum asset URLs from GitHub release JSON."""

import argparse
import json
import re
import sys
from pathlib import Path


def pick_asset_url(assets: list[dict], kind: str, arch_pattern: str) -> str:
    arch_re = re.compile(arch_pattern)
    if kind == "archive":
        for asset in assets:
            name = asset.get("name", "")
            if name.endswith((".tar.gz", ".tgz")) and "linux" in name and arch_re.search(name):
                return asset.get("browser_download_url", "")
        return ""

    if kind == "sums":
        for asset in assets:
            name = asset.get("name", "").lower()
            if "sha256" in name or name.endswith(".sums"):
                return asset.get("browser_download_url", "")
        return ""

    raise ValueError(f"Unknown asset kind: {kind}")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--release-json", required=True, type=Path)
    parser.add_argument("--arch-pattern", required=True)
    parser.add_argument("--kind", required=True, choices=["archive", "sums"])
    args = parser.parse_args()

    data = json.loads(args.release_json.read_text(encoding="utf-8"))
    assets = data.get("assets", [])
    url = pick_asset_url(assets, args.kind, args.arch_pattern)
    if not url:
        return 1

    print(url)
    return 0


if __name__ == "__main__":
    sys.exit(main())
