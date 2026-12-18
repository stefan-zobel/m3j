(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task N-queens problem: https://rosettacode.org/wiki/N-queens_problem *)

MODULE NQueens EXPORTS Main;

IMPORT IO, Fmt, Word;

(* Backtracking row by row, with the columns and the two kinds of diagonals
   that are taken kept as bit sets: the free places of a row are one
   expression, and the lowest of them is taken first. The first solution
   for 8 queens is drawn; then the solutions are counted for N = 1 to 14. *)

VAR
  n: CARDINAL;
  all: Word.T;
  count: INTEGER;
  rows: ARRAY [0 .. 31] OF CARDINAL;
  first: BOOLEAN;

PROCEDURE Place (row: CARDINAL; cols, diag1, diag2: Word.T) =
  VAR free, bit: Word.T; col: CARDINAL;
  BEGIN
    IF row = n THEN
      INC (count);
      IF first THEN Draw (); first := FALSE END;
      RETURN
    END;
    free := Word.And (all, Word.Not (Word.Or (cols, Word.Or (diag1, diag2))));
    WHILE free # 0 DO
      bit := Word.And (free, Word.Minus (0, free));     (* the lowest bit *)
      free := Word.Xor (free, bit);
      col := 0;
      WHILE Word.RightShift (bit, col) # 1 DO INC (col) END;
      rows[row] := col;
      Place (row + 1, Word.Or (cols, bit),
             Word.And (Word.LeftShift (Word.Or (diag1, bit), 1), all),
             Word.RightShift (Word.Or (diag2, bit), 1))
    END
  END Place;

PROCEDURE Draw () =
  BEGIN
    FOR r := 0 TO n - 1 DO
      IO.Put ("  ");
      FOR c := 0 TO n - 1 DO
        IF rows[r] = c THEN IO.Put (" Q") ELSE IO.Put (" .") END
      END;
      IO.Put ("\n")
    END
  END Draw;

PROCEDURE Solve (size: CARDINAL; draw: BOOLEAN): INTEGER =
  BEGIN
    n := size;
    all := Word.Minus (Word.LeftShift (1, n), 1);
    count := 0;
    first := draw;
    Place (0, 0, 0, 0);
    RETURN count
  END Solve;

BEGIN
  IO.Put ("The first solution for 8 queens:\n");
  EVAL Solve (8, TRUE);
  IO.Put ("\n  N  solutions\n");
  FOR size := 1 TO 14 DO
    IO.Put (Fmt.Pad (Fmt.Int (size), 3) & Fmt.Pad (Fmt.Int (Solve (size, FALSE)), 11) & "\n")
  END
END NQueens.
