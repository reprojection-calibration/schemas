"""Check that VERSION is bumped far enough for what changed since the last release."""

import re
import subprocess
import sys
from pathlib import Path


def git(*args):
    return subprocess.run(["git", *args], check=True, capture_output=True, text=True).stdout


def tokens(text):
    """Split into words and symbols, so that changes to comments and whitespace do not count."""
    return re.findall(r"\w+|\S", re.sub(r"(--|//).*", "", text))


def breaks_proto(last):
    result = subprocess.run(["buf", "breaking", "proto", "--against", f".git#tag={last},subdir=proto"])
    if result.returncode not in (0, 100):  # 100 means that buf found a breaking change.
        sys.exit("buf failed.")
    return result.returncode == 100


def needed_bump(status, path, last):
    if status == "A":
        return "minor"
    if status == "D":
        return "major"
    if tokens(git("show", f"{last}:{path}")) == tokens(Path(path).read_text()):
        return "patch"
    if path.startswith("proto/") and not breaks_proto(last):
        return "minor"
    return "major"


version = Path("VERSION").read_text().strip()
if not re.fullmatch(r"\d+\.\d+\.\d+", version):
    sys.exit("VERSION must contain only a version like 1.2.3.")

last = git("describe", "--tags", "--abbrev=0", "--match", "[0-9]*").strip()
major, minor, patch = map(int, last.split("."))
minimum = {
    "patch": (major, minor, patch + 1),
    "minor": (major, minor + 1, 0),
    "major": (major + 1, 0, 0),
}

needed = (major, minor, patch)
# With --no-renames a renamed file counts as one removed and one added file.
for line in git("diff", "--no-renames", "--name-status", last, "--", "sql", "proto").splitlines():
    status, path = line.split("\t")
    bump = needed_bump(status, path, last)
    print(f"{bump}: {path} ({status})")  # A is added, D is removed and M is modified.
    needed = max(needed, minimum[bump])

if tuple(map(int, version.split("."))) < needed:
    sys.exit(f"VERSION is {version}, but the changes since {last} need at least {'.'.join(map(str, needed))}.")
print(f"VERSION {version} is fine, the last release is {last}.")
