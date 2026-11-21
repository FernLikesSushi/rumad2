#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["pyte>=0.8"]
# ///
"""Record RUMAD screens over plain ssh, redact them, then promote them into screens/.

    pipx run scripts/record_screens.py record                 # drive RUMAD normally; Ctrl-] stops
    pipx run scripts/record_screens.py redact SESSION         # writes redacted/ + review.md
    pipx run scripts/record_screens.py promote SESSION DIR [--only 2,3] [--name 3=horario_x]

Sessions live in screens/_staging/<timestamp>/ (gitignored): raw/ holds unredacted
screens and must never be committed. PF1-PF4 are your terminal's F1-F4.
"""

from __future__ import annotations

import argparse
import codecs
import json
import os
import pty
import random
import re
import select
import signal
import string
import struct
import sys
import termios
import time
import tty
from datetime import datetime
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
SCREENS = REPO / "screens"
STAGING = SCREENS / "_staging"
COLS, ROWS = 80, 24  # same as the app (commands/mod.rs)
STOP_KEY = b"\x1d"  # Ctrl-]

# Keys typed on these screens are never written anywhere (credentials).
SENSITIVE_MARKERS = ("Ej. 802999999", "password:", "Password:")
HIDDEN_KEYS = "<hidden: login input>"


# ---------------------------------------------------------------- record

def render(screen) -> str:
    lines = [line.rstrip() for line in screen.display]
    while lines and not lines[-1]:
        lines.pop()
    return "\n".join(lines)


def describe_keys(data: bytes) -> str:
    names = {
        b"\r": "<Enter>", b"\n": "<Enter>", b"\t": "<Tab>", b"\x7f": "<Backspace>",
        b"\x1bOP": "<PF1>", b"\x1bOQ": "<PF2>", b"\x1bOR": "<PF3>", b"\x1bOS": "<PF4>",
        b"\x1b[11~": "<PF1>", b"\x1b[12~": "<PF2>", b"\x1b[13~": "<PF3>", b"\x1b[14~": "<PF4>",
        b"\x1b[A": "<Up>", b"\x1b[B": "<Down>", b"\x1b[C": "<Right>", b"\x1b[D": "<Left>",
    }
    out, i = [], 0
    while i < len(data):
        for seq in sorted(names, key=len, reverse=True):
            if data.startswith(seq, i):
                out.append(names[seq])
                i += len(seq)
                break
        else:
            ch = data[i : i + 1]
            out.append(ch.decode("latin-1") if 32 <= data[i] < 127 else f"<0x{data[i]:02x}>")
            i += 1
    return "".join(out)


def is_echo(prev: str, new: str, keys: bytes) -> bool:
    """Typing into a field: one line changed and no Enter/escape key yet."""
    if b"\r" in keys or b"\n" in keys or b"\x1b" in keys:
        return False
    a, b = prev.split("\n"), new.split("\n")
    if len(a) != len(b):
        return False
    return sum(x != y for x, y in zip(a, b)) <= 1


