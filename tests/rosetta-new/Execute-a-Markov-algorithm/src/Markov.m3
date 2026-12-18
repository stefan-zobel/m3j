(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Execute a Markov algorithm:
   https://rosettacode.org/wiki/Execute_a_Markov_algorithm *)

MODULE Markov EXPORTS Main;

IMPORT IO, Fmt, Text, RefSeq;

(* A rule is "pattern -> replacement"; a replacement that begins with "."
   ends the algorithm after it is applied. Lines that begin with '#' are
   comments. In every step the first rule whose pattern occurs in the text
   replaces the leftmost occurrence, and the search starts again with the
   first rule; the algorithm stops when no rule applies or after a
   terminating rule. *)

TYPE Rule = REF RECORD pattern, replacement: TEXT; terminating: BOOLEAN END;

PROCEDURE Parse (READONLY lines: ARRAY OF TEXT): RefSeq.T =
  VAR rules := NEW (RefSeq.T).init (); arrow: INTEGER; l, rep: TEXT;
  BEGIN
    FOR i := 0 TO LAST (lines) DO
      l := lines[i];
      IF Text.Length (l) > 0 AND Text.GetChar (l, 0) # '#' THEN
        arrow := Find (l, " -> ");
        IF arrow >= 0 THEN
          rep := Text.Sub (l, arrow + 4);
          IF Text.Length (rep) > 0 AND Text.GetChar (rep, 0) = '.' THEN
            rules.addhi (NEW (Rule, pattern := Text.Sub (l, 0, arrow),
                              replacement := Text.Sub (rep, 1), terminating := TRUE))
          ELSE
            rules.addhi (NEW (Rule, pattern := Text.Sub (l, 0, arrow),
                              replacement := rep, terminating := FALSE))
          END
        ELSIF Text.Length (l) >= 3 AND Text.Equal (Text.Sub (l, Text.Length (l) - 3), " ->") THEN
          (* an empty replacement *)
          rules.addhi (NEW (Rule, pattern := Text.Sub (l, 0, Text.Length (l) - 3),
                            replacement := "", terminating := FALSE))
        END
      END
    END;
    RETURN rules
  END Parse;

PROCEDURE Find (s, p: TEXT): INTEGER =
  VAR n := Text.Length (s); m := Text.Length (p); j: INTEGER;
  BEGIN
    FOR i := 0 TO n - m DO
      j := 0;
      WHILE j < m AND Text.GetChar (s, i + j) = Text.GetChar (p, j) DO INC (j) END;
      IF j = m THEN RETURN i END
    END;
    RETURN -1
  END Find;

PROCEDURE Run (rules: RefSeq.T; s: TEXT; VAR steps: CARDINAL): TEXT =
  VAR r: Rule; at: INTEGER; applied: BOOLEAN;
  BEGIN
    steps := 0;
    REPEAT
      applied := FALSE;
      FOR i := 0 TO rules.size () - 1 DO
        r := rules.get (i);
        at := Find (s, r.pattern);
        IF at >= 0 THEN
          s := Text.Sub (s, 0, at) & r.replacement & Text.Sub (s, at + Text.Length (r.pattern));
          INC (steps);
          IF r.terminating THEN RETURN s END;
          applied := TRUE;
          EXIT
        END
      END
    UNTIL NOT applied;
    RETURN s
  END Run;

PROCEDURE Test (n: CARDINAL; READONLY lines: ARRAY OF TEXT; input: TEXT) =
  VAR steps: CARDINAL; rules := Parse (lines); out := Run (rules, input, steps);
  BEGIN
    IO.Put ("Ruleset " & Fmt.Int (n) & " (" & Fmt.Int (rules.size ()) & " rules):\n  "
              & input & "\n  " & out & "\n  (" & Fmt.Int (steps) & " steps)\n")
  END Test;

BEGIN
  Test (1, ARRAY OF TEXT {
    "# This rules file is extracted from Wikipedia:",
    "# http://en.wikipedia.org/wiki/Markov_Algorithm",
    "A -> apple", "B -> bag", "S -> shop", "T -> the", "the shop -> my brother",
    "a never used -> .terminating rule"},
    "I bought a B of As from T S.");
  Test (2, ARRAY OF TEXT {
    "# Slightly modified from the rules on Wikipedia",
    "A -> apple", "B -> bag", "S -> .shop", "T -> the", "the shop -> my brother",
    "a never used -> .terminating rule"},
    "I bought a B of As from T S.");
  Test (3, ARRAY OF TEXT {
    "# BNF Syntax testing rules",
    "A -> apple", "WWWW -> with", "Bgage -> ->.*", "B -> bag", "->.* -> money",
    "W -> WW", "S -> .shop", "T -> the", "the shop -> my brother",
    "a never used -> .terminating rule"},
    "I bought a B of As W my Bgage from T S.");
  Test (4, ARRAY OF TEXT {
    "### Unary Multiplication Engine, for testing Markov Algorithm implementations",
    "# Unary addition engine",
    "_+1 -> _1+", "1+1 -> 11+",
    "# Pass for converting from the splitting of multiplication into ordinary",
    "# addition",
    "1! -> !1", ",! -> !+", "_! -> _",
    "# Unary multiplication by duplicating left side, right side times",
    "1*1 -> x,@y", "1x -> xX", "X, -> 1,1", "X1 -> 1X", "_x -> _X", ",x -> ,X",
    "y1 -> 1y", "y_ -> _",
    "# Next phase of applying",
    "1@1 -> x,@y", "1@_ -> @_", ",@_ -> !_", "++ -> +",
    "# Termination cleanup for addition",
    "_1 -> 1", "1+_ -> 1", "_+_ ->"},
    "_1111*11111_");
  Test (5, ARRAY OF TEXT {
    "# Turing machine: three-state busy beaver",
    "#",
    "# state A, symbol 0 => write 1, move right, new state B",
    "A0 -> 1B",
    "# state A, symbol 1 => write 1, move left, new state C",
    "0A1 -> C01", "1A1 -> C11",
    "# state B, symbol 0 => write 1, move left, new state A",
    "0B0 -> A01", "1B0 -> A11",
    "# state B, symbol 1 => write 1, move right, new state B",
    "B1 -> 1B",
    "# state C, symbol 0 => write 1, move left, new state B",
    "0C0 -> B01", "1C0 -> B11",
    "# state C, symbol 1 => write 1, move left, halt",
    "0C1 -> H01", "1C1 -> H11"},
    "000000A000000")
END Markov.
