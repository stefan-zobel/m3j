#!/usr/bin/env python3
# SPDX-License-Identifier: CC0-1.0
"""Run the example programs of the book with m3j and CM3, and check or
record their output.

Usage:
  run_examples.py [--cm3 [CM3]] [--java JAVA] [--jar JAR] [--record]
                  [-j N] [FILE ...]
  run_examples.py --extract DIR

Without FILE, all programs in book/examples are run: every module NAME.m3
that no configuration names as a unit of another program (see "units"
below).

Every program is compiled and run with m3j (JAR, by default m3j.jar of the
repository, started with JAVA: by default java of $JDK25 if it is set,
else java from the PATH) and, if --cm3 is given, built and run with CM3
(the program cm3, by default the one on the PATH; the C compiler that CM3
uses must be on the PATH too).  The standard output of the two must be the
same.  The output of a program, as the book shows it, is the standard
output of m3j followed by its standard error (empty unless the program
fails), with "\\n" as line end.  It is compared with the recorded output
NAME.out next to the program, or, with --record, written there.  The
recorded outputs are part of the book: the typeset text shows them, so the
book can be built without either implementation.

Compiling a program with m3j must not print anything: a warning is a
failure, unless the configuration expects it.

A program NAME.m3 may have these files next to it:
  NAME.in    standard input for the program;
  NAME.cfg   lines "key: value" (lines that begin with # are comments):
               run: IMPLS          the implementations to run the program
                                   with, of m3j and cm3 (default both); if
                                   one is left out, a line "reason:" says
                                   why
               reason: TEXT        why an implementation is left out
               units: FILES        the other units of the program next to
                                   it (interfaces and modules, with their
                                   extensions); they are compiled with the
                                   program and are not run on their own
               import: PACKAGES    the packages that CM3 imports (default
                                   libm3)
               args: ARGS          the arguments of the program (split at
                                   blanks)
               files: NAMES        files next to the program that it reads;
                                   they are copied into the directory it
                                   runs in
               expect: compile-error   the program must not compile; the
                                   output is the error messages of m3j
               expect: warnings    m3j compiles the program with warnings;
                                   the output is the warnings followed by
                                   the output of the program
               expect: runtime-error   the program must stop with an exit
                                   status other than 0 (a checked runtime
                                   error or an unhandled exception)
               expect: warnings runtime-error   both
               shown: program      with "expect: warnings", the output
                                   that the book shows leaves out the
                                   warnings

Every run happens in a new temporary directory that holds the program, its
units and its "files", so the messages name the files without a directory.

--extract DIR writes the listing of each unit (.i3, .m3, .ig, .mg) to DIR
(same relative path).  The listing is the whole unit, or, if the unit
contains lines "(* begin excerpt *)" and "(* end excerpt *)", only the
lines between them (several excerpts are separated by an empty line), with
the common indentation removed.  A named excerpt, between
"(* begin excerpt NAME *)" and "(* end excerpt *)", is written to a listing
of its own, NAME after the name of the unit (Calc.types.m3 for the excerpt
"types" of Calc.m3), which the text shows with the macro programpart
(preamble.tex); several excerpts with the same name are joined as above.
The marker lines never appear in a listing.
"""
import argparse, concurrent.futures, difflib, os, re, shutil, subprocess, sys, tempfile, threading

BOOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT = os.path.dirname(BOOK)
EXAMPLES = os.path.join(BOOK, "examples")
JAR = os.path.join(ROOT, "m3j.jar")
RUNTIME = os.path.join(ROOT, "m3j-runtime.jar")
AOT = os.path.join(ROOT, "m3j.aot")
TIMEOUT = 120

# Two builds of CM3 at the same time can mix up their objects when they
# link, so CM3 builds one program at a time.
CM3_LOCK = threading.Lock()
UNIT_EXTENSIONS = (".i3", ".m3", ".ig", ".mg")


def config(path):
    cfg = {}
    p = path[:-3] + ".cfg"
    if os.path.exists(p):
        for line in open(p, encoding="utf-8"):
            if ":" in line and not line.lstrip().startswith("#"):
                k, v = line.split(":", 1)
                cfg[k.strip()] = v.strip()
    return cfg


