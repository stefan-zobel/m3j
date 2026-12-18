(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Sorting algorithms/Cycle sort:
   https://rosettacode.org/wiki/Sorting_algorithms/Cycle_sort *)

MODULE CycleSort EXPORTS Main;

IMPORT IO, Fmt;

(* Cycle sort writes every element at most once to its final place: the
   place of an element is the number of elements less than it (after
   those equal to it already placed); the element found there goes on
   round the cycle. It makes the fewest writes of all sorting methods. *)

PROCEDURE Sort (VAR a: ARRAY OF INTEGER): CARDINAL =
  VAR writes := 0; item, pos, t: INTEGER;
  BEGIN
    FOR start := 0 TO LAST (a) - 1 DO
      item := a[start];
      pos := start;
      FOR i := start + 1 TO LAST (a) DO
        IF a[i] < item THEN INC (pos) END
      END;
      IF pos # start THEN
        WHILE item = a[pos] DO INC (pos) END;       (* after the equal ones *)
        t := a[pos]; a[pos] := item; item := t;
        INC (writes);
        WHILE pos # start DO
          pos := start;
          FOR i := start + 1 TO LAST (a) DO
            IF a[i] < item THEN INC (pos) END
          END;
          WHILE item = a[pos] DO INC (pos) END;
          t := a[pos]; a[pos] := item; item := t;
          INC (writes)
        END
      END
    END;
    RETURN writes
  END Sort;

PROCEDURE Show (READONLY a: ARRAY OF INTEGER) =
  BEGIN
    FOR i := 0 TO LAST (a) DO IO.Put (" " & Fmt.Int (a[i])) END;
    IO.Put ("\n")
  END Show;

PROCEDURE Demo (VAR a: ARRAY OF INTEGER) =
  VAR w: CARDINAL;
  BEGIN
    IO.Put ("before:"); Show (a);
    w := Sort (a);
    IO.Put ("after: "); Show (a);
    IO.Put ("  " & Fmt.Int (w) & " writes for " & Fmt.Int (NUMBER (a)) & " elements\n")
  END Demo;

VAR
  a := ARRAY [0 .. 19] OF INTEGER {0, 1, 2, 2, 2, 2, 1, 9, 3, 5, 5, 8, 4, 7,
                                   0, 6, 1, 3, 2, 9};
  b := ARRAY [0 .. 9] OF INTEGER {5, 0, 1, 2, 3, 4, 9, 8, 7, 6};
  c := ARRAY [0 .. 5] OF INTEGER {1, 2, 3, 4, 5, 6};

BEGIN
  Demo (a);
  Demo (b);
  Demo (c)
END CycleSort.
