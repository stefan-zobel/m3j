#!/usr/bin/env python3
# Copyright (c) 2026 the m3j authors.
# SPDX-License-Identifier: MIT
"""Test of the command line of the compiler (m3j.jvm.Compile): the usage
message, -version (the version of the file VERSION, from the manifest of
the jar), -run (compiles in memory and runs the program with the arguments
that follow), an option of the front end (-NoChecks), the exit status after
an error and for an UNSAFE module, the error for two opaque types revealed
as each other's supertype (in one unit, and in two), the restriction on WITH and a packed
element at an index known only at run time, the search for the module of an
interface in NAMEWin32.m3 by its EXPORTS, and in the modules of a source
package (-pkg) by their EXPORTS, without a warning for an interface of
variables alone, and with the module of the name of an interface the other
modules of its directory that export it too (not those of another
directory), the error for a procedure of an interface that the modules
do not implement, the checked runtime error of a call of a procedure whose
module is UNSAFE (with the warning about it), no warning about an
interface of the runtime whose procedures the program does not use (RT0,
which Pickle brings in), identifiers longer than 1025 characters, the
errors of types that differ only in the default of a field (not the
same type), constant expressions of type REAL folded in the precision
of REAL, the errors of bindings of Java classes, and Wr.EOL and the
constants made of it in a program compiled as on one system (m3j.os) and
run on both: their values are those of the system it runs on. The
programs are in tests/cli; the expected results are below, checked by
hand.

  python3 tools/cli_test.py [--java JAVA] [--jar JAR] [--keep] [--jvm-arg=ARG]...
"""

import argparse
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCES = ROOT / "tests" / "cli"

