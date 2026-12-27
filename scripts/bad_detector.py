#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.11"
# dependencies = []
# ///

import argparse
import os
import re
import sys
from collections import Counter
from dataclasses import dataclass
from pathlib import Path

IGNORE_FILE = Path(__file__).with_name("bad_ignore")
DEFAULT_PATHS = [Path("Ed"), Path("Base")]

USE_COLOR = sys.stdout.isatty() and not os.environ.get("NO_COLOR")
COLORS = {"error": "\033[1;31m", "warn": "\033[1;33m", "info": "\033[1;34m"}
RESET = "\033[0m"


@dataclass
class Check:
    severity: str
    pattern: str
    message: str
    # lines containing any of these are fine. file paths work too
    exceptions: tuple[str, ...] = ()
    is_regex: bool = False
    skips_theorems: bool = False
    pedantic: bool = False

    @property
    def regex(self) -> re.Pattern[str]:
        return re.compile(self.pattern if self.is_regex else re.escape(self.pattern))


PANIC = "panicking doesnt stop the program, it carries on with a default value"
EMPTIES = "empties the file first, a failed write loses the old contents"
EMPTIES_ON_OPEN = ".write mode empties the file as soon as it is opened"
UNDERLYING = "index into the underlying array, not into the slice"

CHECKS = [
    Check("warn", "ofUInt8", "careful with non ascii bytes", ("Base/Extension/Ascii.lean", "match ")),
    Check(
        "warn",
        "toUInt8",
        "non injective; keeps the low byte of the number. fine on ascii literals",
        ("'.toUInt8",),
    ),
    Check("error", "ofNat", "fallible but doesnt feel like telling you. Char gives 0, UInt8 wraps"),
    Check("warn", "getLine", "might replace invalid characters to try and save you"),
    Check("error", "fromUTF8!", "prefer the version that returns Option"),
    Check("info", "toString", "does non trivial things. beware", ("toString e :=",)),
    Check("warn", "fromUTF8Lossy", "for messages only, replaces invalid bytes"),
    Check("warn", "readFile", "throws on invalid utf8. readBinFile takes anything"),
    Check("warn", "readToEnd", "throws on invalid utf8. readBinToEnd takes anything"),
    Check("error", "FS.lines", "might replace invalid characters, like getLine"),
    Check("warn", "Handle.mk", EMPTIES_ON_OPEN),
    Check("warn", "withFile", EMPTIES_ON_OPEN),
    Check("error", "]!", PANIC),
    Check("error", "get!", PANIC),
    Check("error", "head!", PANIC),
    Check("error", "back!", PANIC),
    Check("error", "toNat!", PANIC),
    Check("error", "toInt!", PANIC),
    Check("error", "panic!", PANIC),
    Check("error", "unreachable!", PANIC),
    Check("error", "assert!", PANIC),
    Check("warn", ".read 1", "eof is not an error, it is an empty array"),
    Check("warn", "setIfInBounds", "does nothing when out of bounds, without telling you"),
    Check("warn", "writeFile", EMPTIES),
    Check("warn", "writeBinFile", EMPTIES),
    Check("info", ".stop", UNDERLYING, ("Base/Collections/ByteSlice.lean",)),
    Check("info", ".start", UNDERLYING, ("Base/Collections/ByteSlice.lean",)),
    Check(
        "info",
        " - ",
        "Nat stops at 0, UInt8 wraps",
        ("Base/Nat.lean",),
        skips_theorems=True,
    ),
    Check("info", "partial def", "nobody checked that this terminates"),
    Check("info", "XXX", "marked for rewrite"),
    Check("info", "COWARD", "prove this you coward"),
    Check("info", r"\b(?i:icky)\b", "it works, no need to like it", is_regex=True, pedantic=True),
    Check("info", "FIXME", "not implemented"),
    Check("info", ".error _", "error thrown away"),
    Check("info", r" [=!]= \.", "comparing with a constructor", is_regex=True),
    Check("info", r"\.drop [2-9]", "magic number", is_regex=True, pedantic=True),
]

UNWRITTEN = ["binary search", "splitting into lines"]


