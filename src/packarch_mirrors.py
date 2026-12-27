#!/usr/bin/python3 -I
# SPDX-License-Identifier: GPL-3.0-or-later
"""Select a working HTTPS mirror for each active CachyOS mirrorlist."""

import argparse
import fcntl
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

PACMAN_DIR = Path("/etc/pacman.d")
ARCH_LIST = "mirrorlist"
CACHY_LISTS = ("cachyos-mirrorlist", "cachyos-v3-mirrorlist", "cachyos-v4-mirrorlist")
SERVER = re.compile(r"^\s*Server\s*=\s*(\S+)\s*(?:#.*)?$")
MAX_MIRRORS = 5


def servers(text):
    for index, line in enumerate(text.splitlines(keepends=True)):
        match = SERVER.match(line)
        if match:
            yield index, match[1]


def expand(template, arch, repo):
    return template.replace("$arch", arch).replace("$repo", repo).rstrip("/")


def pacman_conf(*args):
    return subprocess.check_output(["pacman-conf", *args], text=True).splitlines()


def active_lists(originals, arch):
    # Match the URLs actually enabled by pacman, including znver4 on the v4 list.
    active = {}
    for repo in pacman_conf("--repo-list"):
        if not re.fullmatch(r"cachyos(?:-[\w.-]+)?", repo):
            continue
        urls = {s.rstrip("/") for s in pacman_conf("-r", repo, "Server")}
        for name in CACHY_LISTS:
            if any(expand(t, arch, repo) in urls for _, t in servers(originals.get(name, ""))):
                active.setdefault(name, []).append(repo)
    return active


def verified(url, repo, work):
    db = work / "repo.db"
    sig = work / "repo.db.sig"
    for target, suffix, limit in ((sig, ".sig", "64K"), (db, "", "32M")):
        result = subprocess.run([
            "curl", "-q", "--globoff", "--proto", "=https", "--fail", "--silent", "--location",
            "--connect-timeout", "4", "--max-time", "12", "--max-filesize", limit,
            "--output", target, "--", f"{url}/{repo}.db{suffix}",
        ])
        if result.returncode or not target.is_file() or not target.stat().st_size:
            return False
    return subprocess.run(
        ["pacman-key", "--verify", sig, db],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
    ).returncode == 0


def select_mirror(text, arch, repos, work):
    # Only skip failed candidates. Keep all other entries in their original order.
    lines = text.splitlines(keepends=True)
    failed = []
    for index, template in servers(text):
        if len(failed) == MAX_MIRRORS:
            break
        for repo in repos:
            url = expand(template, arch, repo)
            if not url.startswith("https://") or not verified(url, repo, work):
                print(f"Skipping {url} (verification failed)", file=sys.stderr)
                failed.append(index)
                break
        else:
            print(f"OK  {template} ({', '.join(repos)})", flush=True)
            for pos in failed:
                lines[pos] = "# " + lines[pos]
            return "".join(lines)
    raise RuntimeError(f"No verified mirror for {', '.join(repos)}")


def rank(originals, work):
    # The upstream tool writes directly to /etc/pacman.d. Isolate those writes
    # until all signature checks have succeeded, including on an interrupted run.
    stage = work / "rank"
    stage.mkdir()
    for name, text in originals.items():
        (stage / name).write_text(text)
    subprocess.run([
        "unshare", "--mount", "--propagation", "private", "sh", "-ec",
        'mount --bind "$1" /etc/pacman.d && exec /usr/bin/cachyos-rate-mirrors',
        "sh", stage,
    ], check=True)
    return {name: (stage / name).read_text() for name in originals}


def replace_file(path, text, mode):
    # A same-directory rename prevents readers seeing a partially written list.
    with tempfile.NamedTemporaryFile(dir=path.parent, mode="w", delete=False) as tmp:
        try:
            tmp.write(text)
            tmp.flush()
            os.fchmod(tmp.fileno(), mode)
            os.replace(tmp.name, path)
        finally:
            Path(tmp.name).unlink(missing_ok=True)


def update_lists(directory, work, rerank):
    originals = {}
    for name in (ARCH_LIST, *CACHY_LISTS):
        path = directory / name
        if path.is_symlink():
            raise RuntimeError(f"Refusing to replace symbolic link {path}")
        if path.is_file():
            originals[name] = path.read_text()

    arch, *_ = pacman_conf("Architecture")
    active = active_lists(originals, arch)
    if not active and not rerank:
        raise RuntimeError("No active CachyOS mirrorlist found")
    candidates = rank(originals, work) if rerank else originals
    changes = {}
    if rerank:
        if not any(servers(candidates.get(ARCH_LIST, ""))):
            raise RuntimeError("Empty Arch mirrorlist")
        changes[ARCH_LIST] = candidates[ARCH_LIST]
    for name, repos in active.items():
        changes[name] = select_mirror(candidates[name], arch, repos, work)

    # A manual edit or a concurrent external ranking takes precedence.
    if any((directory / name).read_text() != originals[name] for name in changes):
        raise RuntimeError("Mirrorlists changed during verification. Please retry.")
    for name, text in changes.items():
        if text != originals[name]:
            mode = (directory / name).stat().st_mode & 0o666
            replace_file(directory / (name + "-backup"), originals[name], mode)
            replace_file(directory / name, text, mode)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--rank", action="store_true", help="rank mirrors, then verify them")
    mode.add_argument("--repair", action="store_true", help="verify the current lists and skip failing mirrors")
    args = parser.parse_args()
    if os.geteuid() != 0:
        parser.error("Run as root")
    os.environ["PATH"] = "/usr/bin"
    with open("/run/packarch-mirrors.lock", "w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        with tempfile.TemporaryDirectory(prefix="packarch-mirrors-", dir="/tmp") as work:
            update_lists(PACMAN_DIR, Path(work), args.rank)


if __name__ == "__main__":
    try:
        main()
    except (OSError, RuntimeError, ValueError, subprocess.CalledProcessError) as error:
        sys.exit(f"packarch-mirrors: {error}")
