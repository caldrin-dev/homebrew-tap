"""Verify published Buildpool releases and render the Homebrew formula."""

from __future__ import annotations

import json
import re
import sys
import tempfile
from pathlib import Path

# The workflow runs Python in isolated mode and checks code out from the base.
sys.path.insert(0, str(Path(__file__).resolve().parent))
import landfall

REPO = "caldrin-dev/buildpool"
SIGNERS = Path(__file__).resolve().parent.parent / "buildpool-release-signers"
NUMBER = r"(?:0|[1-9][0-9]*)"
VERSION = re.compile(rf"({NUMBER})\.({NUMBER})\.({NUMBER})")
FORMULA = "Formula/buildpool.rb"
PLATFORMS = ("macos-arm64", "linux-amd64", "linux-arm64")


# The signed release workflow and the published formula retain their original URLs.
# Only these exact pre-transfer tags can use the former identity.
# Git blob IDs of verified SLSA bundles in docs/release-attestations.
LEGACY_BUNDLES = {
    "v0.1.0": "b38f3a503545e7d563735f9c773acde32bfe6049",
    "v0.2.0": "0e3a92203890a96cc1356831d7129eed2d5b374c",
    "v0.2.1": "1e623c33087650eb8145bdcff3f2e3b2b7a8268a",
    "v0.3.0": "992ebf7ec28eb43245e43503cf29df3e86e47dba",
    "v0.3.1": "847facf99a3d262ec8060d62a5903f1be6de1cae",
    "v0.3.2": "0da9f94c5bed83c2046e8c999f6e17332810999e",
    "v0.4.0": "087b0189ea03cf13ded5d3883240960fbe1992b4",
    "v0.4.1": "bc2c0caef911565454a1e3ffdaf1b6aa02026fda",
    "v0.4.2": "3b2753c377e30e7c3b0e7d4b7d2a512fa1a80061",
    "v0.5.0": "f04a0bff1610e153f1260dca0cc306727d683d2c",
    "v0.6.0": "7a6a7fb4f69d19121db1d1818f76d5f05abe3501",
    "v0.7.0": "839eec2381852481056443acd0cdbbd9741db929",
    "v0.7.1": "b6912eb90a804b0915a92a1d75d3bdb5ba97cc2b",
    "v0.7.2": "ec3044b4f4d1e70b564ab8f1f19da56b742334bd",
    "v0.7.3": "4ac21ecee69938b6b60079a487239803b39f1ea1",
}


def release_repo(tag: str) -> str:
    return "pecheriere/buildpool" if tag in LEGACY_BUNDLES else REPO


class BuildpoolError(Exception):
    pass


class UntrustedTag(BuildpoolError):
    pass


def version_key(version: str) -> tuple[int, ...]:
    match = VERSION.fullmatch(version)
    if match is None:
        raise BuildpoolError(f"invalid stable version: {version}")
    return tuple(int(part) for part in match.groups())


def release_version(release: dict) -> str | None:
    tag = release.get("tag_name", "")
    if release.get("draft") is not False or release.get("prerelease") is not False or not tag.startswith("v"):
        return None
    try:
        version_key(tag[1:])
    except BuildpoolError:
        return None
    return tag[1:]


def gh_json(endpoint: str, *args: str):
    return json.loads(landfall.run(["gh", "api", "--hostname", "github.com", *args, endpoint], f"looking up {endpoint}"))


def stable_versions() -> list[str]:
    pages = gh_json(f"repos/{REPO}/releases?per_page=100", "--paginate", "--slurp")
    versions = (release_version(release) for page in pages for release in page)
    return sorted({version for version in versions if version is not None}, key=version_key, reverse=True)


def verify_tag(version: str) -> str:
    ref = f"refs/tags/v{version}"
    with tempfile.TemporaryDirectory() as tmp:
        landfall.git(Path(tmp), "init", "--bare", "-q")
        landfall.git(Path(tmp), "fetch", "-q", "--no-tags", "--depth=1",
                     f"https://github.com/{REPO}.git", f"+{ref}:{ref}")
        if landfall.git(Path(tmp), "cat-file", "-t", ref).strip() != b"tag":
            raise UntrustedTag(f"v{version} is a lightweight tag")
        raw = landfall.git(Path(tmp), "cat-file", "tag", ref)
        try:
            commit, _, _ = landfall.split_tag(raw, version)
            landfall.git(Path(tmp), "-c", "gpg.format=ssh",
                         "-c", f"gpg.ssh.allowedSignersFile={SIGNERS}", "verify-tag", ref)
        except landfall.LandfallError as exc:
            raise UntrustedTag(f"v{version} does not have a trusted release tag signature") from exc
        return commit


def filenames(version: str) -> dict[str, str]:
    return {platform: f"buildpool-{version}-{platform}.tar.gz" for platform in PLATFORMS}


