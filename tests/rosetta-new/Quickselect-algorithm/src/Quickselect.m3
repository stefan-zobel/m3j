(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Quickselect algorithm:
   https://rosettacode.org/wiki/Quickselect_algorithm *)

MODULE Quickselect EXPORTS Main;

IMPORT IO, Fmt;

(* The k-th smallest element (k from 0), found by partitioning as in
   quicksort but going on only into the part that holds place k. The pivot
   is the median of the first, middle and last element. The array is
   changed: afterwards a[k] is in its sorted place, the elements before it
   are not greater and those after it are not less. *)

PROCEDURE Select (VAR a: ARRAY OF INTEGER; k: CARDINAL): INTEGER =
  VAR lo := 0; hi := LAST (a); i, j, pivot, t: INTEGER;

  PROCEDURE Median3 (x, y, z: INTEGER): INTEGER =
    BEGIN
      IF x < y THEN
        IF y < z THEN RETURN y ELSIF x < z THEN RETURN z ELSE RETURN x END
      ELSE
        IF x < z THEN RETURN x ELSIF y < z THEN RETURN z ELSE RETURN y END
      END
    END Median3;

  BEGIN
    WHILE lo < hi DO
      pivot := Median3 (a[lo], a[(lo + hi) DIV 2], a[hi]);
      i := lo;
      j := hi;
      WHILE i <= j DO
        WHILE a[i] < pivot DO INC (i) END;
        WHILE a[j] > pivot DO DEC (j) END;
        IF i <= j THEN
          t := a[i]; a[i] := a[j]; a[j] := t;
          INC (i);
          DEC (j)
        END
      END;
      (* now a[lo .. j] <= pivot <= a[i .. hi], and a[j+1 .. i-1] = pivot *)
      IF k <= j THEN
        hi := j
      ELSIF k >= i THEN
        lo := i
      ELSE
        RETURN a[k]
      END
    END;
    RETURN a[k]
  END Select;

VAR
  v := ARRAY [0 .. 9] OF INTEGER {9, 8, 7, 6, 5, 0, 1, 2, 3, 4};
  w: ARRAY [0 .. 9] OF INTEGER;
  big := NEW (REF ARRAY OF INTEGER, 100001);
  copy := NEW (REF ARRAY OF INTEGER, 100001);
  seed := 13;
  ok := TRUE;
  m, less, equal: INTEGER;

BEGIN
  IO.Put ("the k-th smallest of 9 8 7 6 5 0 1 2 3 4, for k = 1 to 10:\n ");
  FOR k := 0 TO 9 DO
    w := v;
    IO.Put (" " & Fmt.Int (Select (w, k)))
  END;
  IO.Put ("\n");

  FOR i := 0 TO LAST (big^) DO
    seed := (seed * 1103515245 + 12345) MOD 2147483648;
    big[i] := seed DIV 65536
  END;
  copy^ := big^;
  m := Select (copy^, 50000);
  (* check: the median has at most 50000 elements less than it and more
     than 50000 not greater *)
  less := 0;
  equal := 0;
  FOR i := 0 TO LAST (big^) DO
    IF big[i] < m THEN INC (less) ELSIF big[i] = m THEN INC (equal) END
  END;
  IF NOT (less <= 50000 AND 50000 < less + equal) THEN ok := FALSE END;
  FOR i := 0 TO 49999 DO
    IF copy[i] > m THEN ok := FALSE END
  END;
  FOR i := 50001 TO LAST (copy^) DO
    IF copy[i] < m THEN ok := FALSE END
  END;
  IO.Put ("the median of 100001 random numbers below 32768: " & Fmt.Int (m)
            & " (" & Fmt.Int (less) & " less, " & Fmt.Int (equal)
            & " equal), partitioned right: " & Fmt.Bool (ok) & "\n")
END Quickselect.
