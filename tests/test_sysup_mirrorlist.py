"""Exercise sysup's mirrorlist step around a stubbed mirrorlist-rank; never touch the network."""

from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
STEP = ROOT / "zsh/functions/sysup/mirrorlist.zsh"

STUB = """#!/bin/sh
printf '%s\\n' "$@" >"$ARGS_LOG"
printf '%b' "${STUB_OUT:-}"
[ -z "${STUB_ERR:-}" ] || echo "$STUB_ERR" >&2
exit "${STUB_RC:-0}"
"""


class SysupMirrorlistTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory(prefix="sysup-mirrorlist-test-")
        self.addCleanup(tmp.cleanup)
        self.base = Path(tmp.name)
        self.bin = self.base / "bin"
        self.bin.mkdir()
        stub = self.bin / "mirrorlist-rank"
        stub.write_text(STUB)
        stub.chmod(0o755)
        self.args_log = self.base / "args"
        self.list = self.base / "mirror list"
        self.list.write_text(
            "".join(f"Server = https://{n}/$repo/os/$arch\n" for n in "abc")
        )
        self.env = {
            "PATH": f"{self.bin}:/usr/bin",
            "ARGS_LOG": str(self.args_log),
            "LC_ALL": "C.UTF-8",
        }

    def step(self, max_age=90, **env):
        """Run the step on the copy; stdin is not a terminal, so it never prompts."""
        return subprocess.run(
            [
                "zsh",
                "-fc",
                f'source "{STEP}"; _sysup_mirrorlist_check {max_age} "$1"',
                "zsh",
                str(self.list),
            ],
            env={**self.env, **env},
            stdin=subprocess.DEVNULL,
            capture_output=True,
            text=True,
            check=False,
        )

    def test_a_healthy_list_says_so(self):
        result = self.step()
        self.assertIn("all still listed, active and in sync", result.stdout)
        self.assertEqual(
            self.args_log.read_text().splitlines(),
            ["--check", str(self.list)],
        )

    def test_problems_are_listed_and_the_fix_named(self):
        result = self.step(
            STUB_OUT="https://a/ — marked inactive by Arch\\n"
            "https://b/ — 30 h behind upstream\\n"
        )
        self.assertIn(
            "⚠ 2 of the listed mirrors need attention:", result.stdout
        )
        self.assertIn(
            "        https://b/ — 30 h behind upstream", result.stdout
        )
        self.assertIn("fix: mirrorlist-rank --install", result.stdout)

    def test_a_check_that_cannot_run_offers_no_rerank(self):
        # stale, so only the failed check stands between it and the offer
        result = self.step(
            max_age=-1, STUB_RC="1", STUB_ERR="mirrorlist-rank: offline"
        )
        self.assertEqual(result.returncode, 0)
        self.assertIn("mirrorlist-rank: offline", result.stderr)
        self.assertIn("   mirror validity NOT checked", result.stdout)
        self.assertNotIn("still listed", result.stdout)
        self.assertNotIn("fix:", result.stdout)

    def test_a_silent_failure_still_says_not_checked(self):
        # killed, or dying without a message: the step still says so
        result = self.step(STUB_RC="1")
        self.assertEqual(result.stderr, "")
        self.assertIn("   mirror validity NOT checked", result.stdout)

    def test_without_mirrorlist_rank_validity_is_not_checked(self):
        result = self.step(PATH="/usr/bin")
        self.assertIn(
            "mirrorlist-rank not on PATH — mirror validity NOT checked",
            result.stdout,
        )
        self.assertFalse(self.args_log.exists())


if __name__ == "__main__":
    unittest.main()