def cmd_record(args) -> None:
    import pyte

    if not sys.stdin.isatty():
        sys.exit("record needs an interactive terminal")
    session = STAGING / datetime.now().strftime("%Y%m%d-%H%M%S")
    (session / "raw").mkdir(parents=True)
    flow: list[dict] = []

    screen = pyte.Screen(COLS, ROWS)
    stream = pyte.Stream(screen)
    # Same lossy UTF-8 decoding the app's vt100 pipeline does, so transcripts match what parsers see.
    decoder = codecs.getincrementaldecoder("utf-8")(errors="replace")

    pid, fd = pty.fork()
    if pid == 0:
        os.execvp(args.cmd[0], args.cmd)
    termios_winsize = struct.pack("HHHH", ROWS, COLS, 0, 0)
    import fcntl
    fcntl.ioctl(fd, termios.TIOCSWINSZ, termios_winsize)

    stdin = sys.stdin.fileno()
    saved_tty = termios.tcgetattr(stdin)
    tty.setraw(stdin)

    last_saved = ""  # text of the last recorded screen
    last_seen = ""  # latest settled text, including field echo
    keys = b""
    last_output = 0.0
    dirty = False

    def save(text: str) -> None:
        step = len(flow) + 1
        name = f"{step:03d}.txt"
        (session / "raw" / name).write_text(text, encoding="utf-8")
        parent = flow[-1] if flow else None
        hidden = parent is not None and any(m in last_saved for m in SENSITIVE_MARKERS)
        flow.append({
            "step": step,
            "file": name,
            "parent": parent["step"] if parent else None,
            "keys": HIDDEN_KEYS if hidden else describe_keys(keys),
            "trigger": "keys" if keys else "redraw",
            "at": datetime.now().isoformat(timespec="seconds"),
        })
        (session / "flow.json").write_text(json.dumps(flow, indent=2, ensure_ascii=False), encoding="utf-8")

    try:
        while True:
            ready, _, _ = select.select([stdin, fd], [], [], 0.1)
            if fd in ready:
                try:
                    data = os.read(fd, 65536)
                except OSError:
                    data = b""
                if not data:
                    break
                os.write(sys.stdout.fileno(), data)
                stream.feed(decoder.decode(data))
                last_output, dirty = time.monotonic(), True
            if stdin in ready:
                data = os.read(stdin, 1024)
                stop = STOP_KEY in data
                data = data.split(STOP_KEY)[0]
                if data:
                    os.write(fd, data)
                    keys += data
                if stop:
                    break
            if dirty and time.monotonic() - last_output >= args.idle:
                dirty = False
                text = render(screen)
                if not text.strip() or text == last_seen:
                    continue
                if flow and is_echo(last_seen, text, keys):
                    last_seen = text
                    continue
                save(text)
                last_saved = last_seen = text
                keys = b""
    finally:
        # The last screen (e.g. the logout banner) may not have settled before EOF.
        final = render(screen)
        if dirty and final.strip() and final != last_seen:
            save(final)
        termios.tcsetattr(stdin, termios.TCSADRAIN, saved_tty)
        try:
            os.kill(pid, signal.SIGHUP)
            os.waitpid(pid, 0)
        except (ProcessLookupError, ChildProcessError):
            pass

    rel = session.relative_to(REPO)
    print(f"\r\nRecorded {len(flow)} screens to {rel}/raw (unredacted, do not commit).")
    print(f"Next: pipx run scripts/record_screens.py redact {session.name}")


# ---------------------------------------------------------------- redact

WORD = re.compile(r"[A-Za-zÀ-ÿ�]+")
EMAIL = re.compile(r"[\w.+-]+@[\w-]+(?:\.[\w-]+)+")
# "(3)year-x" is how the curriculum screens print it.
STUDENT_ID = re.compile(r"\(\d{3}\)\s?\d{2}-\d{4}|\b\d{3}-\d{2}-\d{4}\b|\b\d{9}\b")
# The run of single-space-separated uppercase words right after an ID is the student's name.
NAME_AFTER_ID = re.compile(r"(?:\(\d{3}\)\s?\d{2}-\d{4}|\b\d{3}-\d{2}-\d{4}\b|\b\d{9}\b)\s+((?:[A-ZÀ-Þ\ufffd]+ ?)+)")
NAME_STOPWORDS = {"DE", "DEL", "LA", "LAS", "LOS", "Y"}
# ...and whatever follows the name after a wide gap is the student's program (degree).
PROGRAM_AFTER_NAME = re.compile(
    r"(?:\(\d{3}\)\s?\d{2}-\d{4}|\b\d{3}-\d{2}-\d{4}\b|\b\d{9}\b)\s+(?:[A-ZÀ-Þ\ufffd]+ ?)+\s{2,}([A-ZÀ-Þ\ufffd][A-ZÀ-Þ\ufffd .,-]*?)\s*$"
)
PROGRAMS = ["CIENCIAS DE COMPUTOS", "INGENIERIA CIVIL", "INGENIERIA QUIMICA", "BIOLOGIA", "MATEMATICAS",
            "ADMINISTRACION DE EMPRESAS", "QUIMICA", "INGENIERIA MECANICA", "PSICOLOGIA", "FISICA"]