def checksums(text: str, version: str) -> dict[str, str]:
    expected = filenames(version)
    found = {}
    for line in text.splitlines():
        match = re.fullmatch(r"([0-9a-f]{64})  ([A-Za-z0-9._-]+)", line)
        if not match or match[2] not in expected.values() or match[2] in found:
            raise BuildpoolError("unexpected or duplicate entry in SHA256SUMS")
        found[match[2]] = match[1]
    if set(found) != set(expected.values()):
        raise BuildpoolError("SHA256SUMS does not contain all Buildpool archives")
    return {platform: found[name] for platform, name in expected.items()}


def verified_checksums(version: str) -> dict[str, str]:
    release = gh_json(f"repos/{REPO}/releases/tags/v{version}")
    if release_version(release) != version:
        raise BuildpoolError(f"v{version} is not a published stable release")
    commit = verify_tag(version)
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "SHA256SUMS"
        landfall.run(["gh", "release", "download", f"v{version}", "--repo", REPO,
                      "--pattern", path.name, "--dir", tmp], f"downloading v{version} checksums")
        ref = f"refs/tags/v{version}"
        tag = f"v{version}"
        signer = release_repo(tag)
        options = []
        if tag in LEGACY_BUNDLES:
            bundle = Path(tmp) / "attestation.jsonl"
            blob = LEGACY_BUNDLES[tag]
            bundle.write_bytes(landfall.run(
                ["gh", "api", f"repos/{REPO}/git/blobs/{blob}", "-H", "Accept: application/vnd.github.raw+json"],
                f"retrieving the archived attestation for {tag}"))
            options = ["--bundle", str(bundle)]
        landfall.run(["gh", "attestation", "verify", str(path), f"--repo={signer}", *options,
                      f"--cert-identity=https://github.com/{signer}/.github/workflows/release.yml@{ref}", f"--source-ref={ref}",
                      f"--source-digest={commit}", "--deny-self-hosted-runners"],
                     f"verifying v{version} checksums")
        return checksums(path.read_text(encoding="ascii"), version)


def render(version: str) -> bytes:
    version_key(version)
    sums = verified_checksums(version)
    assets = filenames(version)
    origin = release_repo(f"v{version}")
    url = f"https://github.com/{origin}/releases/download/v{version}"
    return f'''class Buildpool < Formula
  desc "Remote build pool client and controller"
  homepage "https://github.com/{origin}"
  version "{version}"

  on_macos do
    depends_on arch: :arm64
    url "{url}/{assets["macos-arm64"]}"
    sha256 "{sums["macos-arm64"]}"
  end

  on_linux do
    on_arm do
      url "{url}/{assets["linux-arm64"]}"
      sha256 "{sums["linux-arm64"]}"
    end
    on_intel do
      url "{url}/{assets["linux-amd64"]}"
      sha256 "{sums["linux-amd64"]}"
    end
  end

  def install
    bin.install "buildpool"
  end

  test do
    assert_match "Run commands on the first available compatible worker", shell_output("#{{bin}}/buildpool --help")
    assert_match "Run the persistent HTTP controller", shell_output("#{{bin}}/buildpool serve --help")
  end
end
'''.encode()


def check_floor(version: str, new: bytes, base: bytes | None, history: list[str]) -> None:
    current = version_key(version)
    if base is not None and new != base and current <= version_key(landfall.decoded_version(base, FORMULA)):
        raise BuildpoolError("Buildpool must advance to a newer release")
    if any(current < version_key(previous) for previous in history):
        raise BuildpoolError(f"the tap has already shipped a release newer than {version}")


def update() -> None:
    existing = landfall.formula_at(Path("."), "HEAD", FORMULA)
    installed = landfall.decoded_version(existing, FORMULA) if existing is not None else None
    for version in stable_versions():
        # The base commit already verified the exact formula of this version.
        if version == installed:
            return
        try:
            formula = render(version)
        except UntrustedTag as exc:
            print(f"warning: skipping {exc}", file=sys.stderr)
            continue
        check_floor(version, formula, existing, landfall.history(Path("."), "HEAD", FORMULA))
        Path(FORMULA).write_bytes(formula)
        print(version)
        return


def check_tree(change: Path, base: Path, offline: bool) -> None:
    modes = landfall.tree_modes(change, "HEAD")
    previous = landfall.formula_at(base, "HEAD", FORMULA)
    mode = modes.get(FORMULA)
    if mode is None and previous is None:
        return
    if mode != "100644":
        raise BuildpoolError(f"{FORMULA} must be a regular file")
    actual = landfall.formula_at(change, "HEAD", FORMULA)
    if offline and actual == previous:
        return
    assert actual is not None
    version = landfall.decoded_version(actual, FORMULA)
    check_floor(version, actual, previous, landfall.history(base, "HEAD", FORMULA))
    if actual != render(version):
        raise BuildpoolError(f"{FORMULA} does not match the published, attested release")


if __name__ == "__main__":
    try:
        match sys.argv[1:]:
            case ["update"]:
                update()
            case ["check-tree", change, base, mode] if mode in ("offline", "online"):
                check_tree(Path(change), Path(base), mode == "offline")
            case _:
                raise BuildpoolError("usage: buildpool.py update | check-tree CHANGE BASE offline|online")
    except (BuildpoolError, landfall.LandfallError, OSError, ValueError) as exc:
        sys.exit(f"error: {exc}")
