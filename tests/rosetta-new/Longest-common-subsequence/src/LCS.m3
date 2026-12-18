(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Longest common subsequence:
   https://rosettacode.org/wiki/Longest_common_subsequence *)

MODULE LCS EXPORTS Main;

IMPORT IO, Fmt, Text;

(* The table L[i, j] holds the length of a longest common subsequence of
   the first i characters of a and the first j characters of b; one such
   subsequence is read back from the end. The length is computed a second
   time with two rows only, as for long texts. *)

PROCEDURE Lcs (a, b: TEXT): TEXT =
  VAR
    n := Text.Length (a);
    m := Text.Length (b);
    l := NEW (REF ARRAY OF ARRAY OF CARDINAL, n + 1, m + 1);
    result: REF ARRAY OF CHAR;
    i, j, k: INTEGER;
  BEGIN
    FOR x := 0 TO n DO l[x, 0] := 0 END;
    FOR y := 0 TO m DO l[0, y] := 0 END;
    FOR x := 1 TO n DO
      FOR y := 1 TO m DO
        IF Text.GetChar (a, x - 1) = Text.GetChar (b, y - 1) THEN
          l[x, y] := l[x - 1, y - 1] + 1
        ELSE
          l[x, y] := MAX (l[x - 1, y], l[x, y - 1])
        END
      END
    END;
    result := NEW (REF ARRAY OF CHAR, l[n, m]);
    i := n;
    j := m;
    k := l[n, m];
    WHILE i > 0 AND j > 0 DO
      IF Text.GetChar (a, i - 1) = Text.GetChar (b, j - 1) THEN
        DEC (k);
        result[k] := Text.GetChar (a, i - 1);
        DEC (i);
        DEC (j)
      ELSIF l[i - 1, j] >= l[i, j - 1] THEN
        DEC (i)
      ELSE
        DEC (j)
      END
    END;
    RETURN Text.FromChars (result^)
  END Lcs;

PROCEDURE LcsLength (a, b: TEXT): CARDINAL =
  VAR
    m := Text.Length (b);
    prev := NEW (REF ARRAY OF CARDINAL, m + 1);
    cur := NEW (REF ARRAY OF CARDINAL, m + 1);
    t: REF ARRAY OF CARDINAL;
  BEGIN
    FOR y := 0 TO m DO prev[y] := 0 END;
    FOR x := 1 TO Text.Length (a) DO
      cur[0] := 0;
      FOR y := 1 TO m DO
        IF Text.GetChar (a, x - 1) = Text.GetChar (b, y - 1) THEN
          cur[y] := prev[y - 1] + 1
        ELSE
          cur[y] := MAX (prev[y], cur[y - 1])
        END
      END;
      t := prev; prev := cur; cur := t
    END;
    RETURN prev[m]
  END LcsLength;

(* Whether s is a subsequence of t. *)
PROCEDURE IsSub (s, t: TEXT): BOOLEAN =
  VAR j := 0;
  BEGIN
    FOR i := 0 TO Text.Length (t) - 1 DO
      IF j < Text.Length (s) AND Text.GetChar (s, j) = Text.GetChar (t, i) THEN INC (j) END
    END;
    RETURN j = Text.Length (s)
  END IsSub;

PROCEDURE Show (a, b: TEXT) =
  VAR s := Lcs (a, b);
  BEGIN
    IO.Put ("lcs (\"" & a & "\", \"" & b & "\") = \"" & s & "\", length "
              & Fmt.Int (Text.Length (s)));
    IF NOT (IsSub (s, a) AND IsSub (s, b)) OR LcsLength (a, b) # Text.Length (s) THEN
      IO.Put (" (wrong!)")
    END;
    IO.Put ("\n")
  END Show;

VAR
  x, y: TEXT;
  seed := 4;
  buf: ARRAY [0 .. 1999] OF CHAR;

PROCEDURE RandomText (n: CARDINAL): TEXT =
  BEGIN
    FOR i := 0 TO n - 1 DO
      seed := (seed * 1103515245 + 12345) MOD 2147483648;
      buf[i] := VAL (ORD ('a') + seed DIV 65536 MOD 4, CHAR)
    END;
    RETURN Text.FromChars (SUBARRAY (buf, 0, n))
  END RandomText;

BEGIN
  Show ("1234", "1224533324");
  Show ("thisisatest", "testing123testing");
  Show ("ABCBDAB", "BDCABA");
  Show ("", "abc");
  Show ("AGGTAB", "GXTXAYB");
  x := RandomText (2000);
  y := RandomText (2000);
  IO.Put ("two random texts of 2000 of the letters a to d: length "
            & Fmt.Int (Text.Length (Lcs (x, y))) & ", with two rows: "
            & Fmt.Int (LcsLength (x, y)) & "\n")
END LCS.