# name, directory below tests/cli, arguments of the compiler, exit status
# (None: not 0), stdout (None: not checked), a text that stderr must contain
# (None: stderr must be empty)
CASES = [
    ("usage", ".", [], 2, "", "usage: m3j.jvm.Compile"),
    ("version", ".", ["-version"], 0,
     "m3j version " + (ROOT / "VERSION").read_text(encoding="ascii").strip() + "\n", None),
    ("run", ".", ["Args.m3", "-run", "x", "y z", ""], 0, "3 [x] [y z] []\n", None),
    ("checks", ".", ["Checks.m3", "-run"], None, "",
     'value was out of range.\n***    file "Checks.m3", line 19'),
    ("nochecks", ".", ["-NoChecks", "Checks.m3", "-run"], 0, "s 8\nresult 0\n",
     '"Checks.m3", line 15: warning: function may not return a value'),
    ("error", ".", ["Bad.m3"], 1, None, '"Bad.m3", line 5'),
    ("reveal-cycle", ".", ["Reveal.m3"], 1, None,
     '"Reveal.m3", line 12: illegal recursive supertype (2.4.8)'),
    ("reveal-cycle-units", "reveal2", ["Main.m3", "One.i3", "One.m3", "Two.i3", "Two.m3"], 1, None,
     '.m3", line 5: illegal recursive supertype (2.4.8)'),
    ("unsafe", ".", ["Unsafe.m3"], 1, None, "UNSAFE modules are not supported"),
    ("packed-with", ".", ["PackedWith.m3"], 1, None,
     '"PackedWith.m3", line 12: CM3 restriction: WITH cannot bind a name to a packed element'),
    ("exports", "exports", ["Main.m3", "-run"], 0, "FooWin32 Bar\n", None),
    ("package", "package", ["-pkg", "pkg", "Main.m3", "-run"], 0, "Impl / 7\n", None),
    ("split", "split", ["-pkg", "pkg", "Main.m3", "-run"], 0, "A B\n", None),
    ("unimplemented", "unimplemented", ["Main.m3", "-run"], 1, "",
     "m3j: Shape.Perimeter: is exported, but not implemented"),
    ("unimplemented-unsafe-warning", "unimplemented-unsafe", ["-pkg", "pkg", "Main.m3", "-run"], None,
     "before\n", "m3j: warning: no module of interface Raw is compiled"),
    ("unimplemented-unsafe", "unimplemented-unsafe", ["-pkg", "pkg", "Main.m3", "-run"], None, "before\n",
     '***    file "Main.m3", line 11\n***    procedure Raw.Peek is not implemented\n***\n'),
    ("pickle-quiet", "pickle", ["Main.m3", "-run"], 0, "7\n", None),
    ("long-ident", ".", ["LongIdent.m3", "-run"], 0, "7\n", None),
    ("real-fold", ".", ["RealFold.m3", "-run"], 0,
     "float-float 5.503599547252736e15 5.503599547252736e15 same\n"
     "sum 9.007199254740992e15 9.007199254740992e15 same\n"
     "product 1.2100000381469727 1.2100000381469727 same\n"
     "quotient 0.3333333432674408 0.3333333432674408 same\n"
     "integer 9.007200328482816e15 9.007200328482816e15 same\n"
     "mod 63.9375 63.9375 same\n"
     "mod-large 0 0 same\n"
     "mod-longreal 0 0 same\n"
     "round 16777216 16777216\n", None),
    ("field-defaults", ".", ["FieldDefaults.m3", "-run"], 1, "",
     '"FieldDefaults.m3", line 27: Types are not assignable in assignment (2.3.1).\n'
     '"FieldDefaults.m3", line 28: Types are not assignable in assignment (2.3.1).\n'
     '"FieldDefaults.m3", line 29: Types are not assignable in assignment (2.3.1).\n'
     '"FieldDefaults.m3", line 30: Actual\'s type must equal VAR formal\'s (2.3.2):  (x)\n'
     '"FieldDefaults.m3", line 31: Types are not assignable in assignment (2.3.1).\n'
     '5 errors encountered\n'),
    ("packed-traced", ".", ["PackedTraced.m3", "-run"], 1, "",
     '"PackedTraced.m3", line 14: ' "CM3 restriction: 'BITS' cannot be applied to a type that is or contains a traced reference (2.2.5).\n"
     '"PackedTraced.m3", line 15: ' "CM3 restriction: 'BITS' cannot be applied to a type that is or contains a traced reference (2.2.5).\n"
     '"PackedTraced.m3", line 16: ' "CM3 restriction: 'BITS' cannot be applied to a type that is or contains a traced reference (2.2.5).\n"
     '"PackedTraced.m3", line 17: ' "CM3 restriction: 'BITS' cannot be applied to a type that is or contains a traced reference (2.2.5).\n"
     '"PackedTraced.m3", line 18: ' "CM3 restriction: 'BITS' cannot be applied to a type that is or contains a traced reference (2.2.5).\n"
     '5 errors encountered\n'),
    ("subarray-start", ".", ["SubarrayStart.m3", "-run"], 1, "",
     '"SubarrayStart.m3", line 20: ' "CM3 restriction: SUBARRAY of elements that are not byte-aligned must start at a whole byte (2.2.5).\n"
     '"SubarrayStart.m3", line 21: ' "CM3 restriction: SUBARRAY of elements that are not byte-aligned must start at a whole byte (2.2.5).\n"
     '"SubarrayStart.m3", line 22: ' "CM3 restriction: SUBARRAY of elements that are not byte-aligned must start at a whole byte (2.2.5).\n"
     '3 errors encountered\n'),
    ("java-class", "java/class", ["Main.m3"], 1, None, "line 1: Java class not found: no.such.Klass"),
    ("java-method", "java/method", ["Main.m3"], 1, None, "line 4: no public Java method java.lang.Math.nope"),
    ("java-ambiguous", "java/ambiguous", ["Main.m3"], 1, None,
     "line 6: ambiguous Java method java.lang.Math.max: give the descriptor, one of max(JJ)J, max(II)I"),
    ("java-mismatch", "java/mismatch", ["Main.m3"], 1, None,
     "line 4: no overload of Java method java.lang.Math.max fits this declaration"),
    ("java-callback", "java/callback", ["Main.m3"], 1, None,
     "line 6: no overload of Java method java.util.Collections.sort fits this declaration"),
    ("java-final", "java/final", ["Main.m3"], 1, None,
     '"Main.m3", line 6: cannot assign to the final Java field MAX_VALUE'),
    ("java-module", "java/module", ["Main.m3"], 1, None, '"Main.m3", line 3: External declarations only allowed in interfaces'),
    ("java-var", "java/var", ["Main.m3"], 1, None, "line 4: a parameter of a Java procedure is VAR or READONLY only if it is an array"),
    ("java-field", "java/field", ["Main.m3"], 1, None,
     "line 3: the type of Java field java.lang.Integer.MAX_VALUE is int: declare it as Java.Int"),
    ("java-abstract", "java/abstract", ["Main.m3"], 1, None,
     "line 5: Java class java.util.AbstractList is abstract"),
    ("java-value", "java/value", ["Main.m3", "-run"], 0, "", None),
    ("java-as-method", "java/method2", ["Main.m3", "-run"], 0, "", None),
    ("java-array-element", "java/array-element", ["Main.m3"], 1, None,
     "line 4: no overload of Java method java.util.Arrays.sort fits this declaration: a Java int[] is an ARRAY OF Java.Int"),
    ("java-array-nested", "java/array-nested", ["Main.m3"], 1, None,
     "line 4: no overload of Java method java.util.Arrays.deepToString fits this declaration"),
    ("java-sub-ctor", "java/sub-ctor", ["Main.m3"], 1, None,
     "line 5: Java class java.io.PrintStream has no constructor without parameters to extend it with"),
    ("java-sub-final", "java/sub-final", ["Main.m3"], 1, None,
     "line 5: Java class java.lang.Integer cannot be extended: it is final or sealed"),
    ("java-sub-sig", "java/sub-sig", ["Main.m3"], 1, None,
     "line 6: method run does not fit Java method of java.lang.Runnable: run()V"),
    ("java-sub-ambiguous", "java/sub-ambiguous", ["Main.m3"], 1, None,
     "line 6: method write fits more than one Java method of java.io.Writer"),
    ("java-sub-new", "java/sub-new", ["Main.m3"], 1, None,
     "line 10: NEW: Java method run()V of java.lang.Runnable is not implemented"),
    ("java-new-binding", "java/new-binding", ["Main.m3"], 1, None,
     "line 8: NEW of a Java type: call a constructor of the binding"),
    ("java-field-type", "java/field-type", ["Main.m3"], 1, None,
     "line 5: the type of Java field java.awt.Point.x is int: declare it as Java.Int"),
    ("java-field-missing", "java/field-missing", ["Main.m3"], 1, None,
     "line 5: no public Java field java.awt.Point.z"),
    ("java-field-method", "java/field-method", ["Main.m3"], 1, None,
     "line 5: the type of a Java binding lists fields only"),
    ("java-field-default", "java/field-default", ["Main.m3"], 1, None,
     "line 5: a field of a Java binding has no default value: x"),
    ("java-field-static", "java/field-static", ["Main.m3"], 1, None,
     "line 5: Java field java.lang.Integer.MAX_VALUE is static"),
]


