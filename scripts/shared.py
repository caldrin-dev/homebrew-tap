"""What the scripts that verify a release share: running commands, reading git
without the user's configuration, parsing a signed tag, and reading the versions
a formula declares.
"""

from __future__ import annotations

import os
import re
import subprocess
from pathlib import Path

VERSION = re.compile(r"[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z]+(\.[0-9A-Za-z]+)*)?")
COMMIT = re.compile(r"[0-9a-f]{40}")
BEGIN = b"-----BEGIN SSH SIGNATURE-----\n"
END = b"-----END SSH SIGNATURE-----\n"


def git_env(environ: dict[str, str]) -> dict[str, str]:
    """The environment git runs in: no inherited GIT_ variable, and no user or
    system configuration, so that nothing like a url insteadOf rule can change
    where the tag comes from."""
    clean = {key: value for key, value in environ.items() if not key.startswith("GIT_")}
    return {**clean, "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1", "GIT_TERMINAL_PROMPT": "0"}


GIT_ENV = git_env(dict(os.environ))


class ReleaseError(Exception):
    pass


def run(args: list[str], what: str, env: dict[str, str] | None = None) -> bytes:
    try:
        result = subprocess.run(args, capture_output=True, check=False, env=env)
    except OSError as error:
        raise ReleaseError(f"{what} failed: {error}") from error
    if result.returncode != 0:
        detail = result.stderr.decode("utf-8", "replace").strip()
        raise ReleaseError(f"{what} failed: {detail}")
    return result.stdout


def split_tag(raw: bytes, version: str) -> tuple[str, bytes, bytes]:
    """The commit a tag object names, the payload its signature covers, and the signature.

    Refuses anything but exactly one SSH signature at the end, and a header other
    than object, type commit, tag v<version> and tagger, in that order.
    """
    if raw.count(b"-----BEGIN ") != 1 or raw.count(b"-----END ") != 1:
        raise ReleaseError(f"tag v{version} does not carry exactly one signature")
    start = raw.find(BEGIN)
    if start <= 0 or raw[start - 1 : start] != b"\n" or not raw.endswith(END):
        raise ReleaseError(f"tag v{version} does not end with an SSH signature")
    payload, signature = raw[:start], raw[start:]
    header, sep, _ = payload.partition(b"\n\n")
    try:
        lines = header.decode("utf-8").split("\n")
    except UnicodeDecodeError as error:
        raise ReleaseError(f"tag v{version} has a header that is not UTF-8") from error
    if not sep or len(lines) != 4:
        raise ReleaseError(f"tag v{version} has an unexpected header")
    kind, _, commit = lines[0].partition(" ")
    if kind != "object" or not COMMIT.fullmatch(commit):
        raise ReleaseError(f"tag v{version} names no object")
    if lines[1] != "type commit":
        raise ReleaseError(f"tag v{version} does not name a commit")
    if lines[2] != f"tag v{version}":
        raise ReleaseError(f"tag v{version}'s object is named {lines[2]!r}")
    if not lines[3].startswith("tagger "):
        raise ReleaseError(f"tag v{version} has no tagger")
    return commit, payload, signature


def formula_version(text: str) -> str:
    """The version a formula declares on its own version line."""
    found = re.findall(r'^  version "([^"\n]*)"$', text, flags=re.MULTILINE)
    if len(found) != 1:
        raise ReleaseError("the formula does not declare exactly one version")
    if not VERSION.fullmatch(found[0]):
        raise ReleaseError(f"not a release version: {found[0]!r}")
    return found[0]


def decoded_version(text: bytes, what: str) -> str:
    try:
        return formula_version(text.decode("utf-8"))
    except UnicodeDecodeError as error:
        raise ReleaseError(f"{what} is not UTF-8") from error


def git(repository: Path, *args: str) -> bytes:
    return run(["git", "-C", str(repository), *args], f"git {args[0]}", env=GIT_ENV)


def tree_modes(repository: Path, commit: str) -> dict[str, str]:
    """Each path in the commit's tree, with its mode, as git stores it."""
    modes = {}
    for record in git(repository, "ls-tree", "-r", "-z", "--full-tree", commit).split(b"\0"):
        if record:
            meta, _, path = record.partition(b"\t")
            modes[path.decode("utf-8", "surrogateescape")] = meta.split(b" ", 1)[0].decode()
    return modes


def formula_at(repository: Path, commit: str, path: str) -> bytes | None:
    """The formula as the commit has it, or None if it has none."""
    if not git(repository, "ls-tree", "--name-only", commit, "--", path).strip():
        return None
    return git(repository, "show", f"{commit}:{path}")


def history(repository: Path, revision: str, path: str) -> list[str]:
    """Every version the formula has declared up to the revision."""
    if git(repository, "rev-parse", "--is-shallow-repository").strip() != b"false":
        raise ReleaseError(f"{repository} is a shallow clone, so the formula's history is incomplete")
    versions = []
    # --full-history: without it, git skips a line of history that a merge
    # undid, and with it the highest version that line had.
    for commit in git(repository, "log", "--full-history", "--format=%H", revision, "--", path).decode().split():
        text = formula_at(repository, commit, path)
        if text is None:
            continue
        try:
            versions.append(decoded_version(text, f"{path} at {commit}"))
        except ReleaseError:
            continue
    return versions
