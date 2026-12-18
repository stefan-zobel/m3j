(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Sorting algorithms/Pancake sort:
   https://rosettacode.org/wiki/Sorting_algorithms/Pancake_sort *)

MODULE PancakeSort EXPORTS Main;

IMPORT IO, Fmt;

(* The only operation is a flip: reverse the first k elements. For every
   size from the whole stack down, the largest pancake of the unsorted
   part is flipped to the top and then down to its place. Flips that would
   do nothing are left out. *)

VAR flips: CARDINAL;

PROCEDURE Flip (VAR a: ARRAY OF INTEGER; k: CARDINAL) =
  VAR t: INTEGER; i := 0; j := k - 1;
  BEGIN
    WHILE i < j DO
      t := a[i]; a[i] := a[j]; a[j] := t;
      INC (i);
      DEC (j)
    END;
    INC (flips)
  END Flip;

PROCEDURE Sort (VAR a: ARRAY OF INTEGER; trace: BOOLEAN) =
  VAR m: CARDINAL;
  BEGIN
    flips := 0;
    FOR size := NUMBER (a) TO 2 BY -1 DO
      m := 0;
      FOR i := 1 TO size - 1 DO
        IF a[i] > a[m] THEN m := i END
      END;
      IF m # size - 1 THEN
        IF m # 0 THEN
          Flip (a, m + 1);
          IF trace THEN IO.Put ("  flip " & Fmt.Pad (Fmt.Int (m + 1), 2) & ":"); Show (a) END
        END;
        Flip (a, size);
        IF trace THEN IO.Put ("  flip " & Fmt.Pad (Fmt.Int (size), 2) & ":"); Show (a) END
      END
    END
  END Sort;

PROCEDURE Show (READONLY a: ARRAY OF INTEGER) =
  BEGIN
    FOR i := 0 TO LAST (a) DO IO.Put (" " & Fmt.Int (a[i])) END;
    IO.Put ("\n")
  END Show;

VAR
  a := ARRAY [0 .. 9] OF INTEGER {7, 6, 10, 5, 3, 8, 2, 9, 1, 4};
  big := NEW (REF ARRAY OF INTEGER, 2000);
  seed := 8;
  ok := TRUE;

BEGIN
  IO.Put ("before:  "); Show (a);
  Sort (a, TRUE);
  IO.Put ("after:   "); Show (a);
  IO.Put ("  " & Fmt.Int (flips) & " flips\n");

  FOR i := 0 TO LAST (big^) DO
    seed := (seed * 1103515245 + 12345) MOD 2147483648;
    big[i] := seed DIV 65536 MOD 1000
  END;
  Sort (big^, FALSE);
  FOR i := 1 TO LAST (big^) DO
    IF big[i - 1] > big[i] THEN ok := FALSE END
  END;
  IO.Put ("2000 random numbers sorted: " & Fmt.Bool (ok) & " with "
            & Fmt.Int (flips) & " flips\n")
END PancakeSort.