def units(path, cfg):
    return [os.path.join(os.path.dirname(path), n) for n in cfg.get("units", "").split()]


def all_examples():
    progs, others = [], set()
    for d, _, files in os.walk(EXAMPLES):
        for f in files:
            if f.endswith(".m3"):
                p = os.path.join(d, f)
                progs.append(p)
                others.update(units(p, config(p)))
    return sorted(p for p in progs if p not in others)


def stdin_of(path):
    p = path[:-3] + ".in"
    return open(p, "rb").read() if os.path.exists(p) else b""


def stage(path, cfg, sub=""):
    """A new temporary directory with the program, its units and its
    "files" (in its subdirectory sub, if given)."""
    d = tempfile.mkdtemp(prefix="book-run-")
    src = os.path.dirname(path)
    target = os.path.join(d, sub) if sub else d
    os.makedirs(target, exist_ok=True)
    names = [path] + units(path, cfg) + [os.path.join(src, f) for f in cfg.get("files", "").split()]
    for n in names:
        shutil.copy(n, target)
    return d, target


def clean(text, d):
    """The text with "\\n" as line end, without the line the JVM prints for
    JAVA_TOOL_OPTIONS and without the temporary directory."""
    text = text.replace("\r\n", "\n")
    text = "".join(l for l in text.splitlines(True) if not l.startswith("Picked up JAVA_TOOL_OPTIONS"))
    for prefix in (d + os.sep, d.replace(os.sep, "/") + "/"):
        text = text.replace(prefix, "")
    return text


class Run:
    """What one implementation did: whether it behaved as the configuration
    expects, the output for the book, the standard output alone, and a
    message if it did not behave."""

    def __init__(self, ok, shown, out, message=""):
        self.ok, self.shown, self.out, self.message = ok, shown, out, message


def judge(cfg, compiled, messages, rc, out, err):
    """messages: what compiling printed."""
    expect = set(cfg.get("expect", "").split())
    if "compile-error" in expect:
        if compiled:
            return Run(False, messages + out + err, out, "the program compiled")
        return Run(True, messages, "")
    if not compiled:
        return Run(False, messages, out, "the program does not compile")
    if "warnings" in expect:
        if not messages:
            return Run(False, out + err, out, "compiling gave no warning")
    elif messages:
        return Run(False, messages, out, "compiling printed messages")
    # The message of a runtime error begins with empty lines, which the
    # book does not show when nothing comes before them.
    if not out:
        err = err.lstrip("\n")
    shown = (messages if "warnings" in expect and cfg.get("shown") != "program" else "") + out + err
    if "runtime-error" in expect:
        if rc == 0:
            return Run(False, shown, out, "the program did not fail")
        return Run(True, shown, out)
    if rc != 0:
        return Run(False, shown, out, f"exit status {rc}")
    return Run(True, shown, out)


def java_cmd(opts, aot):
    cmd = [opts.java]
    if aot and os.path.exists(AOT) and opts.jar == JAR:
        cmd.append("-XX:AOTCache=" + AOT)
    return cmd


def run_m3j(path, cfg, opts):
    d, _ = stage(path, cfg)
    try:
        env = dict(os.environ, LC_ALL="C")
        names = [os.path.basename(path)] + [os.path.basename(u) for u in units(path, cfg)]
        # Generic units are not compiled by themselves; m3j finds them in
        # the directory of the program when an instance names them.
        names = [n for n in names if not n.endswith((".ig", ".mg"))]
        c = subprocess.run(java_cmd(opts, True) + ["-cp", opts.jar, "m3j.jvm.Compile"] + names + ["-d", "out"],
                           capture_output=True, cwd=d, timeout=TIMEOUT, env=env)
        messages = clean(c.stdout.decode("latin-1") + c.stderr.decode("latin-1"), d)
        if c.returncode != 0:
            return judge(cfg, False, messages, 1, "", "")
        runtime = RUNTIME if opts.jar == JAR and os.path.exists(RUNTIME) else opts.jar
        p = subprocess.run(java_cmd(opts, False) + ["-cp", runtime + os.pathsep + "out", "m3.Main"]
                           + cfg.get("args", "").split(),
                           input=stdin_of(path), capture_output=True, cwd=d, timeout=TIMEOUT, env=env)
        out, err = clean(p.stdout.decode("latin-1"), d), clean(p.stderr.decode("latin-1"), d)
        return judge(cfg, True, messages, p.returncode, out, err)
    finally:
        shutil.rmtree(d, ignore_errors=True)