# Faculty/department heading, letters spaced out: "***      I N G E N I E R I A     ***".
FACULTY = re.compile(r"(\*\*\*)(\s+)((?:[A-ZÀ-Þ] {1,3})+[A-ZÀ-Þ])(\s+)(\*\*\*)")
FACULTIES = ["CIENCIAS", "AGRICULTURA", "ADMINISTRACION", "HUMANIDADES", "INGENIERIA", "ARTES"]
# Program code: "[0509]", "[0509 3]", "0509-3" (program + year of study).
PROGRAM_CODE = re.compile(r"\[\d{4}(?: \d)?\]|\b\d{4}-\d\b")
# Curriculum rows: "INGL 3823  4  110   A   16  1er 24" (course, credits, section, grade, honor points, term).
GRADE_ROW = re.compile(r"(\b[A-Z]{4} \d{4}[A-Z]?\s+)(\d{1,2})(\s+)(\w{3})(\s+)(\S{1,2})(\s+)(\d+)(?=\s+\w{3} \d{2})")
GRADE_POINTS = {"A": 4, "B": 3, "C": 2, "D": 1, "F": 0}
# GPA / credit summaries (personal academic standing).
GPA = re.compile(r"\b\d\.\d{2}\b")
SUMMARY_LINE = re.compile(r"\d\.\d{2}\b|APROBADOS|FALTAN|MATRICULADOS")
COURSE = re.compile(r"\b([A-Z]{4})( ?)(\d{4})([A-Z]?)\b")
TIME = re.compile(r"\b(\d{1,2}):(\d{2})\b")
SECTION_AFTER_COURSE = re.compile(r"(\b[A-Z]{4} ?\d{4}[A-Z]?\s+)(\d{3})([A-Z]?)\b")
SECTION_LINE_START = re.compile(r"^(\s*)(\d{3})([A-Z]?)(?=\s)")

SUBJECTS = ["ADMI", "ANTR", "BIOL", "CIIC", "CONT", "ECON", "EDFI", "ESPA", "FILO", "FISI",
            "GEOL", "HIST", "INCI", "INEL", "INGE", "INGL", "INME", "INQU", "MATE", "PSIC", "QUIM", "SOCI"]
NAME_POOL = ["ANA", "LUIS", "RAMON", "IRIS", "DAVID", "MARIA", "JOSE", "ELENA", "CARLOS", "ROSA",
             "PEDRO", "SOFIA", "ORTIZ", "RIVERA", "TORRES", "VEGA", "CRUZ", "DIAZ", "REYES",
             "COLON", "SERRANO", "MORALES", "SANTIAGO", "FIGUEROA", "MELENDEZ", "NEGRON",
             "GONZALEZ", "RODRIGUEZ", "HERNANDEZ", "MARTINEZ", "VAZQUEZ", "QUINONES"]


MONTHS = {"ENE", "FEB", "MAR", "ABR", "MAY", "JUN", "JUL", "AGO", "SEP", "OCT", "NOV", "DIC"}
# Remote text on data rows that isn't personal: curriculum statuses ("APROB.- NIV.AV.") and
# elective placeholders ("PROF ****", "LIBR ****", "SOHU ****").
KNOWN_TEXT = {"APROB", "NIV", "AV", "MATRICULADO", "PROF", "LIBR", "SOHU", "IDIO", "CINA", "RECO"}
TOKEN = re.compile(r"[A-Za-z0-9]+")


