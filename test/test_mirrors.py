# SPDX-License-Identifier: GPL-3.0-or-later
import subprocess
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from src import packarch_mirrors as mirrors


class MirrorTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.base, self.v3, self.v4 = mirrors.CACHY_LISTS
        self.originals = {mirrors.ARCH_LIST: "Server = https://arch/$repo/os/$arch\n"}
        for name, suffix in zip(mirrors.CACHY_LISTS, ("", "_v3", "_v4")):
            self.originals[name] = "# local settings\n" + "".join(
                f"Server = https://{host}/$arch{suffix}/$repo\n"
                for host in ("fast", "next", "last")
            )
        for name, text in self.originals.items():
            (self.root / name).write_text(text)
        self.repos = {"cachyos": "", "cachyos-znver4": "_v4", "cachyos-extra-znver4": "_v4"}
        self.enterContext(patch.object(mirrors, "pacman_conf", self.conf))
        self.probe = self.enterContext(patch.object(mirrors, "verified", return_value=True))

    def conf(self, *args):
        if args == ("Architecture",):
            return ["x86_64", "x86_64_v3", "x86_64_v4"]
        if args == ("--repo-list",):
            return [*self.repos, "core", "extra", "packarch"]
        _, repo, _ = args
        return [f"https://{host}/x86_64{self.repos[repo]}/{repo}" for host in ("fast", "next", "last")]

    def read(self, name):
        return (self.root / name).read_text()

    def test_bad_extra_rejects_mirror_for_entire_group_only(self):
        self.probe.side_effect = lambda url, repo, _: url != "https://fast/x86_64_v4/cachyos-extra-znver4"
        mirrors.update_lists(self.root, self.root, False)
        for name in (self.base, self.v3, mirrors.ARCH_LIST):
            self.assertEqual(self.read(name), self.originals[name])
        self.assertEqual(self.read(self.v4), self.originals[self.v4].replace("Server", "# Server", 1))
        self.assertEqual(self.read(self.v4 + "-backup"), self.originals[self.v4])
        mirrors.update_lists(self.root, self.root, False)
        self.assertEqual(self.read(self.v4 + "-backup"), self.originals[self.v4])

    def test_v3_and_generic_lists_can_use_different_mirrors(self):
        self.repos = {"cachyos": "", "cachyos-extra-v3": "_v3"}
        self.probe.side_effect = lambda url, repo, _: not url.startswith("https://fast/")
        mirrors.update_lists(self.root, self.root, False)
        for name in (self.base, self.v3):
            self.assertIn("# Server = https://fast/", self.read(name))
        self.assertEqual(self.read(self.v4), self.originals[self.v4])

    def test_failed_ranking_keeps_every_list_and_backup(self):
        ranked = {name: text.replace("fast", "new") for name, text in self.originals.items()}
        self.probe.side_effect = lambda url, repo, _: repo == "cachyos"
        with patch.object(mirrors, "rank", return_value=ranked), self.assertRaises(RuntimeError):
            mirrors.update_lists(self.root, self.root, True)
        self.assertEqual({p.name: p.read_text() for p in self.root.iterdir()}, self.originals)

    def test_successful_ranking_installs_only_checked_lists_and_arch(self):
        ranked = {name: text.replace("https://", "https://new-") for name, text in self.originals.items()}
        with patch.object(mirrors, "rank", return_value=ranked):
            mirrors.update_lists(self.root, self.root, True)
        for name in (mirrors.ARCH_LIST, self.base, self.v4):
            self.assertEqual(self.read(name), ranked[name])
        self.assertEqual(self.read(self.v3), self.originals[self.v3])

    def test_external_change_wins(self):
        def changed(*args):
            (self.root / self.base).write_text("# administrator change")
            return True

        self.probe.side_effect = changed
        with self.assertRaises(RuntimeError):
            mirrors.update_lists(self.root, self.root, False)
        self.assertEqual(self.read(self.base), "# administrator change")

    def test_empty_list_and_exhausted_budget(self):
        self.probe.return_value = False
        for text in ("# disabled\n", self.originals[self.base] * 4):
            with self.assertRaises(RuntimeError):
                mirrors.select_mirror(text, "x86_64", ["cachyos"], self.root)
        self.assertEqual(self.probe.call_count, mirrors.MAX_MIRRORS)


class VerificationTests(unittest.TestCase):
    def test_signature_is_required_and_checked_against_same_server(self):
        def run(args, **kwargs):
            if args[0] == "curl":
                Path(args[args.index("--output") + 1]).write_bytes(b"download")
            return subprocess.CompletedProcess(args, int(args[0] == "pacman-key"))

        with tempfile.TemporaryDirectory() as tmp, patch.object(subprocess, "run", side_effect=run) as cmd:
            self.assertFalse(mirrors.verified("https://server/repo", "repo", Path(tmp)))
            sig, db, verify = [call.args[0] for call in cmd.call_args_list]
            self.assertEqual(sig[-1], "https://server/repo/repo.db.sig")
            self.assertEqual(db[-1], "https://server/repo/repo.db")
            self.assertEqual(verify, ["pacman-key", "--verify", Path(tmp) / "repo.db.sig", Path(tmp) / "repo.db"])

    def test_missing_signature_fails_before_download_of_database(self):
        with tempfile.TemporaryDirectory() as tmp, patch.object(subprocess, "run") as cmd:
            cmd.return_value.returncode = 22
            self.assertFalse(mirrors.verified("https://server/repo", "repo", Path(tmp)))
            self.assertEqual(cmd.call_count, 1)