def m3makefile(path, cfg):
    """The m3makefile of a program: its packages, its units, program prog."""
    lines = [f'import ("{p}")' for p in cfg.get("import", "libm3").split()]
    files = [os.path.basename(path)] + [os.path.basename(u) for u in units(path, cfg)]
    stems = {}
    for f in files:
        stem, ext = os.path.splitext(f)
        stems.setdefault(stem, set()).add(ext)
    for stem in sorted(stems):
        exts = stems[stem]
        if ".ig" in exts or ".mg" in exts:
            if ".ig" in exts:
                lines.append(f'generic_interface ("{stem}")')
            if ".mg" in exts:
                lines.append(f'generic_implementation ("{stem}")')
        elif exts == {".i3", ".m3"}:
            lines.append(f'module ("{stem}")')
        elif exts == {".i3"}:
            lines.append(f'interface ("{stem}")')
        else:
            lines.append(f'implementation ("{stem}")')
    lines.append('program ("prog")')
    return "\n".join(lines) + "\n"


def run_cm3(path, cfg, opts):
    d, src = stage(path, cfg, "src")
    try:
        with open(os.path.join(src, "m3makefile"), "w", newline="\n") as f:
            f.write(m3makefile(path, cfg))
        env = dict(os.environ, LC_ALL="C")
        with CM3_LOCK:
            c = subprocess.run([opts.cm3, "-build"], capture_output=True, cwd=src, timeout=TIMEOUT, env=env)
        log = c.stdout.decode("latin-1") + c.stderr.decode("latin-1")
        exe = None
        for sub in os.listdir(d):
            for name in ("prog", "prog.exe"):
                p = os.path.join(d, sub, name)
                if sub != "src" and os.path.isfile(p):
                    exe = p
        if c.returncode != 0 or exe is None:
            return judge(cfg, False, log, 1, "", "")
        p = subprocess.run([exe] + cfg.get("args", "").split(), input=stdin_of(path),
                           capture_output=True, cwd=src, timeout=TIMEOUT, env=env)
        out, err = clean(p.stdout.decode("latin-1"), src), clean(p.stderr.decode("latin-1"), src)
        # cm3 prints warnings while it builds, among its other messages;
        # only m3j's are checked
        return judge(dict(cfg, expect=cfg.get("expect", "").replace("warnings", "")), True, "",
                     p.returncode, out, err)
    finally:
        shutil.rmtree(d, ignore_errors=True)


def check(path, opts):
    """(status, report) for one program: status is "ok", "recorded",
    "skipped" or "FAIL"."""
    cfg = config(path)
    impls = cfg.get("run", "m3j cm3").split()
    name = os.path.relpath(path, EXAMPLES).replace(os.sep, "/")
    report = []
    m3j = run_m3j(path, cfg, opts) if "m3j" in impls else None
    if m3j is not None and not m3j.ok:
        return "FAIL", f"{name}: m3j: {m3j.message}\n{m3j.shown}"
    cm3 = None
    if "cm3" in impls:
        if opts.cm3:
            cm3 = run_cm3(path, cfg, opts)
            if not cm3.ok:
                return "FAIL", f"{name}: cm3: {cm3.message}\n{cm3.shown}"
        else:
            report.append("cm3 not given")
    if m3j is None and cm3 is None:
        return "skipped", f"{name}: no implementation to run it with"
    if m3j is not None and cm3 is not None and cfg.get("expect") != "compile-error" and m3j.out != cm3.out:
        diff = "".join(difflib.unified_diff(m3j.out.splitlines(True), cm3.out.splitlines(True), "m3j", "cm3"))
        return "FAIL", f"{name}: the outputs of m3j and cm3 differ\n{diff}"
    shown = (m3j or cm3).shown
    outfile = path[:-3] + ".out"
    if opts.record:
        with open(outfile, "w", encoding="latin-1", newline="\n") as f:
            f.write(shown)
        return "recorded", f"{name}: recorded" + (f" ({', '.join(report)})" if report else "")
    if not os.path.exists(outfile):
        return "FAIL", f"{name}: no recorded output {os.path.basename(outfile)} (use --record)"
    recorded = open(outfile, encoding="latin-1", newline="").read()
    if recorded != shown:
        diff = "".join(difflib.unified_diff(recorded.splitlines(True), shown.splitlines(True), "recorded", "now"))
        return "FAIL", f"{name}: the output differs from the recorded output\n{diff}"
    return "ok", f"{name}: ok" + (f" ({', '.join(report)})" if report else "")


