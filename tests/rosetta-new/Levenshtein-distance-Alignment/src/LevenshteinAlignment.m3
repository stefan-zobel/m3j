(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Levenshtein distance/Alignment:
   https://rosettacode.org/wiki/Levenshtein_distance/Alignment *)

MODULE LevenshteinAlignment EXPORTS Main;

IMPORT IO, Fmt, Text;

(* The table of edit distances is filled as for the Levenshtein distance;
   walking back from its corner gives an alignment: a diagonal step is a
   match or a substitution, the other steps put a '-' into one of the two
   texts. Of equal choices the diagonal is preferred, then a gap in the
   first text. *)

PROCEDURE Align (a, b: TEXT; VAR x, y: TEXT): CARDINAL =
  VAR
    n := Text.Length (a);
    m := Text.Length (b);
    d := NEW (REF ARRAY OF ARRAY OF CARDINAL, n + 1, m + 1);
    ra := NEW (REF ARRAY OF CHAR, n + m);
    rb := NEW (REF ARRAY OF CHAR, n + m);
    i := n;
    j := m;
    k := n + m;
    cost: CARDINAL;
  BEGIN
    FOR p := 0 TO n DO d[p, 0] := p END;
    FOR q := 0 TO m DO d[0, q] := q END;
    FOR p := 1 TO n DO
      FOR q := 1 TO m DO
        IF Text.GetChar (a, p - 1) = Text.GetChar (b, q - 1) THEN cost := 0 ELSE cost := 1 END;
        d[p, q] := MIN (d[p - 1, q - 1] + cost, MIN (d[p - 1, q] + 1, d[p, q - 1] + 1))
      END
    END;
    WHILE i > 0 OR j > 0 DO
      DEC (k);
      IF i > 0 AND j > 0 THEN
        IF Text.GetChar (a, i - 1) = Text.GetChar (b, j - 1) THEN cost := 0 ELSE cost := 1 END
      END;
      IF i > 0 AND j > 0 AND d[i, j] = d[i - 1, j - 1] + cost THEN
        ra[k] := Text.GetChar (a, i - 1);
        rb[k] := Text.GetChar (b, j - 1);
        DEC (i);
        DEC (j)
      ELSIF j > 0 AND d[i, j] = d[i, j - 1] + 1 THEN
        ra[k] := '-';
        rb[k] := Text.GetChar (b, j - 1);
        DEC (j)
      ELSE
        ra[k] := Text.GetChar (a, i - 1);
        rb[k] := '-';
        DEC (i)
      END
    END;
    x := Text.FromChars (SUBARRAY (ra^, k, n + m - k));
    y := Text.FromChars (SUBARRAY (rb^, k, n + m - k));
    RETURN d[n, m]
  END Align;

PROCEDURE Show (a, b: TEXT) =
  VAR x, y: TEXT; d := Align (a, b, x, y); marks := "";
  BEGIN
    FOR i := 0 TO Text.Length (x) - 1 DO
      IF Text.GetChar (x, i) = Text.GetChar (y, i) THEN marks := marks & " "
      ELSE marks := marks & "^"
      END
    END;
    (* no spaces at the end of the line of marks *)
    WHILE Text.Length (marks) > 0
          AND Text.GetChar (marks, Text.Length (marks) - 1) = ' ' DO
      marks := Text.Sub (marks, 0, Text.Length (marks) - 1)
    END;
    IO.Put ("\"" & a & "\" -> \"" & b & "\": distance " & Fmt.Int (d) & "\n");
    IO.Put ("  " & x & "\n  " & y & "\n  " & marks & "\n")
  END Show;

BEGIN
  Show ("place", "palace");
  Show ("rosettacode", "raisethysword");
  Show ("kitten", "sitting");
  Show ("intention", "execution");
  Show ("", "abc")
END LevenshteinAlignment.
