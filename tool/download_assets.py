#!/usr/bin/env python3
"""Download the verified CC0 GLB assets registered for KomBat.

Run from the repository root: python3 tool/download_assets.py
The script verifies GLB magic bytes and exact published byte sizes.
"""
from pathlib import Path
from urllib.request import Request, urlopen

ROOT = Path(__file__).resolve().parents[1]
ASSETS = {
    "assets/models/generic/maasai_warrior.glb": (
        "https://cdn.mint.gg/owned-artifacts/673a722ac6007dc339aa2ccbb783f4adf5c4f01eb1cd832ed7b461a75f9eba63",
        1791964,
    ),
    "assets/models/generic/zulu_warrior.glb": (
        "https://cdn.mint.gg/owned-artifacts/688f775d25f9f4d48b6271d672d11cf7ec0dffd185be4c55de150bdccef5053a",
        1711428,
    ),
    "assets/models/generic/african_king.glb": (
        "https://cdn.mint.gg/owned-artifacts/426a6c2a3f878853d7d98ad3918d5c3e20cdcdf1c07868129e75e4fb7dde06cf",
        2505560,
    ),
    "assets/models/generic/egyptian_pharaoh.glb": (
        "https://cdn.mint.gg/owned-artifacts/265181f6a0b5c4e7f5835962504a1444e2eba23245bf456ea99a2ae6471da89a",
        1844464,
    ),
    "assets/models/arena/egyptian_temple.glb": (
        "https://cdn.mint.gg/owned-artifacts/33ce11de1e8b0c688f3b499e0560feecdf6f182b3bb0733d0dea21cec314540f",
        3056384,
    ),
}

def main():
    for relative, (url, expected_size) in ASSETS.items():
        destination = ROOT / relative
        destination.parent.mkdir(parents=True, exist_ok=True)
        request = Request(url, headers={"User-Agent": "KomBat-asset-import/1.0"})
        with urlopen(request, timeout=60) as response:
            data = response.read()
        if data[:4] != b"glTF":
            raise ValueError(f"{relative}: response is not a binary GLB")
        if len(data) != expected_size:
            raise ValueError(f"{relative}: expected {expected_size} bytes, got {len(data)}")
        destination.write_bytes(data)
        print(f"Downloaded {relative} ({len(data):,} bytes)")

if __name__ == "__main__":
    main()