MARK = re.compile(r"^\s*\(\*\s*(begin|end)\s+excerpt\b\s*(\S*?)\s*\*\)\s*$")


def dedent(lines):
    width = min((len(l) - len(l.lstrip(" ")) for l in lines if l.strip()), default=0)
    return [l[width:] if l.strip() else "\n" for l in lines]


def extract(outdir):
    for d, _, files in os.walk(EXAMPLES):
        for f in sorted(files):
            base, ext = os.path.splitext(f)
            if ext not in UNIT_EXTENSIONS:
                continue
            src = open(os.path.join(d, f), encoding="latin-1").read().splitlines(True)
            parts, current, inside = {}, None, False
            for line in src:
                m = MARK.match(line)
                if m and m.group(1) == "begin":
                    current, inside = m.group(2), True
                    parts.setdefault(current, []).append([])
                elif m:
                    inside = False
                elif inside:
                    parts[current][-1].append(line)
            target = os.path.join(outdir, os.path.relpath(d, EXAMPLES))
            os.makedirs(target, exist_ok=True)
            listings = {"": [[l for l in src if not MARK.match(l)]]}
            if "" in parts:
                listings[""] = parts[""]
            for k, v in parts.items():
                if k:
                    listings[k] = v
            for k, chunks in listings.items():
                text = "\n".join("".join(dedent(c)).rstrip("\n") + "\n" for c in chunks)
                name = base + ("." + k if k else "") + ext
                with open(os.path.join(target, name), "w", encoding="latin-1", newline="\n") as out:
                    out.write(text)


def main():
    jdk = os.environ.get("JDK25")
    default_java = os.path.join(jdk, "bin", "java") if jdk else "java"
    ap = argparse.ArgumentParser(description="Run the example programs of the book.")
    ap.add_argument("--cm3", nargs="?", const="cm3", help="build and run with CM3 too (the program cm3)")
    ap.add_argument("--java", default=default_java, help="the java program (JDK 25 or later)")
    ap.add_argument("--jar", default=JAR, help="m3j.jar")
    ap.add_argument("--record", action="store_true", help="write the outputs NAME.out")
    ap.add_argument("-j", type=int, default=2, help="programs run at the same time (default 2)")
    ap.add_argument("--extract", metavar="DIR", help="only write the listings to DIR")
    ap.add_argument("files", nargs="*")
    opts = ap.parse_args()
    # the messages of a C compiler may have characters the console lacks
    sys.stdout.reconfigure(errors="replace")
    if opts.extract:
        extract(opts.extract)
        return
    files = [os.path.abspath(f) for f in opts.files] or all_examples()
    counts = {}
    with concurrent.futures.ThreadPoolExecutor(max_workers=max(1, opts.j)) as pool:
        for status, report in pool.map(lambda f: check(f, opts), files):
            counts[status] = counts.get(status, 0) + 1
            print(report, flush=True)
    print(", ".join(f"{n} {s}" for s, n in sorted(counts.items())))
    sys.exit(1 if "FAIL" in counts else 0)


if __name__ == "__main__":
    main()
