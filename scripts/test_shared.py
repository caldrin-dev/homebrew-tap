"""Tests for shared.py, with throwaway git repositories and no network.

Run: python3 -I -m unittest discover -s scripts -p 'test_*.py'
"""

from __future__ import annotations

import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent))

import shared

VERSION = "1.2.3"
COMMIT = "0123456789abcdef0123456789abcdef01234567"
FORMULA = "Formula/example.rb"
SIGNATURE = shared.BEGIN + b"c2lnbmF0dXJl\n" + shared.END

# Commits in the throwaway repositories carry a made-up author, and git reads
# no user configuration, so nothing signs them.
GIT = {
    **shared.GIT_ENV,
    "GIT_AUTHOR_NAME": "Test",
    "GIT_AUTHOR_EMAIL": "test@example.com",
    "GIT_COMMITTER_NAME": "Test",
    "GIT_COMMITTER_EMAIL": "test@example.com",
}


def formula(version: str) -> bytes:
    return f'class Example < Formula\n  version "{version}"\nend\n'.encode()


def tag_payload(commit: str = COMMIT, kind: str = "commit", name: str = f"v{VERSION}") -> bytes:
    return (
        f"object {commit}\ntype {kind}\ntag {name}\n"
        f"tagger Someone <someone@example.com> 1700000000 +0000\n\n{name}\n"
    ).encode()


class SplitTagTest(unittest.TestCase):
    def refuses(self, raw: bytes, message: str) -> None:
        with self.assertRaisesRegex(shared.ReleaseError, message):
            shared.split_tag(raw, VERSION)

    def test_splits_a_signed_tag(self) -> None:
        self.assertEqual(shared.split_tag(tag_payload() + SIGNATURE, VERSION), (COMMIT, tag_payload(), SIGNATURE))

    def test_refuses_another_tag_name(self) -> None:
        self.refuses(tag_payload(name="v1.2.4") + SIGNATURE, "is named 'tag v1.2.4'")

    def test_refuses_an_object_that_is_not_a_commit(self) -> None:
        self.refuses(tag_payload(kind="tree") + SIGNATURE, "does not name a commit")

    def test_refuses_a_missing_commit(self) -> None:
        self.refuses(tag_payload(commit="") + SIGNATURE, "names no object")

    def test_refuses_an_extra_signature(self) -> None:
        self.refuses(tag_payload() + SIGNATURE + SIGNATURE, "exactly one signature")

    def test_refuses_an_unsigned_tag(self) -> None:
        self.refuses(tag_payload(), "exactly one signature")

    def test_refuses_text_after_the_signature(self) -> None:
        self.refuses(tag_payload() + SIGNATURE + b"more\n", "does not end with an SSH signature")

    def test_refuses_an_extra_header(self) -> None:
        payload = tag_payload().replace(b"\n\n", b"\nencoding ISO-8859-1\n\n", 1)
        self.refuses(payload + SIGNATURE, "unexpected header")


class FormulaVersionTest(unittest.TestCase):
    def test_reads_the_version(self) -> None:
        for version in (VERSION, "1.2.3-rc.1"):
            with self.subTest(version=version):
                self.assertEqual(shared.decoded_version(formula(version), "the formula"), version)

    def test_refuses_a_formula_without_a_version(self) -> None:
        with self.assertRaisesRegex(shared.ReleaseError, "exactly one version"):
            shared.decoded_version(b"class Example < Formula\nend\n", "the formula")

    def test_refuses_a_bad_version(self) -> None:
        with self.assertRaisesRegex(shared.ReleaseError, "not a release version"):
            shared.decoded_version(formula("1.2.3/../x"), "the formula")

    def test_refuses_text_that_is_not_utf8(self) -> None:
        with self.assertRaisesRegex(shared.ReleaseError, "the formula is not UTF-8"):
            shared.decoded_version(b"\xff", "the formula")


