#!/usr/bin/env python3
# Copyright (c) 2026 the m3j authors.
# SPDX-License-Identifier: MIT
"""Tests of the book (book/): that it agrees with m3j.

  python3 tools/book_test.py [words] [library] [examples [FILE...]]

words checks the word lists of the listing style of the book
(book/preamble.tex: class 1 the reserved words and TRUE, FALSE and NIL,
class 2 the predeclared types, class 3 the predeclared procedures) against
the reserved words and reserved identifiers of the front end
(src/main/java/m3j/front/Token.java) and the TextMate grammar of the
extension for Visual Studio Code. library checks that the appendix on the
library (book/chapters/appB.tex) names, in the section of each interface,
every procedure and method that the interface in lib/ declares, and that
it has a section for each interface of the list LIBRARY. examples compiles
and runs the example programs of the book with m3j and compares their
output with the recorded output (book/tools/run_examples.py, without CM3).
Without an argument it does all three. Needs the jars of build.sh and JDK 25 ($JDK25, else java from
the PATH).
"""

import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BOOK = ROOT / "book"


def preamble_words():
    text = (BOOK / "preamble.tex").read_text(encoding="utf-8")
    classes = {}
    for k in ("1", "2", "3"):
        m = re.search(r"morekeywords=\[" + k + r"\]\{([^}]*)\}", text)
        classes[k] = set(re.findall(r"[A-Za-z_]+", m.group(1)))
    return classes


def token_words():
    text = (ROOT / "src/main/java/m3j/front/Token.java").read_text(encoding="utf-8")
    keywords = re.search(r'"AND", "ANY".*?"WHILE", "WITH"', text, re.S).group(0)
    reserved = re.search(r"String\[\] Reserved = \{(.*?)\};", text, re.S).group(1)
    return set(re.findall(r'"([A-Z]+)"', keywords)), set(re.findall(r'"([A-Z]+)"', reserved))


def grammar_words():
    g = json.loads((ROOT / "tools/langserver/vscode/syntaxes/modula3.tmLanguage.json").read_text(encoding="utf-8"))
    repo = g["repository"]

    def words(match):
        return set(re.search(r"\\b\((.*)\)\\b", match).group(1).split("|"))

    keywords = set()
    for p in repo["keyword"]["patterns"]:
        keywords |= words(p["match"])
    return keywords, words(repo["constant"]["match"]), words(repo["type"]["match"]), words(repo["builtin"]["match"])


def check(name, got, want, errors):
    if got != want:
        errors.append(f"{name}: missing {sorted(want - got)}, extra {sorted(got - want)}")


def words():
    c = preamble_words()
    keywords, reserved = token_words()
    g_keywords, g_constants, g_types, g_builtins = grammar_words()
    constants = {"TRUE", "FALSE", "NIL"}
    errors = []
    check("class 1 against the front end", c["1"], keywords | constants, errors)
    check("classes 2 and 3 against the front end", c["2"] | c["3"], reserved - constants, errors)
    check("class 1 against the grammar", c["1"], g_keywords | g_constants, errors)
    check("class 2 against the grammar", c["2"], g_types, errors)
    check("class 3 against the grammar", c["3"], g_builtins, errors)
    for e in errors:
        print("FAIL words: " + e, flush=True)
    if not errors:
        print("PASS words", flush=True)
    return not errors


