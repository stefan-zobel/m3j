(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task 15 puzzle solver: https://rosettacode.org/wiki/15_puzzle_solver *)

MODULE FifteenSolver EXPORTS Main;

IMPORT IO, Fmt, Text, Word;

(* IDA*: depth-first searches with a growing bound on the moves so far plus
   an estimate of the moves still needed; the estimate is the Manhattan
   distance of the tiles plus 2 for every pair of tiles in their goal row
   (or column) that are in the wrong order there (linear conflicts). It
   never overestimates, so the first solution found is a shortest one. The
   Manhattan distance is updated with every move; the conflicts are taken
   anew for the row and column that change. *)

TYPE
  Board = ARRAY [0 .. 15] OF [0 .. 15];     (* 0 is the blank *)
  Move = {Up, Down, Left, Right};           (* the blank moves *)

CONST
  Letters = ARRAY Move OF CHAR {'u', 'd', 'l', 'r'};
  Opposite = ARRAY Move OF Move {Move.Down, Move.Up, Move.Right, Move.Left};

VAR
  b: Board;
  blank: [0 .. 15];
  path: ARRAY [0 .. 99] OF Move;
  nodes: CARDINAL;
  rowConf, colConf: ARRAY [0 .. 3] OF CARDINAL;   (* the conflicts of every line *)

PROCEDURE GoalRow (t: [1 .. 15]): CARDINAL = BEGIN RETURN (t - 1) DIV 4 END GoalRow;
PROCEDURE GoalCol (t: [1 .. 15]): CARDINAL = BEGIN RETURN (t - 1) MOD 4 END GoalCol;

PROCEDURE Manhattan (): CARDINAL =
  VAR d := 0;
  BEGIN
    FOR i := 0 TO 15 DO
      IF b[i] # 0 THEN
        INC (d, ABS (i DIV 4 - GoalRow (b[i])) + ABS (i MOD 4 - GoalCol (b[i])))
      END
    END;
    RETURN d
  END Manhattan;

(* Two tiles in their goal row in reverse order each cost two more moves;
   the tiles to move out are found greedily: the one with most conflicts. *)
PROCEDURE LineConflicts (READONLY goals: ARRAY [0 .. 3] OF INTEGER): CARDINAL =
  VAR g := goals; extra := 0; most, at, c: INTEGER;
  BEGIN
    LOOP
      most := 0;
      at := -1;
      FOR i := 0 TO 3 DO
        IF g[i] >= 0 THEN
          c := 0;
          FOR j := 0 TO 3 DO
            IF g[j] >= 0 AND (j < i AND g[j] > g[i] OR j > i AND g[j] < g[i]) THEN INC (c) END
          END;
          IF c > most THEN most := c; at := i END
        END
      END;
      IF at = -1 THEN RETURN extra END;
      g[at] := -1;
      INC (extra, 2)
    END
  END LineConflicts;

PROCEDURE RowConflicts (r: CARDINAL): CARDINAL =
  VAR goals: ARRAY [0 .. 3] OF INTEGER;
  BEGIN
    FOR c := 0 TO 3 DO
      WITH t = b[4 * r + c] DO
        IF t # 0 AND GoalRow (t) = r THEN goals[c] := GoalCol (t) ELSE goals[c] := -1 END
      END
    END;
    RETURN LineConflicts (goals)
  END RowConflicts;

PROCEDURE ColConflicts (c: CARDINAL): CARDINAL =
  VAR goals: ARRAY [0 .. 3] OF INTEGER;
  BEGIN
    FOR r := 0 TO 3 DO
      WITH t = b[4 * r + c] DO
        IF t # 0 AND GoalCol (t) = c THEN goals[r] := GoalRow (t) ELSE goals[r] := -1 END
      END
    END;
    RETURN LineConflicts (goals)
  END ColConflicts;

PROCEDURE Conflicts (): CARDINAL =
  VAR s := 0;
  BEGIN
    FOR i := 0 TO 3 DO INC (s, rowConf[i] + colConf[i]) END;
    RETURN s
  END Conflicts;

CONST Found = -1;

(* The least f above the bound met, or Found. *)
PROCEDURE Search (g, man: CARDINAL; bound: CARDINAL; last: Move; first: BOOLEAN): INTEGER =
  VAR f := g + man + Conflicts (); min := LAST (INTEGER); t, r, to: INTEGER;
      saveR, saveC: ARRAY [0 .. 3] OF CARDINAL; tile: [0 .. 15]; dm: INTEGER;
  BEGIN
    INC (nodes);
    IF f > bound THEN RETURN f END;
    IF man = 0 THEN RETURN Found END;
    FOR m := FIRST (Move) TO LAST (Move) DO
      IF first OR m # Opposite[last] THEN
        CASE m OF
        | Move.Up => IF blank < 4 THEN to := -1 ELSE to := blank - 4 END
        | Move.Down => IF blank > 11 THEN to := -1 ELSE to := blank + 4 END
        | Move.Left => IF blank MOD 4 = 0 THEN to := -1 ELSE to := blank - 1 END
        | Move.Right => IF blank MOD 4 = 3 THEN to := -1 ELSE to := blank + 1 END
        END;
        IF to >= 0 THEN
          tile := b[to];
          (* the tile moves from to to blank *)
          dm := ABS (blank DIV 4 - GoalRow (tile)) + ABS (blank MOD 4 - GoalCol (tile))
                  - ABS (to DIV 4 - GoalRow (tile)) - ABS (to MOD 4 - GoalCol (tile));
          saveR := rowConf;
          saveC := colConf;
          r := blank;
          b[r] := tile;
          b[to] := 0;
          blank := to;
          rowConf[r DIV 4] := RowConflicts (r DIV 4);
          rowConf[to DIV 4] := RowConflicts (to DIV 4);
          colConf[r MOD 4] := ColConflicts (r MOD 4);
          colConf[to MOD 4] := ColConflicts (to MOD 4);
          path[g] := m;
          t := Search (g + 1, man + dm, bound, m, FALSE);
          blank := r;
          b[r] := 0;
          b[to] := tile;
          rowConf := saveR;
          colConf := saveC;
          IF t = Found THEN RETURN Found END;
          min := MIN (min, t)
        END
      END
    END;
    RETURN min
  END Search;

PROCEDURE Solve (title: TEXT; READONLY start: Board) =
  VAR bound, t: INTEGER; moves := ""; length: CARDINAL;
  BEGIN
    b := start;
    FOR i := 0 TO 15 DO IF b[i] = 0 THEN blank := i END END;
    FOR i := 0 TO 3 DO rowConf[i] := RowConflicts (i); colConf[i] := ColConflicts (i) END;
    nodes := 0;
    bound := Manhattan () + Conflicts ();
    IO.Put (title & "\n");
    FOR r := 0 TO 3 DO
      IO.Put (" ");
      FOR c := 0 TO 3 DO IO.Put (Fmt.Pad (Fmt.Int (start[4 * r + c]), 3)) END;
      IO.Put ("\n")
    END;
    IO.Put ("  first estimate " & Fmt.Int (bound) & "\n");
    LOOP
      t := Search (0, Manhattan (), bound, Move.Up, TRUE);
      IF t = Found THEN EXIT END;
      bound := t
    END;
    length := bound;
    WHILE length > 0 AND NOT Solved (start, length) DO DEC (length) END;
    FOR i := 0 TO length - 1 DO moves := moves & Text.FromChar (Letters[path[i]]) END;
    IO.Put ("  " & Fmt.Int (length) & " moves of the blank: " & moves & "\n");
    IO.Put ("  " & Fmt.Int (nodes) & " positions searched\n\n")
  END Solve;

(* Whether the first n moves of the path solve the start. *)
PROCEDURE Solved (READONLY start: Board; n: CARDINAL): BOOLEAN =
  VAR x := start; z := 0; to: INTEGER;
  BEGIN
    FOR i := 0 TO 15 DO IF x[i] = 0 THEN z := i END END;
    FOR i := 0 TO n - 1 DO
      CASE path[i] OF
      | Move.Up => to := z - 4
      | Move.Down => to := z + 4
      | Move.Left => to := z - 1
      | Move.Right => to := z + 1
      END;
      x[z] := x[to];
      x[to] := 0;
      z := to
    END;
    FOR i := 0 TO 14 DO IF x[i] # i + 1 THEN RETURN FALSE END END;
    RETURN TRUE
  END Solved;

(* A position some random moves away from the goal. *)
PROCEDURE Scramble (moves: CARDINAL; VAR seed: Word.T): Board =
  VAR x: Board; z := 15; to: INTEGER;
  BEGIN
    FOR i := 0 TO 14 DO x[i] := i + 1 END;
    x[15] := 0;
    FOR i := 1 TO moves DO
      REPEAT
        seed := Word.Plus (Word.Times (seed, 6364136223846793005), 1442695040888963407);
        CASE Word.RightShift (seed, 62) OF
        | 0 => to := z - 4
        | 1 => to := z + 4
        | 2 => IF z MOD 4 = 0 THEN to := -1 ELSE to := z - 1 END
        ELSE IF z MOD 4 = 3 THEN to := -1 ELSE to := z + 1 END
        END
      UNTIL 0 <= to AND to <= 15;
      x[z] := x[to];
      x[to] := 0;
      z := to
    END;
    RETURN x
  END Scramble;

VAR seed: Word.T := 2026;

BEGIN
  Solve ("The position of the task:", Board {15, 14, 1, 6, 9, 11, 4, 12, 0, 10, 7, 3, 13, 8, 5, 2});
  Solve ("200 random moves from the goal:", Scramble (200, seed));
  Solve ("Another 200 random moves from the goal:", Scramble (200, seed))
END FifteenSolver.