@dataclass
class Line:
    file: Path
    number: int
    text: str
    kind: str
    declaration: str

    def __str__(self) -> str:
        return f"{self.file}:{self.number}:{self.text}"

    def key(self, check: Check) -> str:
        return f"[{check.pattern}] {self.file} {self.declaration}: {self.text.strip()}"


ATTRIBUTE = re.compile(r"@\[[^]]*\] *")
DECLARATION = re.compile(
    r"(?:(?:public|private|protected|noncomputable|partial|unsafe|scoped|local) +)*"
    r"(def|theorem|abbrev|instance|structure|inductive|class|example|opaque|axiom)"
    r"(?:$| [ :({]*([^ :({]*))"
)
CONTINUATION = re.compile(r"where|termination_by|decreasing_by|[|)]")


def declared(text: str) -> tuple[str, str] | None:
    found = DECLARATION.match(ATTRIBUTE.sub("", text))
    return found and (found[1], found[2] or found[1])


def read_lines(file: Path) -> list[Line]:
    lines = []
    kind = declaration = "-"
    # unindented lines that are not declarations belong to the next one
    pending: list[Line] = []
    for number, text in enumerate(file.read_text(encoding="utf-8").split("\n"), start=1):
        if not text.strip():
            continue
        line = Line(file, number, text, kind, declaration)
        lines.append(line)
        if found := declared(text):
            kind, declaration = line.kind, line.declaration = found
            for waiting in pending:
                waiting.kind, waiting.declaration = found
            pending = []
        elif pending or not (text.startswith(" ") or CONTINUATION.match(text)):
            line.kind = line.declaration = "-"
            pending.append(line)
    return lines


def lean_files(path: Path) -> list[Path]:
    return sorted(path.rglob("*.lean")) if path.is_dir() else [path]


def read_ignored() -> list[str]:
    if not IGNORE_FILE.exists():
        return []
    lines = IGNORE_FILE.read_text(encoding="utf-8").splitlines()
    return [line for line in lines if line and not line.startswith("#")]


def paint(color: str, text: str) -> str:
    return f"{color}{text}{RESET}" if USE_COLOR else text


def report(severity: str, message: str, lines: list[str]) -> None:
    if lines:
        print(paint(COLORS[severity], f"-- {message}"), *lines, "", sep="\n")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("-k", "--keys", action="store_true", help="print keys for bad_ignore")
    parser.add_argument("--pedant", action="store_true", help="show the pedantic ones too")
    parser.add_argument("paths", nargs="*", type=Path)
    args = parser.parse_args()

    paths = args.paths or DEFAULT_PATHS
    for path in paths:
        if not path.exists():
            print(f"{path}: no such file or directory", file=sys.stderr)
            return 2

    lines = [line for path in paths for file in lean_files(path) for line in read_lines(file)]
    ignored = Counter(read_ignored())
    raised: Counter[str] = Counter()
    status = 0

    for check in CHECKS:
        shown = []
        for line in lines:
            if not check.regex.search(line.text):
                continue
            if any(exception in str(line) for exception in check.exceptions):
                continue
            if check.skips_theorems and line.kind == "theorem":
                continue
            key = line.key(check)
            raised[key] += 1
            if key in ignored or (check.pedantic and not args.pedant):
                continue
            if args.keys:
                shown.append(key)
            else:
                text = check.regex.sub(lambda m: paint(COLORS["error"], m[0]), line.text)
                shown.append(f"{line.file}:{line.number}:{text}")
        report(check.severity, check.message, shown)
        if shown and check.severity == "error":
            status = 1

    report("info", "write this you coward", UNWRITTEN)

    if not args.paths:
        report(
            "warn",
            "in bad_ignore but never raised",
            [key for key in ignored if key not in raised],
        )
        report(
            "warn",
            "ambiguous in bad_ignore. list it once per copy if they are all fine",
            [
                f"{raised[key]} raised, {count} ignored: {key}"
                for key, count in ignored.items()
                if raised[key] > count
            ],
        )

    return status


if __name__ == "__main__":
    sys.exit(main())