# The interfaces that the appendix on the library describes, with their
# files in lib/; for an instance of a generic interface, the generic one.
LIBRARY = {
    "Text": "m3core/src/text/Text.i3",
    "Fmt": "libm3/src/fmtlex/Fmt.i3",
    "Scan": "libm3/src/fmtlex/Scan.i3",
    "ASCII": "m3core/src/types/ASCII.i3",
    "Word": "m3core/src/word/GenWord.ig",
    "Real": "m3core/src/float/IEEE/Real.i3",
    "RealFloat": "m3core/src/float/Common/Float.ig",
    "FloatMode": "m3core/src/float/IEEE-default/FloatMode.i3",
    "Math": "libm3/src/arith/WIN32/Math.i3",
    "IO": "libm3/src/rw/IO.i3",
    "Rd": "libm3/src/rw/Rd.i3",
    "Wr": "libm3/src/rw/Wr.i3",
    "Stdio": "libm3/src/rw/Stdio.i3",
    "FileRd": "libm3/src/rw/FileRd.i3",
    "FileWr": "libm3/src/rw/FileWr.i3",
    "TextRd": "libm3/src/rw/TextRd.i3",
    "TextWr": "libm3/src/rw/TextWr.i3",
    "Lex": "libm3/src/fmtlex/Lex.i3",
    "Table": "libm3/src/table/Table.ig",
    "SortedTable": "libm3/src/sortedtable/SortedTable.ig",
    "Sequence": "libm3/src/sequence/Sequence.ig",
    "List": "libm3/src/list/List.ig",
    "ArraySort": "libm3/src/sort/ArraySort.ig",
    "Thread": "m3core/src/thread/Common/Thread.i3",
    "Params": "libm3/src/params/Params.i3",
    "Env": "libm3/src/params/Env.i3",
    "Process": "libm3/src/os/Common/Process.i3",
    "Pathname": "libm3/src/os/Common/Pathname.i3",
    "FS": "libm3/src/os/Common/FS.i3",
    "OSError": "libm3/src/os/Common/OSError.i3",
    "Time": "m3core/src/time/Common/Time.i3",
    "Date": "m3core/src/time/Common/Date.i3",
    "FmtTime": "m3core/src/time/Common/FmtTime.i3",
    "Random": "libm3/src/random/Common/Random.i3",
    "Atom": "libm3/src/atom/Atom.i3",
    "Pickle": "libm3/src/pickle/ver1/Pickle.i3",
    "Regexp": "regexp/src/Regexp.i3",
    "JsonWriter": "json/src/JsonWriter.i3",
    "JsonReader": "json/src/JsonReader.i3",
    "Digest": "crypto/src/Digest.i3",
    "Hex": "encoding/src/Hex.i3",
    "Base64": "encoding/src/Base64.i3",
    "Utf8": "encoding/src/Utf8.i3",
}


def without_comments(text):
    """text without its comments, which nest, and its pragmas."""
    out, depth, i = [], 0, 0
    while i < len(text):
        if text.startswith("(*", i):
            depth, i = depth + 1, i + 2
        elif depth and text.startswith("*)", i):
            depth, i = depth - 1, i + 2
        elif depth:
            i += 1
        elif text.startswith("<*", i):
            i = text.index("*>", i) + 2
        else:
            out.append(text[i])
            i += 1
    return "".join(out)


def declared_names(path):
    """The procedures and methods that an interface declares."""
    text = without_comments(path.read_text(encoding="latin-1"))
    names = set(re.findall(r"\bPROCEDURE\s+(\w+)\s*\(", text))
    for body in re.findall(r"\bMETHODS\b(.*?)\bEND\b", text, re.S):
        body = body.split("OVERRIDES")[0]
        names |= set(re.findall(r"(?:^|;)\s*(\w+)\s*\(", body))
    return names


def library():
    text = (BOOK / "chapters" / "appB.tex").read_text(encoding="utf-8")
    parts = re.split(r"\\subsection\{(\w+)\}", text)
    sections = dict(zip(parts[1::2], parts[2::2]))
    errors = []
    for name in sorted(set(sections) - set(LIBRARY)):
        errors.append(f"{name}: a section for an interface that LIBRARY does not list")
    for name, rel in LIBRARY.items():
        if name not in sections:
            errors.append(f"{name}: no section")
            continue
        missing = sorted(n for n in declared_names(ROOT / "lib" / rel)
                         if not re.search(r"\b" + n + r"\b", sections[name]))
        if missing:
            errors.append(f"{name}: not described: {', '.join(missing)}")
    for e in errors:
        print("FAIL library: " + e, flush=True)
    if not errors:
        print(f"PASS library ({len(LIBRARY)} interfaces)", flush=True)
    return not errors


def examples(files):
    r = subprocess.run([sys.executable, str(BOOK / "tools" / "run_examples.py")] + files)
    print(("PASS" if r.returncode == 0 else "FAIL") + " examples")
    return r.returncode == 0


def main():
    args = sys.argv[1:]
    head = args[:args.index("examples")] if "examples" in args else args
    if any(a not in ("words", "library") for a in head):
        print(__doc__)
        sys.exit(2)
    files = args[args.index("examples") + 1:] if "examples" in args else []
    ok = True
    if not args or "words" in head:
        ok = words() and ok
    if not args or "library" in head:
        ok = library() and ok
    if not args or "examples" in args:
        ok = examples(files) and ok
    sys.exit(0 if ok else 1)

if __name__ == "__main__":
    main()