def load_vocab() -> set[str]:
    """Words and alphanumeric tokens already known to be remote chrome (or already-fake data):
    committed transcripts + Rust sources, e.g. the remote's own "Ej. 802999999" / "QUIM3001L" examples.
    Only git-tracked files count, so freshly promoted (not yet reviewed) screens can't vouch for themselves."""
    import subprocess
    vocab = MONTHS | KNOWN_TEXT
    tracked = subprocess.run(
        ["git", "ls-files", "-z", "screens", "src-tauri/src"], cwd=REPO, capture_output=True, check=True
    ).stdout.decode().split("\0")
    sources = [REPO / f for f in tracked if f.endswith((".txt", ".rs"))]
    for p in sources:
        text = p.read_text(encoding="utf-8", errors="replace")
        vocab.update(w.upper() for w in WORD.findall(text))
        vocab.update(t.upper() for t in TOKEN.findall(text))
    return vocab


def match_case(word: str, like: str) -> str:
    if like.isupper():
        return word.upper()
    if like[:1].isupper():
        return word.capitalize()
    return word.lower()


class Redactor:
    def __init__(self, session: Path, vocab: set[str]):
        self.vocab = vocab
        self.map_path = session / "mapping.json"
        self.map: dict[str, str] = json.loads(self.map_path.read_text()) if self.map_path.exists() else {}
        self.rng = random.SystemRandom()
        self.manual = self._load_manual(session / "redactions.txt")
        self.minute_shift = int(self.map.get("__minute_shift__", self.rng.choice([5, 10, 15, 20, 25])))
        self.map["__minute_shift__"] = str(self.minute_shift)
        self.personal: set[str] = set()
        self.programs: set[str] = set()

    def collect_personal(self, raws: list[str]) -> None:
        """First pass over the whole session: the student's name (the words right after their ID),
        so it's replaced on every screen it appears on, in any order."""
        for raw in raws:
            for line in raw.split("\n"):
                for m in PROGRAM_AFTER_NAME.finditer(line):
                    self.programs.add(m.group(1).strip())
                for m in NAME_AFTER_ID.finditer(line):
                    self.personal.update(w for w in m.group(1).split() if len(w) >= 2 and w not in NAME_STOPWORDS)

    @staticmethod
    def _load_manual(path: Path) -> list[tuple[str, str]]:
        if not path.exists():
            path.write_text(
                "# One replacement per line:  REAL TEXT => FAKE TEXT\n"
                "# Applied before the automatic rules. Keep the same length to preserve columns.\n",
                encoding="utf-8",
            )
        pairs = []
        for line in path.read_text(encoding="utf-8").splitlines():
            if "=>" in line and not line.lstrip().startswith("#"):
                real, fake = (s.strip() for s in line.split("=>", 1))
                if real:
                    pairs.append((real, fake))
        return sorted(pairs, key=lambda p: -len(p[0]))

    def fake(self, kind: str, real: str, make) -> str:
        key = f"{kind}:{real}"
        if key not in self.map:
            self.map[key] = make()
        return self.map[key]

    def digits(self, n: int) -> str:
        return "".join(self.rng.choice(string.digits) for _ in range(n))

    def fake_word(self, real: str) -> str:
        def make():
            # Never reuse a fake, and never "replace" a name word with another real one.
            used = set(self.map.values()) | self.personal | {real.upper()}
            same = [w for w in NAME_POOL if len(w) == len(real) and w not in used]
            if same:
                return self.rng.choice(same)
            return "".join(self.rng.choice("BCDFGLMNPRSTV" if i % 2 == 0 else "AEIOU") for i in range(len(real)))
        return match_case(self.fake("word", real.upper(), make), real)

    def course(self, m: re.Match) -> str:
        if (m.group(1) + m.group(3) + m.group(4)) in self.vocab:
            return m.group(0)  # remote's own example, e.g. "Ej. QUIM3001L"
        subject = self.fake("subject", m.group(1), lambda: self.rng.choice(SUBJECTS))
        number = self.fake("course", m.group(1) + m.group(3), lambda: m.group(3)[0] + self.digits(3))
        return f"{subject}{m.group(2)}{number}{m.group(4)}"

    def email(self, m: re.Match) -> str:
        if all(t.upper() in self.vocab for t in TOKEN.findall(m.group(0))):
            return m.group(0)  # the shared, public estudiante@rumad.uprm.edu login
        return self.fake("email", m.group(0), lambda: "estudiante@example.edu")

    def student_id(self, m: re.Match) -> str:
        if re.sub(r"\D", "", m.group(0)) in self.vocab:
            return m.group(0)  # remote's own example, e.g. "Ej. 802999999"
        return self.fake("id", m.group(0), lambda: re.sub(r"\d", lambda _: self.rng.choice(string.digits), m.group(0)))

    def section(self, num: str) -> str:
        return self.fake("section", num, lambda: self.digits(3))

    def program(self, real: str) -> str:
        def make():
            options = [p for p in PROGRAMS if p != real and len(p) <= len(real)] or [p for p in PROGRAMS if p != real]
            return self.rng.choice(options)
        return self.fake("program", real, make)

    def faculty(self, m: re.Match) -> str:
        real = m.group(3).replace(" ", "")
        width = len(m.group(2)) + len(m.group(3)) + len(m.group(4))

        def make():
            fits = [f for f in FACULTIES if f != real and len(" ".join(f)) + 2 <= width]
            return self.rng.choice(fits or ["ARTES"])

        spaced = " ".join(self.fake("faculty", real, make))
        left = (width - len(spaced)) // 2
        return f"{m.group(1)}{' ' * left}{spaced}{' ' * (width - left - len(spaced))}{m.group(5)}"

    def scramble_digits(self, kind: str, real: str) -> str:
        return self.fake(kind, real, lambda: re.sub(r"\d", lambda _: self.rng.choice(string.digits), real))

    def grade_row(self, m: re.Match) -> str:
        credits, section, grade, points = m.group(2), m.group(4), m.group(6), m.group(8)
        section = self.scramble_digits("section", section)
        gap = m.group(7)
        if grade in GRADE_POINTS:
            # Keyed on the whole row, so the same course shows the same grade on every page.
            grade = self.fake("grade", m.group(0), lambda: self.rng.choice("AABBCCD"))
            new_points = str(int(credits) * GRADE_POINTS[grade])
            # Keep the row's width: a longer number eats into the padding before it.
            extra = len(new_points) - len(points)
            gap = gap[: max(1, len(gap) - extra)] if extra > 0 else gap + " " * -extra
            points = new_points
        return f"{m.group(1)}{credits}{m.group(3)}{section}{m.group(5)}{grade}{gap}{points}"

    def summary(self, line: str) -> str:
        line = GPA.sub(lambda _: f"{self.rng.choice('23')}.{self.digits(2)}", line)
        return re.sub(r"(?<![.\d])\d+(?![.\d])", lambda m: self.digits(len(m.group(0))), line)

    def shift_time(self, m: re.Match) -> str:
        minute = int(m.group(2))
        shifted = minute + self.minute_shift if minute + self.minute_shift < 60 else minute - self.minute_shift
        return f"{m.group(1)}:{shifted:02d}"

    def text(self, raw: str) -> tuple[str, list[str], list[str]]:
        """Returns (redacted, replacements made, unknown words left in place)."""
        changes: list[str] = []
        unknown: list[str] = []
        for real, fake in self.manual:
            if real in raw:
                raw = raw.replace(real, fake)
                changes.append(f"manual: {real!r} -> {fake!r}")
        out_lines = []
        for lineno, line in enumerate(raw.split("\n"), 1):
            original = line
            data_line = bool(
                any((m.group(1) + m.group(3) + m.group(4)) not in self.vocab for m in COURSE.finditer(line))
                or TIME.search(line)
            )
            line = EMAIL.sub(self.email, line)
            for real in sorted(self.programs, key=len, reverse=True):
                line = line.replace(real, self.program(real))
            line = FACULTY.sub(self.faculty, line)
            line = PROGRAM_CODE.sub(lambda m: self.scramble_digits("program-code", m.group(0)), line)
            line = STUDENT_ID.sub(self.student_id, line)
            line = GRADE_ROW.sub(self.grade_row, line)
            if SUMMARY_LINE.search(line):
                line = self.summary(line)
            if data_line:
                line = SECTION_AFTER_COURSE.sub(lambda m: m.group(1) + self.section(m.group(2)) + m.group(3), line)
                line = SECTION_LINE_START.sub(lambda m: m.group(1) + self.section(m.group(2)) + m.group(3), line)
            line = COURSE.sub(self.course, line)
            if data_line:
                line = TIME.sub(self.shift_time, line)

            def word(m: re.Match) -> str:
                w = m.group(0)
                if w.upper() in self.personal:
                    return self.fake_word(w)
                if len(w) < 2 or w.upper() in self.vocab or w.upper() in self.map.values():
                    return w
                if data_line:
                    return self.fake_word(w)
                unknown.append(f"line {lineno}: {w}")
                return w

            line = WORD.sub(word, line)
            if line != original:
                changes.append(f"line {lineno}: {original.strip()!r}\n        -> {line.strip()!r}")
            out_lines.append(line)
        return "\n".join(out_lines), changes, unknown

    def keys(self, keys: str) -> str:
        for real, fake in self.manual:
            keys = keys.replace(real, fake)
        return COURSE.sub(self.course, keys)

    def save(self) -> None:
        self.map_path.write_text(json.dumps(self.map, indent=2, ensure_ascii=False), encoding="utf-8")


