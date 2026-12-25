# Programming in Modula-3

An introduction to the programming language Modula-3 for programmers who
know a language such as Java or C#. The book covers the whole safe language
and the parts of the library that programs use every day, so that it is all
one needs to program in Modula-3. It is dedicated to the public domain under
CC0 1.0.

## Building

The book is built on Linux (or WSL) with XeLaTeX (TeX Live, with the
KOMA-Script, listings and tcolorbox packages), latexmk, pandoc 3 and
Python 3:

```
./build.sh            # build/book.pdf and build/html/
./build.sh pdf        # build/book.pdf only
./build.sh html       # build/html/ only
./build.sh gray       # build/book-gray.pdf: all colors as gray
```

The PDF uses the fonts Latin Modern and DejaVu Sans Mono. `pagebreaks.tex`
keeps short listings and their outputs on one page and headings off the foot
of a page; only the PDF reads it.

## Examples

Every program in the book is a file in `examples/` and is run when the book
is checked; the outputs that the book shows are the recorded outputs
`examples/*/*.out`. Building the book does not run the programs.

```
python3 tools/run_examples.py --cm3            # check
python3 tools/run_examples.py --cm3 --record   # record
```

Each program runs with m3j (`../m3j.jar`, built with `build.sh` in the
repository; `JDK25` names the JDK, as for the tests of m3j) and, with
`--cm3`, with CM3, which must be on the PATH together with the C compiler
that it uses; the two must give the same output. `tools/run_examples.py
--help` and the comment at its top describe the options and the
configuration files `NAME.cfg`.

The test `tools/book_test.py` of m3j runs the examples with m3j and compares
them with the recorded outputs. It also checks that the word lists of the
listing style (`preamble.tex`) agree with the reserved words of the front end
and with the grammar of the extension for Visual Studio Code, and that the
appendix on the library (`chapters/appB.tex`) describes every procedure and
method of the interfaces it covers; when an interface of `lib` changes, the
appendix must follow.

## Conventions

- The book teaches Modula-3 as the Report (Cardelli et al., revised 1989,
  with the final revisions of *Systems Programming with Modula-3*) defines
  it, with the extensions of CM3 that both implementations accept
  (`LONGINT`, `WIDECHAR`), and as the two implementations accept it. It is
  complete for the safe language: everything needed to write Modula-3
  programs is in it. Unsafe modules and the GUI libraries are left out.
  There are no exercises.
- Every example is a complete program in `examples/`, checked as described
  above. Where only part of a program matters, the text shows an excerpt
  (`(* begin excerpt *)` / `(* end excerpt *)`), but the whole program is
  checked. Each new construct is shown in use, and each chapter has at least
  one example of realistic size (50 to 150 lines).
- Programs follow the style of the libraries of SRC and CM3: indentation by
  two, a blank before the parenthesis of a call, `END` in the column of the
  line that opens the construct, a semicolon after the last statement too.
- US English. Terms are introduced with `\term{...}`, which puts them in
  the index. Other index entries follow the heading of the section that
  explains the subject; code is indexed as `\index{name@\texttt{name}}`,
  procedures of interfaces as subentries of their interface.
- Boxes: `pitfall` for mistakes that are easy to make, if possible with a
  program that shows the wrong behavior or the error message; `comparison`
  for comparisons with other languages (Java, C#, C, C++, Python, Go, Rust)
  where they help to understand Modula-3, not as a survey; `implnote` where
  the implementations differ from each other or from the Report.
- History only with a source: the Report (its introduction and
  acknowledgments), *Systems Programming with Modula-3*, the documentation
  of CM3. The terms of the Report are given where they differ from the
  terms of the book.
- Chapter labels begin with `ch-`, appendix labels with `app-` (the HTML
  version letters the appendices by their labels).

`notes.md` collects differences between the implementations and the Report
found while writing.
