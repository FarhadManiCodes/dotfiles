"""Exercise mirrorlist-rank --check against a saved status report; never touch the network."""

import json
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "bash/mirrorlist-rank"

CURL = """#!/bin/bash
[[ -z ${CURL_FAIL:-} ]] || exit 7
while (($#)); do
  [[ $1 == -o ]] && { cp -- "$STATUS" "$2"; exit; }
  shift
done
exit 2
"""


def mirror(url, *, active=True, completion=1.0, delay=60):
    return {
        "url": url,
        "active": active,
        "completion_pct": completion,
        "delay": delay,
    }


class MirrorlistCheckTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory(prefix="mirrorlist-rank-test-")
        self.addCleanup(tmp.cleanup)
        self.base = Path(tmp.name)
        bin_dir = self.base / "bin"
        bin_dir.mkdir()
        curl = bin_dir / "curl"
        curl.write_text(CURL)
        curl.chmod(0o755)
        self.status = self.base / "status.json"
        self.list = self.base / "mirror list"
        self.env = {
            "PATH": f"{bin_dir}:/usr/bin",
            "STATUS": str(self.status),
            "LC_ALL": "C.UTF-8",
        }

    def run_rank(self, *args, **env):
        return subprocess.run(
            ["bash", str(SOURCE), *args],
            env={**self.env, **env},
            capture_output=True,
            text=True,
            check=False,
        )

    def check(self, servers, mirrors, body=None, **env):
        self.list.write_text(
            "## a comment\n"
            + "".join(f"Server = {s}$repo/os/$arch\n" for s in servers)
        )
        self.status.write_text(
            json.dumps({"urls": mirrors}) if body is None else body
        )
        return self.run_rank("--check", str(self.list), **env)

    def test_healthy_mirrors_print_nothing(self):
        result = self.check(["https://a/"], [mirror("https://a/")])
        self.assertEqual(
            (result.returncode, result.stdout, result.stderr), (0, "", "")
        )

    def test_each_problem_is_named(self):
        result = self.check(
            [
                "https://gone/",
                "https://off/",
                "https://flaky/",
                "https://late/",
                "https://ok/",
            ],
            [
                mirror("https://off/", active=False),
                mirror("https://flaky/", completion=0.9),
                mirror("https://late/", delay=30 * 3600),
                mirror("https://ok/", completion=0.95, delay=86400),
            ],
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(
            sorted(result.stdout.splitlines()),
            [
                "https://flaky/ — failed 10 of the last 96 mirror checks",
                "https://gone/ — no longer on the Arch mirror list",
                "https://late/ — 30 h behind upstream",
                "https://off/ — marked inactive by Arch",
            ],
        )

    def test_unreachable_status_fails_with_a_reason(self):
        result = self.check(
            ["https://a/"], [mirror("https://a/")], CURL_FAIL="1"
        )
        self.assertEqual(result.returncode, 1)
        self.assertEqual(result.stdout, "")
        self.assertEqual(
            result.stderr,
            "mirrorlist-rank: no mirror status from archlinux.org\n",
        )

    def test_a_reply_without_mirrors_is_no_answer(self):
        # without the guard these read as all healthy, all delisted or
        # unreadable
        for body in (
            "",
            " \n ",
            "not json",
            '{"detail":"maintenance"}',
            '{"urls":[]}',
        ):
            with self.subTest(body=body):
                result = self.check(["https://a/"], [], body=body)
                self.assertEqual(result.returncode, 1)
                self.assertEqual(result.stdout, "")
                self.assertIn(
                    "no mirror status from archlinux.org", result.stderr
                )

    def test_a_list_without_servers_is_not_called_healthy(self):
        result = self.check([], [mirror("https://a/")])
        self.assertEqual(result.returncode, 1)
        self.assertIn("no Server line", result.stderr)

    def test_a_server_line_without_a_url_is_not_a_mirror(self):
        # A blank value is dropped, not looked up (where it would read as a
        # mirror Arch has delisted).
        self.list.write_text(
            "Server = \nServer =\nServer = https://ok/$repo/os/$arch\n"
        )
        self.status.write_text(json.dumps({"urls": [mirror("https://ok/")]}))
        result = self.run_rank("--check", str(self.list))
        self.assertEqual(
            (result.returncode, result.stdout, result.stderr), (0, "", "")
        )

    def test_only_server_lines_without_a_url_fail_the_check(self):
        # Server lines exist, none with a url: no healthy verdict from them.
        self.list.write_text("Server =\nServer =   \n")
        self.status.write_text(json.dumps({"urls": [mirror("https://a/")]}))
        result = self.run_rank("--check", str(self.list))
        self.assertEqual(result.returncode, 1)
        self.assertEqual(result.stdout, "")
        self.assertIn("no Server line", result.stderr)

    def test_trailing_whitespace_is_not_part_of_the_url(self):
        # pacman trims the value, so a hand-edited trailing space must not read
        # as a mirror Arch has delisted.
        self.list.write_text("Server = https://ok/   \n")
        self.status.write_text(json.dumps({"urls": [mirror("https://ok/")]}))
        result = self.run_rank("--check", str(self.list))
        self.assertEqual(
            (result.returncode, result.stdout, result.stderr), (0, "", "")
        )

    def test_an_unreadable_list_fails_with_a_reason(self):
        for path in (str(self.base / "missing"), ""):
            with self.subTest(path=path):
                result = self.run_rank("--check", path)
                self.assertEqual(result.returncode, 1)
                self.assertIn("cannot read", result.stderr)

    def test_check_refuses_other_options(self):
        for args in (
            ("--install", "--check"),
            ("--check", "--install"),
            ("--check", str(self.list), "--install"),
            ("-c", "AT", "--check"),
        ):
            with self.subTest(args=args):
                result = self.run_rank(*args)
                self.assertEqual(result.returncode, 1)
                self.assertIn("--check", result.stderr)
                self.assertNotIn("cannot read", result.stderr)


if __name__ == "__main__":
    unittest.main()
