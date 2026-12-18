(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Sorting algorithms/Radix sort:
   https://rosettacode.org/wiki/Sorting_algorithms/Radix_sort *)

MODULE RadixSort EXPORTS Main;

IMPORT IO, Fmt, Word;

(* A least significant digit radix sort of 64-bit integers, a byte at a
   time, by counting. Negative numbers come first because the sign bit is
   flipped before the bytes are taken: then the unsigned order of the
   words is the signed order of the numbers. A decimal version, a digit at
   a time, shows the passes. *)

CONST SignBit = Word.LeftShift (1, 63);

PROCEDURE Sort (VAR a: ARRAY OF INTEGER) =
  VAR
    buf := NEW (REF ARRAY OF INTEGER, NUMBER (a));
    count: ARRAY [0 .. 256] OF CARDINAL;
    byte: [0 .. 255];
  BEGIN
    FOR shift := 0 TO 56 BY 8 DO
      FOR b := 0 TO 256 DO count[b] := 0 END;
      FOR i := 0 TO LAST (a) DO
        byte := Word.Extract (Word.Xor (a[i], SignBit), shift, 8);
        INC (count[byte + 1])
      END;
      FOR b := 1 TO 256 DO INC (count[b], count[b - 1]) END;
      FOR i := 0 TO LAST (a) DO
        byte := Word.Extract (Word.Xor (a[i], SignBit), shift, 8);
        buf[count[byte]] := a[i];
        INC (count[byte])
      END;
      a := buf^
    END
  END Sort;

PROCEDURE Show (READONLY a: ARRAY OF INTEGER) =
  BEGIN
    FOR i := 0 TO LAST (a) DO IO.Put (" " & Fmt.Int (a[i])) END;
    IO.Put ("\n")
  END Show;

(* Decimal digits of the absolute values, with the negative numbers moved
   to the front, reversed, at the end. *)
PROCEDURE SortDecimal (VAR a: ARRAY OF INTEGER) =
  VAR
    buf := NEW (REF ARRAY OF INTEGER, NUMBER (a));
    count: ARRAY [0 .. 10] OF CARDINAL;
    maxAbs := 0;
    div := 1;
    d, k: INTEGER;
  BEGIN
    FOR i := 0 TO LAST (a) DO maxAbs := MAX (maxAbs, ABS (a[i])) END;
    WHILE maxAbs DIV div > 0 DO
      FOR b := 0 TO 10 DO count[b] := 0 END;
      FOR i := 0 TO LAST (a) DO INC (count[ABS (a[i]) DIV div MOD 10 + 1]) END;
      FOR b := 1 TO 10 DO INC (count[b], count[b - 1]) END;
      FOR i := 0 TO LAST (a) DO
        d := ABS (a[i]) DIV div MOD 10;
        buf[count[d]] := a[i];
        INC (count[d])
      END;
      a := buf^;
      IO.Put ("  by the digit of " & Fmt.Pad (Fmt.Int (div), 4) & ":");
      Show (a);
      div := div * 10
    END;
    (* the negative numbers, in reverse, then the others *)
    k := 0;
    FOR i := LAST (a) TO 0 BY -1 DO
      IF a[i] < 0 THEN buf[k] := a[i]; INC (k) END
    END;
    FOR i := 0 TO LAST (a) DO
      IF a[i] >= 0 THEN buf[k] := a[i]; INC (k) END
    END;
    a := buf^
  END SortDecimal;

VAR
  a := ARRAY [0 .. 9] OF INTEGER {170, 45, 75, -90, -802, 24, 2, 66, -1, 0};
  b := a;
  extremes := ARRAY [0 .. 5] OF INTEGER {LAST (INTEGER), 0, FIRST (INTEGER), -1, 1,
                                         FIRST (INTEGER) + 1};
  big := NEW (REF ARRAY OF INTEGER, 100000);
  seed := 11;
  ok := TRUE;

BEGIN
  IO.Put ("before:"); Show (a);
  Sort (a);
  IO.Put ("after: "); Show (a);
  IO.Put ("decimal:\n");
  SortDecimal (b);
  IO.Put ("  result:            "); Show (b);
  Sort (extremes);
  IO.Put ("extremes:"); Show (extremes);

  FOR i := 0 TO LAST (big^) DO
    seed := Word.Plus (Word.Times (seed, 6364136223846793005), 1442695040888963407);
    big[i] := seed
  END;
  Sort (big^);
  FOR i := 1 TO LAST (big^) DO
    IF big[i - 1] > big[i] THEN ok := FALSE END
  END;
  IO.Put ("100000 random 64-bit numbers sorted: " & Fmt.Bool (ok) & "\n")
END RadixSort.
