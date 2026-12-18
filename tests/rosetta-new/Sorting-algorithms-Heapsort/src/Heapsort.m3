(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Sorting algorithms/Heapsort:
   https://rosettacode.org/wiki/Sorting_algorithms/Heapsort *)

MODULE Heapsort EXPORTS Main;

IMPORT IO, Fmt;

(* Heapsort in place: the array is made a max-heap from the last parent
   down, then the largest element is swapped to the end again and again
   and the heap, one shorter, is repaired by sifting down. *)

PROCEDURE SiftDown (VAR a: ARRAY OF INTEGER; start, end: INTEGER) =
  VAR root := start; child: INTEGER; t: INTEGER;
  BEGIN
    LOOP
      child := 2 * root + 1;
      IF child > end THEN EXIT END;
      IF child + 1 <= end AND a[child] < a[child + 1] THEN INC (child) END;
      IF a[root] >= a[child] THEN EXIT END;
      t := a[root]; a[root] := a[child]; a[child] := t;
      root := child
    END
  END SiftDown;

PROCEDURE Sort (VAR a: ARRAY OF INTEGER) =
  VAR t: INTEGER;
  BEGIN
    FOR start := (LAST (a) - 1) DIV 2 TO 0 BY -1 DO SiftDown (a, start, LAST (a)) END;
    FOR end := LAST (a) TO 1 BY -1 DO
      t := a[0]; a[0] := a[end]; a[end] := t;
      SiftDown (a, 0, end - 1)
    END
  END Sort;

PROCEDURE Show (READONLY a: ARRAY OF INTEGER) =
  BEGIN
    FOR i := 0 TO LAST (a) DO IO.Put (" " & Fmt.Int (a[i])) END;
    IO.Put ("\n")
  END Show;

PROCEDURE Sorted (READONLY a: ARRAY OF INTEGER): BOOLEAN =
  BEGIN
    FOR i := 1 TO LAST (a) DO
      IF a[i - 1] > a[i] THEN RETURN FALSE END
    END;
    RETURN TRUE
  END Sorted;

VAR
  a := ARRAY [0 .. 15] OF INTEGER {4, 65, 2, -31, 0, 99, 2, 83, 782, 1, 7, -5,
                                   65, 0, 12, 3};
  one := ARRAY [0 .. 0] OF INTEGER {42};
  big := NEW (REF ARRAY OF INTEGER, 200000);
  seed := 1;
  sum, sum2 := 0;

BEGIN
  IO.Put ("before:"); Show (a);
  Sort (a);
  IO.Put ("after: "); Show (a);
  Sort (one);
  IO.Put ("one element:"); Show (one);

  FOR i := 0 TO LAST (big^) DO
    seed := (seed * 1103515245 + 12345) MOD 2147483648;
    big[i] := seed DIV 4 - 268435456;
    INC (sum, big[i])
  END;
  Sort (big^);
  FOR i := 0 TO LAST (big^) DO INC (sum2, big[i]) END;
  IO.Put ("200000 random numbers sorted: " & Fmt.Bool (Sorted (big^))
            & ", the same numbers: " & Fmt.Bool (sum = sum2) & "\n");
  IO.Put ("least " & Fmt.Int (big[0]) & ", median " & Fmt.Int (big[100000])
            & ", greatest " & Fmt.Int (big[LAST (big^)]) & "\n")
END Heapsort.
