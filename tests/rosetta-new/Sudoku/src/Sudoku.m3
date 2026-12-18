(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Sudoku: https://rosettacode.org/wiki/Sudoku *)

MODULE Sudoku EXPORTS Main;

IMPORT IO, Fmt, Text;

(* Backtracking with the digits still allowed in every row, column and box
   as sets; the next cell to fill is always the empty cell with the fewest
   candidates, which solves most puzzles with little search. The number of
   solutions is counted up to two, to tell whether a puzzle is proper. *)

TYPE
  Digit = [1 .. 9];
  Digits = SET OF Digit;
  Grid = ARRAY [0 .. 80] OF [0 .. 9];

VAR
  grid: Grid;
  row, col, box: ARRAY [0 .. 8] OF Digits;   (* the digits used *)
  solutions: CARDINAL;
  first: Grid;
  guesses: CARDINAL;

PROCEDURE Box (cell: CARDINAL): CARDINAL =
  BEGIN
    RETURN cell DIV 27 * 3 + cell MOD 9 DIV 3
  END Box;

PROCEDURE Set (cell: CARDINAL; d: [0 .. 9]) =
  VAR r := cell DIV 9; c := cell MOD 9; b := Box (cell);
  BEGIN
    IF grid[cell] # 0 THEN
      row[r] := row[r] - Digits {grid[cell]};
      col[c] := col[c] - Digits {grid[cell]};
      box[b] := box[b] - Digits {grid[cell]}
    END;
    grid[cell] := d;
    IF d # 0 THEN
      row[r] := row[r] + Digits {d};
      col[c] := col[c] + Digits {d};
      box[b] := box[b] + Digits {d}
    END
  END Set;

PROCEDURE Candidates (cell: CARDINAL): Digits =
  BEGIN
    RETURN Digits {1 .. 9} - row[cell DIV 9] - col[cell MOD 9] - box[Box (cell)]
  END Candidates;

PROCEDURE Count (s: Digits): CARDINAL =
  VAR n := 0;
  BEGIN
    FOR d := 1 TO 9 DO IF d IN s THEN INC (n) END END;
    RETURN n
  END Count;

PROCEDURE Search () =
  VAR best := -1; bestCount := 10; n: CARDINAL; cands: Digits;
  BEGIN
    IF solutions >= 2 THEN RETURN END;
    FOR cell := 0 TO 80 DO
      IF grid[cell] = 0 THEN
        n := Count (Candidates (cell));
        IF n < bestCount THEN best := cell; bestCount := n END
      END
    END;
    IF best = -1 THEN
      INC (solutions);
      IF solutions = 1 THEN first := grid END;
      RETURN
    END;
    cands := Candidates (best);
    FOR d := 1 TO 9 DO
      IF d IN cands THEN
        INC (guesses);
        Set (best, d);
        Search ();
        Set (best, 0)
      END
    END
  END Search;

PROCEDURE Show (READONLY g: Grid) =
  BEGIN
    FOR r := 0 TO 8 DO
      IF r MOD 3 = 0 AND r > 0 THEN IO.Put ("  ------+-------+------\n") END;
      IO.Put (" ");
      FOR c := 0 TO 8 DO
        IF c MOD 3 = 0 AND c > 0 THEN IO.Put (" |") END;
        IF g[9 * r + c] = 0 THEN IO.Put (" .") ELSE IO.Put (" " & Fmt.Int (g[9 * r + c])) END
      END;
      IO.Put ("\n")
    END
  END Show;

PROCEDURE Solve (title, puzzle: TEXT) =
  VAR given: Grid; c: CHAR;
  BEGIN
    FOR i := 0 TO 8 DO row[i] := Digits {}; col[i] := Digits {}; box[i] := Digits {} END;
    FOR i := 0 TO 80 DO
      grid[i] := 0;
      c := Text.GetChar (puzzle, i);
      IF c IN SET OF CHAR {'1' .. '9'} THEN Set (i, ORD (c) - ORD ('0')) END
    END;
    given := grid;
    solutions := 0;
    guesses := 0;
    Search ();
    IO.Put (title & "\n");
    Show (given);
    CASE solutions OF
    | 0 => IO.Put ("no solution\n")
    | 1 => IO.Put ("the solution (" & Fmt.Int (guesses) & " digits tried):\n"); Show (first)
    ELSE IO.Put ("more than one solution, the first:\n"); Show (first)
    END;
    IO.Put ("\n")
  END Solve;

BEGIN
  Solve ("The puzzle of the task:",
         "394..267....3..4..5..69..2..45...9..6.......7..7...58..1..67..8..9..8....264..735");
  Solve ("A hard one (Arto Inkala, 2012):",
         "8..........36......7..9.2...5...7.......457.....1...3...1....68..85...1..9....4..");
  Solve ("Too few givens:",
         "1.......................................................................9........")
END Sudoku.
