(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Smith-Waterman algorithm:
   https://rosettacode.org/wiki/Smith%E2%80%93Waterman_algorithm *)

MODULE SmithWaterman EXPORTS Main;

IMPORT IO, Fmt, Text;

(* The best local alignment of two sequences: H[i, j] is the best score of
   an alignment that ends at a[i-1] and b[j-1], never less than 0; the
   traceback starts at the greatest score and stops at a 0. A match scores
   +3, a mismatch -3, a gap -2 (a linear gap penalty). *)

CONST
  Match = 3;
  Mismatch = -3;
  Gap = -2;

PROCEDURE Align (a, b: TEXT) =
  VAR
    n := Text.Length (a);
    m := Text.Length (b);
    h := NEW (REF ARRAY OF ARRAY OF INTEGER, n + 1, m + 1);
    best := 0;
    bi, bj := 0;
    ra := NEW (REF ARRAY OF CHAR, n + m);
    rb := NEW (REF ARRAY OF CHAR, n + m);
    rm := NEW (REF ARRAY OF CHAR, n + m);
    k := n + m;
    i, j, s: INTEGER;

  PROCEDURE Score (p, q: INTEGER): INTEGER =
    BEGIN
      IF Text.GetChar (a, p - 1) = Text.GetChar (b, q - 1) THEN RETURN Match END;
      RETURN Mismatch
    END Score;

  BEGIN
    FOR p := 0 TO n DO h[p, 0] := 0 END;
    FOR q := 0 TO m DO h[0, q] := 0 END;
    FOR p := 1 TO n DO
      FOR q := 1 TO m DO
        s := MAX (0, MAX (h[p - 1, q - 1] + Score (p, q),
                          MAX (h[p - 1, q] + Gap, h[p, q - 1] + Gap)));
        h[p, q] := s;
        IF s > best THEN best := s; bi := p; bj := q END
      END
    END;

    IO.Put ("   ");
    FOR q := 0 TO m - 1 DO IO.Put ("  " & Text.FromChar (Text.GetChar (b, q))) END;
    IO.Put ("\n");
    FOR p := 1 TO n DO
      IO.Put (" " & Text.FromChar (Text.GetChar (a, p - 1)) & " ");
      FOR q := 1 TO m DO IO.Put (Fmt.Pad (Fmt.Int (h[p, q]), 3)) END;
      IO.Put ("\n")
    END;

    i := bi;
    j := bj;
    WHILE i > 0 AND j > 0 AND h[i, j] > 0 DO
      DEC (k);
      IF h[i, j] = h[i - 1, j - 1] + Score (i, j) THEN
        ra[k] := Text.GetChar (a, i - 1);
        rb[k] := Text.GetChar (b, j - 1);
        IF ra[k] = rb[k] THEN rm[k] := '|' ELSE rm[k] := ' ' END;
        DEC (i);
        DEC (j)
      ELSIF h[i, j] = h[i - 1, j] + Gap THEN
        ra[k] := Text.GetChar (a, i - 1);
        rb[k] := '-';
        rm[k] := ' ';
        DEC (i)
      ELSE
        ra[k] := '-';
        rb[k] := Text.GetChar (b, j - 1);
        rm[k] := ' ';
        DEC (j)
      END
    END;
    IO.Put ("score " & Fmt.Int (best) & ", a[" & Fmt.Int (i) & " .. "
              & Fmt.Int (bi - 1) & "] with b[" & Fmt.Int (j) & " .. "
              & Fmt.Int (bj - 1) & "]:\n");
    IO.Put ("  " & Text.FromChars (SUBARRAY (ra^, k, n + m - k)) & "\n");
    IO.Put ("  " & Text.FromChars (SUBARRAY (rm^, k, n + m - k)) & "\n");
    IO.Put ("  " & Text.FromChars (SUBARRAY (rb^, k, n + m - k)) & "\n\n")
  END Align;

BEGIN
  Align ("GGTTGACTA", "TGTTACGG");
  Align ("ACACACTA", "AGCACACA")
END SmithWaterman.