def session_dir(name: str) -> Path:
    path = Path(name)
    path = path if path.is_absolute() or path.exists() else STAGING / name
    if not (path / "flow.json").exists():
        sys.exit(f"no recording at {path}")
    return path


def cmd_redact(args) -> None:
    session = session_dir(args.session)
    flow = json.loads((session / "flow.json").read_text(encoding="utf-8"))
    redactor = Redactor(session, load_vocab())
    out = session / "redacted"
    out.mkdir(exist_ok=True)
    redactor.collect_personal([(session / "raw" / e["file"]).read_text(encoding="utf-8") for e in flow])

    review = [f"# Review for {session.name}", "",
              "Check every redacted/ file by eye before promoting. Leaked data -> add a line to "
              "redactions.txt and re-run redact. This file contains real values: never commit it.", "",
              "Personal words found next to an ID and replaced on every screen: "
              + (", ".join(sorted(redactor.personal)) or "(none)"),
              "Programs replaced on every screen: " + (", ".join(sorted(redactor.programs)) or "(none)"), ""]
    for entry in flow:
        raw = (session / "raw" / entry["file"]).read_text(encoding="utf-8")
        text, changes, unknown = redactor.text(raw)
        (out / entry["file"]).write_text(text, encoding="utf-8")
        entry["keys"] = redactor.keys(entry["keys"])
        review.append(f"## {entry['file']}")
        review += [f"- {c}" for c in changes] or ["- no automatic replacements"]
        if unknown:
            review.append("- **unknown words left as-is (new remote text, or data to redact?):** "
                          + ", ".join(sorted(set(unknown), key=unknown.index)))
        review.append("")
    (out / "flow.json").write_text(json.dumps(flow, indent=2, ensure_ascii=False), encoding="utf-8")
    (session / "review.md").write_text("\n".join(review), encoding="utf-8")
    redactor.save()
    rel = session.relative_to(REPO)
    print(f"Redacted {len(flow)} screens into {rel}/redacted. Review {rel}/review.md, then:")
    print(f"  pipx run scripts/record_screens.py promote {session.name} <screens subdir> [--only ..] [--name N=slug]")