def show_eol(eol):
    """The output of Eol.m3 for the separator of lines eol (shown as text)."""
    return (f"EOL [{eol}] LineSep [{eol}]\n"
            f"X [a{eol}b] Y [{eol}{eol}]\n"
            f"A [{eol}][z{eol}][plain] 3\n"
            f"default [{eol}] field [{eol}] RC [r{eol}]\n"
            "equal TRUE\n")


EOLS = {"POSIX": r"\n", "WIN32": r"\r\n"}


def eol(args, cwd):
    """Eol.m3 compiled as on one system and run on the other: the texts made
    of OSConfig.LineSep are those of the system it runs on. Returns the
    number of failures."""
    failed = 0
    for built, runs in (("WIN32", "POSIX"), ("POSIX", "WIN32")):
        out = cwd / ("eol-" + built)
        c = subprocess.run([args.java] + args.jvm_arg + ["-Dm3j.os=" + built, "-Xss64m", "-cp", args.jar,
                            "m3j.jvm.Compile", "Eol.m3", "-d", str(out)], cwd=cwd, capture_output=True)
        why = None
        if c.returncode != 0:
            why = "compiling: " + c.stderr.decode("latin-1").strip()[:300]
        else:
            for system in (built, runs):
                r = subprocess.run([args.java] + args.jvm_arg + ["-Dm3j.os=" + system, "-cp",
                                    args.jar + os.pathsep + str(out), "m3.Main"], cwd=cwd, capture_output=True)
                got = r.stdout.decode("latin-1")
                if r.returncode != 0 or got != show_eol(EOLS[system]):
                    why = f"run on {system}: exit {r.returncode}, {got!r} {r.stderr.decode('latin-1')[:300]!r}"
                    break
        if why:
            print(f"FAIL eol-{built}: {why}")
            failed += 1
        else:
            print(f"PASS eol-{built}")
    return failed


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--java")
    ap.add_argument("--jar", default=str(ROOT / "m3j.jar"))
    ap.add_argument("--keep", action="store_true")
    ap.add_argument("--jvm-arg", action="append", default=[],
                    help="an option for every JVM that the test starts (repeatable; --jvm-arg=-X...)")
    args = ap.parse_args()
    if not args.java:
        jdk = os.environ.get("JDK25")
        args.java = str(Path(jdk) / "bin" / "java") if jdk else "java"
    work = Path(tempfile.mkdtemp(prefix="m3j-cli-"))
    failed = 0
    try:
        shutil.copytree(SOURCES, work / "cli")
        for name, sub, cargs, status, out, err in CASES:
            c = subprocess.run([args.java] + args.jvm_arg + ["-Xss64m", "-cp", args.jar, "m3j.jvm.Compile"] + cargs,
                               cwd=work / "cli" / sub, capture_output=True)
            so = c.stdout.decode("latin-1").replace("\r\n", "\n")
            se = c.stderr.decode("latin-1").replace("\r\n", "\n")
            why = None
            if status is None and c.returncode == 0:
                why = "exit status 0, expected an error"
            elif status is not None and c.returncode != status:
                why = f"exit status {c.returncode}, expected {status}"
            elif out is not None and so != out:
                why = f"stdout {so!r}, expected {out!r}"
            elif err is None and se.strip():
                why = f"stderr {se.strip()[:300]!r}"
            elif err is not None and err not in se:
                why = f"stderr {se.strip()[:300]!r} lacks {err!r}"
            if why:
                print(f"FAIL {name}: {why}")
                failed += 1
            else:
                print(f"PASS {name}")
        failed += eol(args, work / "cli")
    finally:
        if args.keep:
            print("work directory:", work)
        else:
            shutil.rmtree(work, ignore_errors=True)
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
