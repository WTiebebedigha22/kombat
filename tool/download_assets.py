#!/usr/bin/env python3
"""Fetch and validate the CC0 GLB files registered for KomBat."""
from pathlib import Path
from urllib.request import Request, urlopen

ROOT = Path(__file__).resolve().parents[1]
ASSETS = {
    "assets/models/generic/maasai_warrior.glb": ("673a722ac6007dc339aa2ccbb783f4adf5c4f01eb1cd832ed7b461a75f9eba63", 1791964),
    "assets/models/generic/zulu_warrior.glb": ("688f775d25f9f4d48b6271d672d11cf7ec0dffd185be4c55de150bdccef5053a", 1711428),
    "assets/models/generic/african_king.glb": ("426a6c2a3f878853d7d98ad3918d5c3e20cdcdf1c07868129e75e4fb7dde06cf", 2505560),
    "assets/models/generic/horus_egyptian_god.glb": ("318b23cc1664349c9c375b472bcd38636f959049d7679659954114f83dabd3e1", 2291088),
    "assets/models/generic/anubis_warrior.glb": ("4801bd290bf33baa46def31d543e7d2ad5cee5bb4aa33cf9a7f51ef53306b4c2", 2112872),
    "assets/models/generic/egyptian_pharaoh.glb": ("265181f6a0b5c4e7f5835962504a1444e2eba23245bf456ea99a2ae6471da89a", 1844464),
    "assets/models/arena/egyptian_temple.glb": ("33ce11de1e8b0c688f3b499e0560feecdf6f182b3bb0733d0dea21cec314540f", 3056384),
}

def main():
    for relative, (artifact_id, expected_size) in ASSETS.items():
        destination = ROOT / relative
        destination.parent.mkdir(parents=True, exist_ok=True)
        url = f"https://cdn.mint.gg/owned-artifacts/{artifact_id}"
        request = Request(url, headers={"User-Agent": "KomBat-CC0-asset-import/1.0"})
        with urlopen(request, timeout=90) as response:
            data = response.read()
        if data[:4] != b"glTF":
            raise ValueError(f"{relative}: response is not a binary GLB")
        if len(data) != expected_size:
            raise ValueError(f"{relative}: expected {expected_size} bytes, got {len(data)}")
        destination.write_bytes(data)
        print(f"Validated {relative}: {len(data):,} bytes")

if __name__ == "__main__":
    main()