class Repo:
    """A throwaway git repository to commit files in."""

    def __init__(self, path: Path) -> None:
        self.path = path
        self.git("init", "-q", str(path))

    def git(self, *args: str) -> str:
        return subprocess.run(["git", *args], env=GIT, check=True, capture_output=True, text=True).stdout

    def commit(self, data: bytes | None) -> None:
        path = self.path / FORMULA
        if data is None:
            self.git("-C", str(self.path), "rm", "-q", FORMULA)
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(data)
            self.git("-C", str(self.path), "add", FORMULA)
        self.git("-C", str(self.path), "commit", "-q", "-m", "change")


class HistoryTest(unittest.TestCase):
    def setUp(self) -> None:
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.dir = Path(tmp.name)
        self.repo = Repo(self.dir / "repo")

    def test_history_outlives_a_deletion(self) -> None:
        for change in (formula("1.0.0"), formula("1.2.0"), None):
            self.repo.commit(change)
        self.assertEqual(shared.history(self.repo.path, "HEAD", FORMULA), ["1.2.0", "1.0.0"])
        self.assertEqual(shared.formula_at(self.repo.path, "HEAD~1", FORMULA), formula("1.2.0"))
        self.assertIsNone(shared.formula_at(self.repo.path, "HEAD", FORMULA))

    def test_history_keeps_a_line_a_merge_undid(self) -> None:
        # main went 1.0.0 then 1.4.0; a side branch went 1.0.0 then 1.2.0; the
        # merge took the side's 1.2.0. Simplified history would drop 1.4.0.
        path = str(self.repo.path)
        self.repo.commit(formula("1.0.0"))
        self.repo.git("-C", path, "branch", "side")
        self.repo.commit(formula("1.4.0"))
        self.repo.git("-C", path, "checkout", "-q", "side")
        self.repo.commit(formula("1.2.0"))
        self.repo.git("-C", path, "checkout", "-q", "-")
        self.repo.git("-C", path, "merge", "-q", "--no-edit", "-X", "theirs", "side")
        self.assertEqual(shared.formula_at(self.repo.path, "HEAD", FORMULA), formula("1.2.0"))
        self.assertIn("1.4.0", shared.history(self.repo.path, "HEAD", FORMULA))

    def test_refuses_a_shallow_clone(self) -> None:
        self.repo.commit(formula("1.0.0"))
        self.repo.commit(formula("1.2.0"))
        shallow = self.dir / "shallow"
        self.repo.git("clone", "-q", "--depth", "1", self.repo.path.as_uri(), str(shallow))
        with self.assertRaisesRegex(shared.ReleaseError, "shallow clone"):
            shared.history(shallow, "HEAD", FORMULA)


class ProcessTest(unittest.TestCase):
    def test_run_reports_a_failure(self) -> None:
        failed = subprocess.CompletedProcess([], 1, b"", b"broken\n")
        with (
            mock.patch.object(shared.subprocess, "run", return_value=failed),
            self.assertRaisesRegex(shared.ReleaseError, "looking up failed: broken"),
        ):
            shared.run(["gh"], "looking up")

    def test_git_env_drops_every_inherited_git_variable(self) -> None:
        env = shared.git_env(
            {
                "PATH": "/usr/bin",
                "HOME": "/home/someone",
                "GIT_CONFIG_COUNT": "1",
                "GIT_CONFIG_KEY_0": "url.https://mirror.example/.insteadOf",
                "GIT_CONFIG_VALUE_0": "https://github.com/",
                "GIT_CONFIG_PARAMETERS": "'http.sslverify'='false'",
                "GIT_DIR": "/elsewhere",
                "GIT_SSL_NO_VERIFY": "1",
                "GIT_CONFIG_GLOBAL": "/home/someone/.gitconfig",
            }
        )
        self.assertEqual(
            env,
            {
                "PATH": "/usr/bin",
                "HOME": "/home/someone",
                "GIT_CONFIG_GLOBAL": shared.os.devnull,
                "GIT_CONFIG_NOSYSTEM": "1",
                "GIT_TERMINAL_PROMPT": "0",
            },
        )


if __name__ == "__main__":
    unittest.main()
