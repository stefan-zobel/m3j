(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Longest increasing subsequence:
   https://rosettacode.org/wiki/Longest_increasing_subsequence *)

MODULE LIS EXPORTS Main;

IMPORT IO, Fmt;

(* The method of patience sorting in O(n log n): tail[k] is the index of the
   least element that ends an increasing subsequence of length k + 1; a
   binary search finds where each element goes, and the predecessor of
   each element is kept to read the subsequence back. A quadratic dynamic
   program checks the length. *)

PROCEDURE Longest (READONLY a: ARRAY OF INTEGER): REF ARRAY OF INTEGER =
  VAR
    n := NUMBER (a);
    tail := NEW (REF ARRAY OF INTEGER, n);
    prev := NEW (REF ARRAY OF INTEGER, n);
    len := 0;
    lo, hi, mid, k: INTEGER;
    result: REF ARRAY OF INTEGER;
  BEGIN
    FOR i := 0 TO n - 1 DO
      lo := 0;
      hi := len;
      WHILE lo < hi DO
        mid := (lo + hi) DIV 2;
        IF a[tail[mid]] < a[i] THEN lo := mid + 1 ELSE hi := mid END
      END;
      IF lo > 0 THEN prev[i] := tail[lo - 1] ELSE prev[i] := -1 END;
      tail[lo] := i;
      IF lo = len THEN INC (len) END
    END;
    result := NEW (REF ARRAY OF INTEGER, len);
    IF len > 0 THEN
      k := tail[len - 1];
      FOR i := len - 1 TO 0 BY -1 DO
        result[i] := a[k];
        k := prev[k]
      END
    END;
    RETURN result
  END Longest;

PROCEDURE Quadratic (READONLY a: ARRAY OF INTEGER): CARDINAL =
  VAR best := NEW (REF ARRAY OF CARDINAL, NUMBER (a)); result := 0;
  BEGIN
    FOR i := 0 TO LAST (a) DO
      best[i] := 1;
      FOR j := 0 TO i - 1 DO
        IF a[j] < a[i] THEN best[i] := MAX (best[i], best[j] + 1) END
      END;
      result := MAX (result, best[i])
    END;
    RETURN result
  END Quadratic;

PROCEDURE Show (READONLY a: ARRAY OF INTEGER) =
  VAR s := Longest (a);
  BEGIN
    FOR i := 0 TO LAST (a) DO IO.Put (" " & Fmt.Int (a[i])) END;
    IO.Put ("\n  ->");
    FOR i := 0 TO LAST (s^) DO IO.Put (" " & Fmt.Int (s[i])) END;
    IO.Put ("  (length " & Fmt.Int (NUMBER (s^)) & ", by the quadratic method "
              & Fmt.Int (Quadratic (a)) & ")\n")
  END Show;

VAR
  big := NEW (REF ARRAY OF INTEGER, 3000);
  seed := 6;

BEGIN
  Show (ARRAY OF INTEGER {3, 2, 6, 4, 5, 1});
  Show (ARRAY OF INTEGER {0, 8, 4, 12, 2, 10, 6, 14, 1, 9, 5, 13, 3, 11, 7, 15});
  Show (ARRAY OF INTEGER {5, 5, 5});
  Show (ARRAY OF INTEGER {9, 8, 7, 1});
  FOR i := 0 TO LAST (big^) DO
    seed := (seed * 1103515245 + 12345) MOD 2147483648;
    big[i] := seed DIV 65536 MOD 1000
  END;
  IO.Put ("3000 random numbers: length " & Fmt.Int (NUMBER (Longest (big^)^))
            & ", by the quadratic method " & Fmt.Int (Quadratic (big^)) & "\n")
END LIS.
