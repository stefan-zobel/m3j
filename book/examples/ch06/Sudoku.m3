(* A Sudoku solver, with arrays, records and sets. *)

MODULE Sudoku EXPORTS Main;

IMPORT IO, Fmt, Text;

TYPE
  Index = [0 .. 8];
  Digit = [1 .. 9];
  Digits = SET OF Digit;
  Grid = ARRAY Index, Index OF [0 .. 9];        (* 0 is an empty cell *)
  Cell = RECORD row, col: Index END;

CONST
  AllDigits = Digits {FIRST (Digit) .. LAST (Digit)};
  Puzzle = ARRAY Index OF TEXT {
    "53..7....", "6..195...", ".98....6.",
    "8...6...3", "4..8.3..1", "7...2...6",
    ".6....28.", "...419..5", "....8..79"};

VAR
  grid: Grid;
  guesses := 0;

PROCEDURE Load (READONLY rows: ARRAY Index OF TEXT) =
  BEGIN
    FOR r := FIRST (Index) TO LAST (Index) DO
      FOR c := FIRST (Index) TO LAST (Index) DO
        WITH ch = Text.GetChar (rows[r], c) DO
          IF ch = '.' THEN
            grid[r, c] := 0;
          ELSE
            grid[r, c] := ORD (ch) - ORD ('0');
          END;
        END;
      END;
    END;
  END Load;

(* Candidates returns the digits that the empty cell at row and col can
   hold: those that are not in its row, its column or its box. *)
PROCEDURE Candidates (row, col: Index): Digits =
  VAR used := Digits {};
  BEGIN
    FOR i := FIRST (Index) TO LAST (Index) DO
      IF grid[row, i] # 0 THEN used := used + Digits {grid[row, i]} END;
      IF grid[i, col] # 0 THEN used := used + Digits {grid[i, col]} END;
    END;
    WITH top = row - row MOD 3, left = col - col MOD 3 DO
      FOR r := top TO top + 2 DO
        FOR c := left TO left + 2 DO
          IF grid[r, c] # 0 THEN used := used + Digits {grid[r, c]} END;
        END;
      END;
    END;
    RETURN AllDigits - used;
  END Candidates;

PROCEDURE Size (s: Digits): CARDINAL =
  VAR n := 0;
  BEGIN
    FOR d := FIRST (Digit) TO LAST (Digit) DO
      IF d IN s THEN INC (n) END;
    END;
    RETURN n;
  END Size;

(* FindEmpty sets cell to the empty cell with the fewest candidates and
   choices to its candidates.  It returns FALSE if no cell is empty. *)
PROCEDURE FindEmpty (VAR cell: Cell; VAR choices: Digits): BOOLEAN =
  VAR fewest := NUMBER (Digit) + 1;
  BEGIN
    FOR r := FIRST (Index) TO LAST (Index) DO
      FOR c := FIRST (Index) TO LAST (Index) DO
        IF grid[r, c] = 0 THEN
          WITH candidates = Candidates (r, c),
               n = Size (candidates) DO
            IF n < fewest THEN
              cell := Cell {r, c};
              choices := candidates;
              fewest := n;
            END;
          END;
        END;
      END;
    END;
    RETURN fewest <= NUMBER (Digit);
  END FindEmpty;

(* Solve fills the empty cells of grid and returns TRUE, or leaves grid as
   it is and returns FALSE if the puzzle has no solution. *)
PROCEDURE Solve (): BOOLEAN =
  VAR
    cell: Cell;
    choices: Digits;
  BEGIN
    IF NOT FindEmpty (cell, choices) THEN RETURN TRUE END;
    FOR d := FIRST (Digit) TO LAST (Digit) DO
      IF d IN choices THEN
        grid[cell.row, cell.col] := d;
        INC (guesses);
        IF Solve () THEN RETURN TRUE END;
      END;
    END;
    grid[cell.row, cell.col] := 0;
    RETURN FALSE;
  END Solve;

PROCEDURE Put () =
  BEGIN
    FOR r := FIRST (Index) TO LAST (Index) DO
      IF r > 0 AND r MOD 3 = 0 THEN IO.Put ("------+-------+------\n") END;
      FOR c := FIRST (Index) TO LAST (Index) DO
        IF c > 0 THEN
          IF c MOD 3 = 0 THEN IO.Put (" | ") ELSE IO.Put (" ") END;
        END;
        IF grid[r, c] = 0 THEN
          IO.Put (".");
        ELSE
          IO.Put (Fmt.Int (grid[r, c]));
        END;
      END;
      IO.Put ("\n");
    END;
  END Put;

BEGIN
  Load (Puzzle);
  IF Solve () THEN
    Put ();
    IO.Put (Fmt.Int (guesses) & " guesses\n");
  ELSE
    IO.Put ("no solution\n");
  END;
END Sudoku.
