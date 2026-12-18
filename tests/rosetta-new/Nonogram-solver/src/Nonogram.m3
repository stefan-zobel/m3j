(* Copyright (c) 2026 the m3j authors.
   SPDX-License-Identifier: MIT *)
(* Rosetta Code, task Nonogram solver: https://rosettacode.org/wiki/Nonogram_solver *)

MODULE Nonogram EXPORTS Main;

IMPORT IO, Fmt, Text;

(* Every line (row or column) is solved as far as it can be alone: a
   dynamic program over (cell, block) finds which cells are filled in some
   arrangement of the blocks that fits the known cells, and which are empty
   in some; a cell that can only be one of them is fixed. This goes round
   the rows and columns until nothing changes. If cells are left open, one
   is guessed and the search goes on from a copy of the grid. The solution
   is checked by computing its clues again. *)

CONST Max = 32;

TYPE
  Cell = {Unknown, Empty, Filled};
  Clue = REF ARRAY OF CARDINAL;
  Grid = ARRAY [0 .. Max - 1], [0 .. Max - 1] OF Cell;
  Line = ARRAY [0 .. Max - 1] OF Cell;

VAR
  h, w: CARDINAL;
  rowClues, colClues: ARRAY [0 .. Max - 1] OF Clue;
  guesses: CARDINAL;

(* The clues in the notation of the task: a word per line, A = 1, B = 2 ...;
   "-" is a line without any filled cell. *)
PROCEDURE ParseClues (t: TEXT; VAR clues: ARRAY OF Clue): CARDINAL =
  VAR i := 0; j: INTEGER; n := 0;
  BEGIN
    WHILE i < Text.Length (t) DO
      WHILE i < Text.Length (t) AND Text.GetChar (t, i) = ' ' DO INC (i) END;
      j := i;
      WHILE j < Text.Length (t) AND Text.GetChar (t, j) # ' ' DO INC (j) END;
      IF j = i + 1 AND Text.GetChar (t, i) = '-' THEN
        clues[n] := NEW (Clue, 0);
        INC (n)
      ELSIF j > i THEN
        clues[n] := NEW (Clue, j - i);
        FOR k := i TO j - 1 DO
          clues[n][k - i] := ORD (Text.GetChar (t, k)) - ORD ('A') + 1
        END;
        INC (n)
      END;
      i := j
    END;
    RETURN n
  END ParseClues;

(* Solve one line of length len as far as it can be; FALSE if it cannot be
   solved at all. *)
PROCEDURE SolveLine (VAR line: Line; len: CARDINAL; clue: Clue): BOOLEAN =
  VAR
    k := NUMBER (clue^);
    f := NEW (REF ARRAY OF ARRAY OF BOOLEAN, len + 2, k + 1);
    g := NEW (REF ARRAY OF ARRAY OF BOOLEAN, len + 2, k + 1);
    canEmpty, canFill: ARRAY [0 .. Max - 1] OF BOOLEAN;

  PROCEDURE Fits (s, j: CARDINAL): BOOLEAN =
    (* block j can start at s: its cells are not empty, the cell after it is
       not filled *)
    BEGIN
      IF s + clue[j] > len THEN RETURN FALSE END;
      FOR c := s TO s + clue[j] - 1 DO
        IF line[c] = Cell.Empty THEN RETURN FALSE END
      END;
      RETURN s + clue[j] = len OR line[s + clue[j]] # Cell.Filled
    END Fits;

  PROCEDURE After (s, j: CARDINAL): CARDINAL =
    (* where the rest begins after block j at s, with its gap *)
    BEGIN
      RETURN MIN (s + clue[j] + 1, len)
    END After;

  BEGIN
    FOR i := 0 TO len + 1 DO
      FOR j := 0 TO k DO f[i, j] := FALSE; g[i, j] := FALSE END
    END;
    f[0, 0] := TRUE;
    FOR i := 0 TO len - 1 DO
      FOR j := 0 TO k DO
        IF f[i, j] THEN
          IF line[i] # Cell.Filled THEN f[i + 1, j] := TRUE END;
          IF j < k AND Fits (i, j) THEN f[After (i, j), j + 1] := TRUE END
        END
      END
    END;
    IF NOT f[len, k] THEN RETURN FALSE END;
    g[len, k] := TRUE;
    FOR i := len - 1 TO 0 BY -1 DO
      FOR j := k TO 0 BY -1 DO
        IF line[i] # Cell.Filled AND g[i + 1, j] THEN g[i, j] := TRUE END;
        IF j < k AND Fits (i, j) AND g[After (i, j), j + 1] THEN g[i, j] := TRUE END
      END
    END;
    FOR c := 0 TO len - 1 DO canEmpty[c] := FALSE; canFill[c] := FALSE END;
    FOR c := 0 TO len - 1 DO
      FOR j := 0 TO k DO
        IF f[c, j] AND line[c] # Cell.Filled AND g[c + 1, j] THEN canEmpty[c] := TRUE END;
        IF j < k AND f[c, j] AND Fits (c, j) AND g[After (c, j), j + 1] THEN
          FOR x := c TO c + clue[j] - 1 DO canFill[x] := TRUE END;
          IF c + clue[j] < len THEN canEmpty[c + clue[j]] := TRUE END
        END
      END
    END;
    FOR c := 0 TO len - 1 DO
      IF NOT canEmpty[c] AND NOT canFill[c] THEN RETURN FALSE END;
      IF NOT canEmpty[c] THEN line[c] := Cell.Filled
      ELSIF NOT canFill[c] THEN line[c] := Cell.Empty
      END
    END;
    RETURN TRUE
  END SolveLine;

(* Propagate until nothing changes; FALSE on a contradiction. *)
PROCEDURE Propagate (VAR g: Grid): BOOLEAN =
  VAR line: Line; changed := TRUE;
  BEGIN
    WHILE changed DO
      changed := FALSE;
      FOR r := 0 TO h - 1 DO
        FOR c := 0 TO w - 1 DO line[c] := g[r, c] END;
        IF NOT SolveLine (line, w, rowClues[r]) THEN RETURN FALSE END;
        FOR c := 0 TO w - 1 DO
          IF line[c] # g[r, c] THEN g[r, c] := line[c]; changed := TRUE END
        END
      END;
      FOR c := 0 TO w - 1 DO
        FOR r := 0 TO h - 1 DO line[r] := g[r, c] END;
        IF NOT SolveLine (line, h, colClues[c]) THEN RETURN FALSE END;
        FOR r := 0 TO h - 1 DO
          IF line[r] # g[r, c] THEN g[r, c] := line[r]; changed := TRUE END
        END
      END
    END;
    RETURN TRUE
  END Propagate;

PROCEDURE Search (VAR g: Grid): BOOLEAN =
  VAR copy: Grid;
  BEGIN
    IF NOT Propagate (g) THEN RETURN FALSE END;
    FOR r := 0 TO h - 1 DO
      FOR c := 0 TO w - 1 DO
        IF g[r, c] = Cell.Unknown THEN
          INC (guesses);
          copy := g;
          copy[r, c] := Cell.Filled;
          IF Search (copy) THEN g := copy; RETURN TRUE END;
          g[r, c] := Cell.Empty;
          RETURN Search (g)
        END
      END
    END;
    RETURN TRUE
  END Search;

(* The clue of a line of the grid, in the notation of the task. *)
PROCEDURE LineClue (READONLY line: Line; len: CARDINAL): TEXT =
  VAR s := ""; run := 0;
  BEGIN
    FOR c := 0 TO len DO
      IF c < len AND line[c] = Cell.Filled THEN
        INC (run)
      ELSIF run > 0 THEN
        s := s & Text.FromChar (VAL (ORD ('A') + run - 1, CHAR));
        run := 0
      END
    END;
    RETURN s
  END LineClue;

PROCEDURE ClueText (c: Clue): TEXT =
  VAR s := "";
  BEGIN
    FOR i := 0 TO LAST (c^) DO s := s & Text.FromChar (VAL (ORD ('A') + c[i] - 1, CHAR)) END;
    RETURN s
  END ClueText;

PROCEDURE Check (READONLY g: Grid): BOOLEAN =
  VAR line: Line;
  BEGIN
    FOR r := 0 TO h - 1 DO
      FOR c := 0 TO w - 1 DO line[c] := g[r, c] END;
      IF NOT Text.Equal (LineClue (line, w), ClueText (rowClues[r])) THEN RETURN FALSE END
    END;
    FOR c := 0 TO w - 1 DO
      FOR r := 0 TO h - 1 DO line[r] := g[r, c] END;
      IF NOT Text.Equal (LineClue (line, h), ClueText (colClues[c])) THEN RETURN FALSE END
    END;
    RETURN TRUE
  END Check;

PROCEDURE Solve (title, rows, cols: TEXT) =
  VAR g: Grid;
  BEGIN
    h := ParseClues (rows, rowClues);
    w := ParseClues (cols, colClues);
    FOR r := 0 TO h - 1 DO FOR c := 0 TO w - 1 DO g[r, c] := Cell.Unknown END END;
    guesses := 0;
    IO.Put (title & " (" & Fmt.Int (w) & "x" & Fmt.Int (h) & "): ");
    IF NOT Search (g) THEN IO.Put ("no solution\n\n"); RETURN END;
    IO.Put (Fmt.Int (guesses) & " guesses, the clues check: " & Fmt.Bool (Check (g)) & "\n");
    FOR r := 0 TO h - 1 DO
      IO.Put ("  ");
      FOR c := 0 TO w - 1 DO
        IF g[r, c] = Cell.Filled THEN IO.Put ("#") ELSE IO.Put (".") END
      END;
      IO.Put ("\n")
    END;
    IO.Put ("\n")
  END Solve;

PROCEDURE Word (clue: TEXT): TEXT =
  BEGIN
    IF Text.Length (clue) = 0 THEN RETURN "-" END;
    RETURN clue
  END Word;

(* Clues from a picture: '#' is filled. *)
PROCEDURE CluesOf (READONLY picture: ARRAY OF TEXT; VAR rows, cols: TEXT) =
  VAR line: Line; ph := NUMBER (picture); pw := Text.Length (picture[0]);
  BEGIN
    rows := "";
    cols := "";
    FOR r := 0 TO ph - 1 DO
      FOR c := 0 TO pw - 1 DO
        IF Text.GetChar (picture[r], c) = '#' THEN line[c] := Cell.Filled ELSE line[c] := Cell.Empty END
      END;
      rows := rows & " " & Word (LineClue (line, pw))
    END;
    FOR c := 0 TO pw - 1 DO
      FOR r := 0 TO ph - 1 DO
        IF Text.GetChar (picture[r], c) = '#' THEN line[r] := Cell.Filled ELSE line[r] := Cell.Empty END
      END;
      cols := cols & " " & Word (LineClue (line, ph))
    END
  END CluesOf;

VAR rows, cols: TEXT;

BEGIN
  Solve ("The first puzzle of the task", "C BA CB BB F AE F A B", "AB CA AE GA E C D C");
  CluesOf (ARRAY OF TEXT {
    "#...#.####.",
    "##.##....#.",
    "#.#.#..###.",
    "#...#....#.",
    "#...#.####.",
    "...........",
    "#########..",
    "#.......#..",
    "#########.#"}, rows, cols);
  Solve ("A picture of M3, from its clues" & rows & " /" & cols, rows, cols);
  Solve ("Clues with two solutions", "A A", "A A")
END Nonogram.
