#!/usr/bin/env python3
import hashlib
import re
import sys
from pathlib import Path

cask_path = Path("Casks/mozc-server-macos.rb")
asset_name = "mozc-server-macos-arm64.tar.gz"
tag, directory = sys.argv[1:]
assets = Path(directory)
tag_match = re.fullmatch(r"mozc-([0-9a-f]{40})", tag)
if not tag_match:
    raise SystemExit(f"Unexpected release tag: {tag}")

metadata = dict(
    line.split("=", 1)
    for line in (assets / "build-info.txt").read_text().splitlines()
    if "=" in line
)
sha = tag_match[1]
version = metadata.get("mozc_version", "")
if metadata.get("upstream_sha") != sha or metadata.get("architecture") != "arm64":
    raise SystemExit("Build metadata does not match the release tag and architecture")
if not re.fullmatch(r"[0-9]+(?:\.[0-9]+)+", version):
    raise SystemExit(f"Unexpected Mozc version: {version}")

checksum = re.fullmatch(
    rf"([0-9a-f]{{64}}) [ *]{re.escape(asset_name)}\n?",
    (assets / "SHA256SUMS").read_text(),
)
if not checksum or hashlib.sha256((assets / asset_name).read_bytes()).hexdigest() != checksum[1]:
    raise SystemExit(f"SHA-256 verification failed for {asset_name}")

original = cask_path.read_text()
updated, versions = re.subn(
    r'^  version "[0-9.]+,[0-9a-f]{40}"$',
    f'  version "{version},{sha}"',
    original,
    flags=re.MULTILINE,
)
updated, checksums = re.subn(
    r'^  sha256 "[0-9a-f]{64}"$',
    f'  sha256 "{checksum[1]}"',
    updated,
    flags=re.MULTILINE,
)
if (versions, checksums) != (1, 1):
    raise SystemExit("Expected exactly one version and one checksum in the Cask")
if updated != original:
    cask_path.write_text(updated)
