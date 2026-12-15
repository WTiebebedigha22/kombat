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
    "assets/models/generic/african_queen.glb": ("8779f761a609c2247481fd25b0f43bcaa387c0bdb7bbc57ab7d4e45f90dc705a", 2504648),
    "assets/models/generic/african_woman.glb": ("7167f889726a6f5ead48ccfcdc7484ac02696cd5a18e7922b853bc82a0f34ad3", 2965360),
    "assets/models/generic/african_man.glb": ("0b664478d43b9f844ab38b53a23fac0e15bc8335c0b4ffa5a5e56d9ea23f89db", 1477484),
    "assets/models/generic/ancient_egyptian_queen.glb": ("ff08ddb3eed0e8b8476edbbef992fb845712d9113ddf930ff7f6964d6d88dd5a", 1995700),
    "assets/models/arena/egyptian_temple.glb": ("https://cdn.mint.gg/owned-artifacts/33ce11de1e8b0c688f3b499e0560feecdf6f182b3bb0733d0dea21cec314540f", 3056384),
    "assets/models/arena/african_round_hut.glb": ("https://cdn.mint.gg/owned-artifacts/c9a7766cabf2ffb778daa8ec7f02cb0dc6ad447b9e12132487f59e86dbda7ba9", 2367452),
    "assets/models/arena/low_poly_baobab.glb": ("https://cdn.mint.gg/owned-artifacts/cd70d64f0bd3e2c1cf6b3d30f9cf6b66aa4e2c2575b31e84a1d2fc5dd54e4244", 1207172),
    "assets/models/arena/low_poly_acacia.glb": ("https://mint.gg/examples/library-imports/low-poly-savanna-acacia-tree.glb", 12180),
}

def main():
    for relative, (artifact_id, expected_size) in ASSETS.items():
        destination = ROOT / relative
        destination.parent.mkdir(parents=True, exist_ok=True)
        url = artifact_id if artifact_id.startswith("http") else f"https://cdn.mint.gg/owned-artifacts/{artifact_id}"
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