# ---------------------------------------------------------------- promote

def cmd_promote(args) -> None:
    session = session_dir(args.session)
    red = session / "redacted"
    if not (red / "flow.json").exists():
        sys.exit("run redact first")
    newest_input = max(p.stat().st_mtime for p in [*(session / "raw").iterdir(), session / "redactions.txt"])
    if newest_input > (red / "flow.json").stat().st_mtime:
        sys.exit("raw/ or redactions.txt changed since the last redact; re-run redact first")

    flow = json.loads((red / "flow.json").read_text(encoding="utf-8"))
    only = {int(s) for s in args.only.split(",")} if args.only else {e["step"] for e in flow}
    names = dict(n.split("=", 1) for n in args.name)
    dest = SCREENS / args.dir
    if STAGING == dest or STAGING in dest.parents:
        sys.exit("destination must be outside screens/_staging")
    dest.mkdir(parents=True, exist_ok=True)

    placed: dict[int, str] = {}
    for entry in flow:
        if entry["step"] not in only:
            continue
        step = entry["step"]
        target = dest / (names.get(str(step), f"{step:03d}") + ".txt")
        if target.exists() and not args.force:
            sys.exit(f"{target.relative_to(REPO)} exists (use --force)")
        target.write_text((red / entry["file"]).read_text(encoding="utf-8"), encoding="utf-8")
        placed[entry["step"]] = target.name

    rows = ["| Step | Screen | Parent | Keys |", "|---|---|---|---|"]
    for entry in flow:
        if entry["step"] not in placed:
            continue
        parent = entry["parent"]
        parent_cell = "-" if parent is None else placed.get(parent, f"step {parent} (not promoted)")
        keys = (entry["keys"] or "(redrew on its own)").replace("|", r"\|")
        rows.append(f"| {entry['step']} | `{placed[entry['step']]}` | {parent_cell} | `{keys}` |")
    flow_md = dest / "flow.md"
    existing = flow_md.read_text(encoding="utf-8") if flow_md.exists() else (
        "# Screen flow\n\nRecorded with `scripts/record_screens.py`. Parent = the screen the keys were "
        "typed on; Keys are what was sent (login input is never recorded).\n"
    )
    section = f"## Recording {session.name}\n\n" + "\n".join(rows) + "\n"
    # Re-promoting a session replaces its section rather than appending a duplicate.
    pattern = re.compile(rf"^## Recording {re.escape(session.name)}\n.*?(?=^## |\Z)", re.S | re.M)
    if pattern.search(existing):
        updated = pattern.sub(lambda _: section + "\n", existing).rstrip("\n") + "\n"
    else:
        updated = existing.rstrip("\n") + "\n\n" + section
    flow_md.write_text(updated, encoding="utf-8")
    print(f"Promoted {len(placed)} screens to {dest.relative_to(REPO)}/ and updated flow.md.")


def main() -> None:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="command", required=True)
    r = sub.add_parser("record", help="drive RUMAD over ssh and save every settled screen")
    r.add_argument("--idle", type=float, default=1.0, help="seconds of no output before a screen counts as settled")
    r.add_argument("--cmd", nargs="+", default=["ssh", "estudiante@rumad.uprm.edu"], help="command to run instead of ssh")
    r.set_defaults(func=cmd_record)
    d = sub.add_parser("redact", help="write redacted copies and a review report")
    d.add_argument("session")
    d.set_defaults(func=cmd_redact)
    m = sub.add_parser("promote", help="copy redacted screens into screens/DIR with a flow.md")
    m.add_argument("session")
    m.add_argument("dir", help="destination under screens/, e.g. menu_despliegue")
    m.add_argument("--only", help="comma-separated steps to promote (default: all)")
    m.add_argument("--name", action="append", default=[], help="STEP=filename (no .txt), repeatable")
    m.add_argument("--force", action="store_true", help="overwrite existing files")
    m.set_defaults(func=cmd_promote)
    args = p.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()
