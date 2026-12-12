"""Update the Karukan Formula from a verified release in the given directory."""
import hashlib
from pathlib import Path
import re
import sys

formula = Path("Formula/karukan-server-macos.rb")
tag, directory = sys.argv[1:]
assets = Path(directory)
name = "karukan-server-macos-arm64.tar.gz"
if not re.fullmatch(r"karukan-[0-9a-f]{40}", tag):
    raise ValueError(f"Unexpected release tag: {tag}")
info = dict(line.split("=", 1) for line in (assets / "build-info.txt").read_text().splitlines())
sha = tag.removeprefix("karukan-")
version = info["karukan_version"]
if (info["upstream_sha"] != sha or info["architecture"] != "arm64"
        or info["binary_version"] != f"{version}+g{sha[:7]}"
        or not re.fullmatch(r"[0-9]+(?:\.[0-9]+){2}", version)):
    raise ValueError(f"Unexpected build metadata for {tag}")
digest = hashlib.sha256((assets / name).read_bytes()).hexdigest()
if (assets / "SHA256SUMS").read_text().split() != [digest, name]:
    raise ValueError(f"Checksum mismatch for {name}")

recipe = formula.read_text()
pattern = re.compile(
    r'^  url "https://github\.com/dojou-dev/karukan-server-macos/releases/download/'
    r'(karukan-[0-9a-f]{40})/karukan-server-macos-arm64\.tar\.gz"\n'
    r'  version "([0-9.]+)"\n(?:  revision ([0-9]+)\n)?'
    r'  sha256 "([0-9a-f]{64})"$', re.M)
match, = pattern.finditer(recipe)
old_tag, old_version, old_revision, old_digest = match.groups()
if old_tag == tag:
    if (old_version, old_digest) != (version, digest):
        raise ValueError(f"Published release {tag} changed")
else:
    revision = f"  revision {int(old_revision or 0) + 1}\n" if old_version == version else ""
    url = f"https://github.com/dojou-dev/karukan-server-macos/releases/download/{tag}/{name}"
    formula.write_text(pattern.sub(f'  url "{url}"\n  version "{version}"\n{revision}  sha256 "{digest}"', recipe))
