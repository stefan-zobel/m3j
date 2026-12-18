(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Boyer-Moore string search:
   https://rosettacode.org/wiki/Boyer-Moore_string_search *)

MODULE BoyerMoore EXPORTS Main;

IMPORT IO, Fmt, Text;

(* The pattern is compared from its end; on a mismatch it is shifted by
   the greater of the bad character rule (to the last occurrence of the
   mismatched character in the pattern) and the good suffix rule (to the
   next occurrence of the part that matched, or of its longest suffix that
   is a prefix of the pattern). All matches are found; the comparisons are
   counted against those of the naive search. *)

TYPE
  Searcher = RECORD
    p: TEXT;
    m: CARDINAL;
    last: ARRAY CHAR OF INTEGER;           (* last place of a character, or -1 *)
    good: REF ARRAY OF CARDINAL;           (* shift after a mismatch at j *)
  END;

PROCEDURE Prepare (p: TEXT): Searcher =
  VAR
    s: Searcher;
    m := Text.Length (p);
    suff := NEW (REF ARRAY OF INTEGER, m);
    f, g, j: INTEGER;
  BEGIN
    s.p := p;
    s.m := m;
    FOR c := FIRST (CHAR) TO LAST (CHAR) DO s.last[c] := -1 END;
    FOR i := 0 TO m - 1 DO s.last[Text.GetChar (p, i)] := i END;

    (* suff[i]: the length of the longest common suffix of p[0 .. i] and p *)
    suff[m - 1] := m;
    g := m - 1;
    f := 0;
    FOR i := m - 2 TO 0 BY -1 DO
      IF i > g AND suff[i + m - 1 - f] < i - g THEN
        suff[i] := suff[i + m - 1 - f]
      ELSE
        IF i < g THEN g := i END;
        f := i;
        WHILE g >= 0 AND Text.GetChar (p, g) = Text.GetChar (p, g + m - 1 - f) DO DEC (g) END;
        suff[i] := f - g
      END
    END;

    s.good := NEW (REF ARRAY OF CARDINAL, m);
    FOR i := 0 TO m - 1 DO s.good[i] := m END;
    j := 0;
    FOR i := m - 1 TO 0 BY -1 DO
      IF suff[i] = i + 1 THEN
        WHILE j < m - 1 - i DO
          IF s.good[j] = m THEN s.good[j] := m - 1 - i END;
          INC (j)
        END
      END
    END;
    FOR i := 0 TO m - 2 DO s.good[m - 1 - suff[i]] := m - 1 - i END;
    RETURN s
  END Prepare;

PROCEDURE Search (READONLY s: Searcher; text: TEXT; VAR comparisons: CARDINAL): TEXT =
  VAR n := Text.Length (text); i := 0; j: INTEGER; found := ""; c: CHAR;
  BEGIN
    comparisons := 0;
    WHILE i <= n - s.m DO
      j := s.m - 1;
      LOOP
        IF j < 0 THEN EXIT END;
        INC (comparisons);
        IF Text.GetChar (s.p, j) # Text.GetChar (text, i + j) THEN EXIT END;
        DEC (j)
      END;
      IF j < 0 THEN
        found := found & " " & Fmt.Int (i);
        INC (i, s.good[0])
      ELSE
        c := Text.GetChar (text, i + j);
        INC (i, MAX (s.good[j], j - s.last[c]))
      END
    END;
    RETURN found
  END Search;

PROCEDURE Naive (p, text: TEXT; VAR comparisons: CARDINAL): TEXT =
  VAR found := ""; j: INTEGER;
  BEGIN
    comparisons := 0;
    FOR i := 0 TO Text.Length (text) - Text.Length (p) DO
      j := 0;
      LOOP
        IF j = Text.Length (p) THEN found := found & " " & Fmt.Int (i); EXIT END;
        INC (comparisons);
        IF Text.GetChar (p, j) # Text.GetChar (text, i + j) THEN EXIT END;
        INC (j)
      END
    END;
    RETURN found
  END Naive;

PROCEDURE Show (pattern, text: TEXT) =
  VAR c1, c2: CARDINAL; a := Search (Prepare (pattern), text, c1); b := Naive (pattern, text, c2);
  BEGIN
    IF Text.Length (a) = 0 THEN a := " none" END;
    IO.Put ("\"" & pattern & "\" found at:" & a & "\n  " & Fmt.Int (c1)
              & " comparisons (naive search: " & Fmt.Int (c2) & ")");
    IF Text.Length (b) = 0 THEN b := " none" END;
    IF NOT Text.Equal (a, b) THEN IO.Put (" but the naive search found" & b) END;
    IO.Put ("\n")
  END Show;

CONST
  Knuth = "InhisbookseriesTheArtofComputerProgrammingpublishedbyAddisonWesley"
            & "DKnuthusesanimaginarycomputertheMIXanditsassociatedmachinecodeand"
            & "assemblylanguagestoillustratetheconceptsandalgorithmsastheyarepresented";

BEGIN
  Show ("GCAGAGAG", "GCATCGCAGAGAGTATACAGTACGGCAGAGAGAGTACG");
  Show ("AAAA", "AAAAAAAAAA");
  Show ("put", Knuth);
  Show ("and", Knuth);
  Show ("alfalfa", "Among the alfalfa and alfalfalfa: alfalfa");
  Show ("needle", "haystack")
END BoyerMoore.
