(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Sorting algorithms/Patience sort:
   https://rosettacode.org/wiki/Sorting_algorithms/Patience_sort *)

MODULE PatienceSort EXPORTS Main;

IMPORT IO, Fmt;

(* Patience sort deals the elements onto piles: each goes on the leftmost
   pile whose top is not less than it (found by binary search), or on a new
   pile. Every pile is sorted from its top down, and the piles are merged
   with a heap ordered by their tops. The number of piles is the length of
   the longest increasing subsequence. *)

TYPE
  Pile = REF RECORD items: REF ARRAY OF INTEGER; size: CARDINAL := 0 END;

PROCEDURE Push (p: Pile; x: INTEGER) =
  VAR bigger: REF ARRAY OF INTEGER;
  BEGIN
    IF p.size = NUMBER (p.items^) THEN
      bigger := NEW (REF ARRAY OF INTEGER, 2 * p.size);
      SUBARRAY (bigger^, 0, p.size) := p.items^;
      p.items := bigger
    END;
    p.items[p.size] := x;
    INC (p.size)
  END Push;

PROCEDURE Top (p: Pile): INTEGER =
  BEGIN
    RETURN p.items[p.size - 1]
  END Top;

PROCEDURE Sort (VAR a: ARRAY OF INTEGER): CARDINAL =
  VAR
    piles := NEW (REF ARRAY OF Pile, MAX (1, NUMBER (a)));
    n := 0;
    lo, hi, mid: INTEGER;
    size: INTEGER;

  PROCEDURE Down (k: INTEGER) =
    VAR c: INTEGER; t: Pile;
    BEGIN
      LOOP
        c := 2 * k + 1;
        IF c >= size THEN EXIT END;
        IF c + 1 < size AND Top (piles[c + 1]) < Top (piles[c]) THEN INC (c) END;
        IF Top (piles[k]) <= Top (piles[c]) THEN EXIT END;
        t := piles[k]; piles[k] := piles[c]; piles[c] := t;
        k := c
      END
    END Down;

  BEGIN
    (* deal; the tops of the piles grow from left to right *)
    FOR k := 0 TO LAST (a) DO
      lo := 0;
      hi := n;
      WHILE lo < hi DO
        mid := (lo + hi) DIV 2;
        IF Top (piles[mid]) < a[k] THEN lo := mid + 1 ELSE hi := mid END
      END;
      IF lo = n THEN
        piles[n] := NEW (Pile, items := NEW (REF ARRAY OF INTEGER, 4));
        INC (n)
      END;
      Push (piles[lo], a[k])
    END;
    (* merge: the piles themselves become a min-heap by their tops *)
    size := n;
    FOR k := size DIV 2 - 1 TO 0 BY -1 DO Down (k) END;
    FOR k := 0 TO LAST (a) DO
      a[k] := Top (piles[0]);
      DEC (piles[0].size);
      IF piles[0].size = 0 THEN
        DEC (size);
        piles[0] := piles[size]
      END;
      Down (0)
    END;
    RETURN n
  END Sort;

PROCEDURE Show (READONLY a: ARRAY OF INTEGER) =
  BEGIN
    FOR i := 0 TO LAST (a) DO IO.Put (" " & Fmt.Int (a[i])) END;
    IO.Put ("\n")
  END Show;

VAR
  a := ARRAY [0 .. 9] OF INTEGER {4, 65, 2, -31, 0, 99, 83, 782, 1, 7};
  b := ARRAY [0 .. 15] OF INTEGER {3, 7, 1, 8, 2, 9, 4, 6, 5, 0, 15, 11, 14,
                                   10, 13, 12};
  big := NEW (REF ARRAY OF INTEGER, 100000);
  seed := 21;
  piles: CARDINAL;
  ok := TRUE;

BEGIN
  IO.Put ("before:"); Show (a);
  piles := Sort (a);
  IO.Put ("after: "); Show (a);
  IO.Put ("  " & Fmt.Int (piles) & " piles\n");
  IO.Put ("before:"); Show (b);
  piles := Sort (b);
  IO.Put ("after: "); Show (b);
  IO.Put ("  " & Fmt.Int (piles) & " piles: the longest increasing subsequence\n");

  FOR i := 0 TO LAST (big^) DO
    seed := (seed * 1103515245 + 12345) MOD 2147483648;
    big[i] := seed DIV 65536 MOD 10000
  END;
  piles := Sort (big^);
  FOR i := 1 TO LAST (big^) DO
    IF big[i - 1] > big[i] THEN ok := FALSE END
  END;
  IO.Put ("100000 random numbers below 10000 sorted: " & Fmt.Bool (ok) & ", "
            & Fmt.Int (piles) & " piles\n")
END PatienceSort.
